//
//  CareReminders.swift
//  CarePlanner
//
//  A local notification a week before a batch's best-before date
//  (CosmeticBatchMaking.reminderDate), one per batch, replaced when the
//  batch changes and removed with it. Permission is asked the first time
//  a reminder is due.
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
}
