import BakePlannerCore
import BakePlannerMedia
import Foundation
#if os(Android)
// SkipFuseUI brings the UserNotifications types along on Android.
import SwiftUI
#else
import UserNotifications
#endif

/// A notification two weeks before a pantry item's best-before date, when
/// the setting is on — the iPhone's PantryReminders. The alarms are
/// brought in line with the pantry after every change and whenever the
/// app comes forward, so an item eaten up or re-dated never rings. Set as
/// alarms like the step reminders (ExactReminders), posted by
/// ReminderAlarmReceiver without buttons.
@MainActor
enum PantryReminders {

    static let identifierPrefix = "pantry-expiry-"

    /// Replaces every pantry reminder with one per item that still has a
    /// reminder date ahead; none while the setting is off or the pantry
    /// locked. Asks for the permission to notify the first time.
    static func reconcile(items: [StoredPantryItem], now: Date = Date()) async {
        ExactReminders.cancelAll(prefix: identifierPrefix, receiverClass: Reminders.receiverClass)
        guard AppSettings.isPantryExpiryReminderEnabled, BakePro.shared.isUnlocked(.pantry) else { return }
        let due = items.compactMap { item -> (StoredPantryItem, Date)? in
            Pantry.reminderDate(for: item, now: now).map { (item, $0) }
        }
        guard !due.isEmpty else { return }
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return }
        let formatter = DateFormatter()
        formatter.locale = AppSettings.locale
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        for (item, date) in due {
            let day = formatter.string(from: item.bestBefore ?? date)
            // The key is stable per item, so a changed date replaces the alarm.
            let identifier = identifierPrefix + item.id.replacingOccurrences(of: "/", with: "_")
            ExactReminders.schedule(identifier: identifier, date: date,
                                    title: String(localized: "Vorrat: bald aufbrauchen", bundle: .module),
                                    body: String(localized: "\(item.name /*%@*/) läuft am \(day /*%@*/) ab.", bundle: .module),
                                    extraKeys: [], extraValues: [], receiverClass: Reminders.receiverClass)
        }
    }
}
