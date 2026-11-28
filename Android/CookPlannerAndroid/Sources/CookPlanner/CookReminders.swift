import BakePlannerCore
import BakePlannerMedia
import Foundation
import SwiftUI

/// Notifications for the cook mode, so the phone may lie dark on the
/// counter (the iPhone's CookReminders): one when a hands-on step begins,
/// one when a pot or oven step has run its time. They follow the live
/// plan — replaced whenever it changes, cancelled while the clock is
/// paused and when cooking ends. They go off as alarms (ExactReminders in
/// BakePlannerMedia, posted by ReminderAlarmReceiver in Reminders.kt), so
/// a phone lying dark in Doze shows them on time — to the minute where
/// "Alarme & Erinnerungen" is allowed — and as banners.
@MainActor
enum CookReminders {
    private static let prefix = "cookplanner."
    nonisolated(unsafe) private static var signature = ""
    /// The app's receiver of the alarms (Reminders.kt).
    static let receiverClass = "cook.planner.ReminderAlarmReceiver"
    /// The nearest reminders only; the rest follow as the plan is synced again.
    private static let limit = 20

    /// Asks once (Android 13 and later); whether reminders may be shown.
    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Replaces the reminders by those of `schedule` from `minute` on.
    /// `clockStart` is the date of the plan's minute 0: the start plus the
    /// pauses so far. Nothing happens when nothing changed.
    static func sync(schedule: KitchenSchedule, finished: [String: Int], handsDone: [String: Int], minute: Int,
                     clockStart: Date) {
        let key = schedule.placements.map { "\($0.id):\($0.start)-\($0.end)" }.joined(separator: ",")
            + "|" + finished.keys.sorted().joined(separator: ",") + "|" + handsDone.keys.sorted().joined(separator: ",")
            + "|\(Int(clockStart.timeIntervalSince1970))"
        guard key != signature else { return }
        cancel(schedule: schedule)
        signature = key

        var wanted: [(id: String, title: String, body: String, date: Date)] = []
        for placement in schedule.placements where finished[placement.id] == nil {
            let task = placement.task
            if task.handsMinutes > 0 && placement.start > minute {
                let body = task.component.isEmpty
                    ? String(localized: "Jetzt dran", bundle: .module)
                    : String(localized: "\(task.component /*%@*/) · jetzt dran", bundle: .module)
                wanted.append((prefix + "start." + task.id, task.name, body,
                               clockStart.addingTimeInterval(Double(placement.start * 60))))
            }
            if task.unattendedMinutes > 0 && placement.end > minute {
                let body = task.component.isEmpty
                    ? String(localized: "Die Zeit ist um", bundle: .module)
                    : String(localized: "\(task.component /*%@*/) · die Zeit ist um", bundle: .module)
                wanted.append((prefix + "end." + task.id, task.name, body,
                               clockStart.addingTimeInterval(Double(placement.end * 60))))
            }
        }
        let now = Date()
        for reminder in wanted.sorted(by: { $0.date < $1.date }).prefix(limit) {
            guard reminder.date.timeIntervalSince(now) > 1 else { continue }
            ExactReminders.schedule(identifier: reminder.id, date: reminder.date, title: reminder.title,
                                    body: reminder.body, extraKeys: [], extraValues: [], receiverClass: receiverClass)
        }
    }

    /// No more reminders: paused, ended, or a new run begins. Every
    /// pending one goes, not only this plan's: a run whose process was
    /// ended (the app swiped away, an update installed) never reached
    /// "Beenden", and its banners, or another dish's, would still come.
    /// Only one run is under way at a time, and the app queues nothing else.
    static func cancel(schedule: KitchenSchedule) {
        cancelAll()
    }

    /// At launch without a run to take up: banners left from an ended
    /// process.
    static func cancelAll() {
        signature = ""
        ExactReminders.cancelAll(prefix: prefix, receiverClass: receiverClass)
        // What WorkManager may still hold from a version before the alarms,
        // once per start.
        if !clearedWorkManager {
            clearedWorkManager = true
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        }
    }

    nonisolated(unsafe) private static var clearedWorkManager = false
}
