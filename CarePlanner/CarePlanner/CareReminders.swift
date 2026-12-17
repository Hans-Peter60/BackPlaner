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

/// Which reminders are on (Einstellungen); both on by default.
enum CareSettings {
    static let batchRemindersKey = "batchReminders"
    static let stockRemindersKey = "stockReminders"
    static let observationRemindersKey = "observationReminders"

    static var batchReminders: Bool { UserDefaults.standard.object(forKey: batchRemindersKey) as? Bool ?? true }
    static var stockReminders: Bool { UserDefaults.standard.object(forKey: stockRemindersKey) as? Bool ?? true }
    static var observationReminders: Bool { UserDefaults.standard.object(forKey: observationRemindersKey) as? Bool ?? true }
}

@MainActor
final class CareReminders {

    static let shared = CareReminders()

    private let center = UNUserNotificationCenter.current()

    private func identifier(_ batchID: String) -> String { "batch-\(batchID)" }

    func schedule(_ batch: CosmeticBatch) {
        scheduleObservation(batch)
        let id = identifier(batch.id)
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard CareSettings.batchReminders, let date = CosmeticBatchMaking.reminderDate(for: batch) else { return }
        let content = UNMutableNotificationContent()
        content.title = batch.recipeName
        content.body = String(localized: "Haltbar bis \(batch.bestBefore.formatted(date: .abbreviated, time: .omitted)).")
        content.sound = .default
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let request = UNNotificationRequest(identifier: id, content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        let center = center
        Task {
            #if DEBUG
            // The demo data of the store pictures sets no reminders: no permission prompt over the pictures.
            if CareDemoData.isRequested { return }
            #endif
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            try? await center.add(request)
        }
    }

    /// A raw material on the shelf two weeks before its date.
    func schedule(_ item: CosmeticStockItem, materialName: String) {
        let id = "stock-\(item.id)"
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard CareSettings.stockReminders, let date = CosmeticStockKeeping.reminderDate(for: item),
              let bestBefore = item.bestBefore else { return }
        let content = UNMutableNotificationContent()
        content.title = materialName
        content.body = String(localized: "Rohstoff haltbar bis \(bestBefore.formatted(date: .abbreviated, time: .omitted)).")
        content.sound = .default
        add(id, content, at: date)
    }

    func cancel(stockItemID: String) {
        center.removePendingNotificationRequests(withIdentifiers: ["stock-\(stockItemID)"])
    }

    /// Every batch and stock reminder again, after a switch in Einstellungen.
    func rescheduleAll(batches: [CosmeticBatch], stock: [CosmeticStockItem], materials: [String: CosmeticMaterial]) {
        for batch in batches { schedule(batch) }
        for item in stock { schedule(item, materialName: materials[item.materialID]?.name ?? "") }
    }

    /// iOS keeps only the 64 nearest notifications and forgets the rest
    /// for good. With many batches (a best-before and a look-again each)
    /// and raw materials that limit is near: when the app comes back and
    /// the queue is (nearly) full, everything is set again, so the ones
    /// dropped earlier move up as the near ones go off.
    func refillIfFull(_ library: CareLibrary) {
        let center = center
        Task {
            let pending = await center.pendingNotificationRequests().count
            guard pending >= 60 else { return }
            rescheduleAll(batches: library.batches, stock: library.stockItems, materials: library.materialsByID)
        }
    }

    private func add(_ id: String, _ content: UNMutableNotificationContent, at date: Date) {
        let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let request = UNNotificationRequest(identifier: id, content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
        let center = center
        Task {
            #if DEBUG
            // The demo data of the store pictures sets no reminders: no permission prompt over the pictures.
            if CareDemoData.isRequested { return }
            #endif
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            try? await center.add(request)
        }
    }

    func cancel(batchID: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier(batchID), "observe-\(batchID)"])
    }

    /// The next look at a batch after one, four or twelve weeks
    /// (CosmeticObservationPlan), replaced when an observation is noted.
    private func scheduleObservation(_ batch: CosmeticBatch) {
        let id = "observe-\(batch.id)"
        center.removePendingNotificationRequests(withIdentifiers: [id])
        guard CareSettings.observationReminders, let check = CosmeticObservationPlan.reminder(for: batch) else { return }
        let content = UNMutableNotificationContent()
        content.title = batch.recipeName
        content.body = check.week == 1 ? String(localized: "Nach einer Woche nachsehen: Geruch, Farbe, Konsistenz.")
            : String(localized: "Nach \(check.week) Wochen nachsehen: Geruch, Farbe, Konsistenz.")
        content.sound = .default
        add(id, content, at: check.date)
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
            #if DEBUG
            // The demo data of the store pictures sets no reminders: no permission prompt over the pictures.
            if CareDemoData.isRequested { return }
            #endif
            guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }
            try? await center.add(request)
        }
    }

    func cancel(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: ["stir-\(id)"])
    }
}
