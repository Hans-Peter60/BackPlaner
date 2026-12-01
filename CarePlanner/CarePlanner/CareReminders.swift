//
//  CareReminders.swift
//  CarePlanner
//
//  A local notification a week before a batch's best-before date
//  (CosmeticBatchMaking.reminderDate), one per batch, replaced when the
//  batch changes and removed with it; and the stirring mode's timers and
//  rests. Permission is asked the first time a reminder is due.
//

import BakePlannerCore
import Foundation
import UserNotifications

@MainActor
final class CareReminders {

    static let shared = CareReminders()

    private let center = UNUserNotificationCenter.current()

    private func identifier(_ batchID: String) -> String { "batch-\(batchID)" }

    func schedule(_ batch: CosmeticBatch) {
        let id = identifier(batch.id)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard let date = CosmeticBatchMaking.reminderDate(for: batch) else { return }
        let content = UNMutableNotificationContent()
        content.title = batch.recipeName
        content.body = String(localized: "Haltbar bis \(batch.bestBefore.formatted(date: .abbreviated, time: .omitted)).")
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let request = UNNotificationRequest(identifier: id, content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        let center = center
        Task {
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            try? await center.add(request)
        }
    }

    func cancel(batchID: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier(batchID)])
    }

    /// A one-off notification of the stirring mode: a timer that runs out
    /// while the phone is away, or a rest that ends hours later.
    func schedule(id: String, at date: Date, title: String, body: String) {
        let identifier = "stir-\(id)"
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard date > .now else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, date.timeIntervalSinceNow), repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        let center = center
        Task {
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            try? await center.add(request)
        }
    }

    func cancel(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: ["stir-\(id)"])
    }
}
