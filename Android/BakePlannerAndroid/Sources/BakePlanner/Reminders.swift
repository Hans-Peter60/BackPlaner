import BakePlannerCore
import BakePlannerMedia
import Foundation
#if os(Android)
// SkipFuseUI brings the UserNotifications types along on Android.
import SwiftUI
#else
import UserNotifications
#endif

/// The reminders of planned steps, one notification per step still ahead,
/// worded as on the iPhone (PlanReminder). They go off as alarms
/// (ExactReminders in BakePlannerMedia, posted by ReminderAlarmReceiver in
/// Reminders.kt), so a phone lying still in Doze shows them on time — to
/// the minute where "Alarme & Erinnerungen" is allowed. SkipUI's
/// UNUserNotificationCenter only asks for the permission to notify; its
/// WorkManager queue is no longer used. On the main actor, like the model
/// that calls it, so no step crosses an isolation boundary.
@MainActor
enum Reminders {

    /// Asks for permission — Android 13 and later show the question once —
    /// and sets a reminder for every step of `steps` that lies ahead.
    /// Whether reminders may be shown at all.
    static func schedule(_ steps: [ScheduledStepData], recipe: RecipeExportData, now: Date = Date()) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        await add(steps, recipe: recipe, now: now)
        return true
    }

    /// Sets the reminders of steps that moved, at their new dates, without
    /// asking for permission again: the same identifiers replace the old
    /// requests. Steps now in the past get none.
    static func reschedule(_ steps: [ScheduledStepData], recipe: RecipeExportData?, now: Date = Date()) async {
        cancel(steps)
        await add(steps, recipe: recipe, now: now)
    }

    /// The app's receiver of the alarms (Reminders.kt).
    static let receiverClass = "bake.planner.ReminderAlarmReceiver"

    /// At every start: alarms a force stop took away are set again. Once,
    /// after the update that brought the alarms, the reminders WorkManager
    /// still holds are taken back and every step ahead gets its alarm.
    static func startUp(steps: [ScheduledStepData], recipe: (ScheduledStepData) -> RecipeExportData?,
                        now: Date = Date()) async {
        ExactReminders.rearmAll(receiverClass: receiverClass)
        guard SettingsFile.value(forKey: migratedKey) as? Bool != true else { return }
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        if settings.authorizationStatus == .authorized {
            for step in steps where step.date > now {
                await add([step], recipe: recipe(step), now: now)
            }
        }
        SettingsFile.set(true, forKey: migratedKey)
    }

    private static let migratedKey = "remindersOnAlarms"

    private static func add(_ steps: [ScheduledStepData], recipe: RecipeExportData?, now: Date) async {
        for step in steps where step.date > now {
            guard let identifier = PlanReminder.identifier(of: step) else { continue }
            let body = PlanReminder.body(instruction: step.instruction,
                                         details: recipe.flatMap { PlanReminder.details(of: step, in: $0) })
            // The buttons on the notification and the question that follows
            // a postponement, in the app's language: Kotlin posts the
            // notification (ReminderPoster in Reminders.kt) and has no
            // catalog of its own.
            let extras: [(String, String)] = [
                ("action.done", String(localized: "Erledigt", bundle: .module)),
                ("action.postpone", String(localized: "Verschieben um …", bundle: .module)),
                ("action.minutes", String(localized: "Minuten", bundle: .module)),
                ("action.confirmTitle", String(localized: "Erinnerung verschieben", bundle: .module)),
                ("action.confirmBody", String(localized: "Sollen alle nachfolgenden Schritte dieses Rezepts ebenfalls verschoben werden?", bundle: .module)),
                ("action.only", String(localized: "Nur diesen Schritt", bundle: .module)),
                ("action.following", String(localized: "Alle nachfolgenden", bundle: .module)),
            ]
            ExactReminders.schedule(identifier: identifier, date: step.date, title: PlanReminder.title, body: body,
                                    extraKeys: extras.map(\.0), extraValues: extras.map(\.1),
                                    receiverClass: receiverClass)
        }
    }

    /// Takes back the reminders of these steps — done, or their plan
    /// deleted or replaced.
    static func cancel(_ steps: [ScheduledStepData]) {
        let identifiers = steps.compactMap(PlanReminder.identifier(of:))
        guard !identifiers.isEmpty else { return }
        ExactReminders.cancel(identifiers: identifiers, receiverClass: receiverClass)
    }
}
