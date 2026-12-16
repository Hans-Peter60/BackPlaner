import BakePlannerCore
import BakePlannerMedia
import Foundation
import SwiftUI

/// Which reminders are on (Einstellungen); both on by default, kept in
/// the settings file under the iPhone's keys.
enum CareSettings {
    static let batchRemindersKey = "batchReminders"
    static let stockRemindersKey = "stockReminders"
    static let observationRemindersKey = "observationReminders"

    static var batchReminders: Bool { SettingsFile.flag(batchRemindersKey, default: true) }
    static var stockReminders: Bool { SettingsFile.flag(stockRemindersKey, default: true) }
    static var observationReminders: Bool { SettingsFile.flag(observationRemindersKey, default: true) }
}

/// The iPhone's reminders on Android (CareReminders.swift there): a batch
/// a week before its best-before date and a raw material on the shelf two
/// weeks before its date, at 9:00; the stir mode's timers and rests. They
/// go off as alarms (ExactReminders in BakePlannerMedia, posted by
/// ReminderAlarmReceiver in Reminders.kt), so a phone lying in Doze still
/// shows them – to the minute where "Alarme & Erinnerungen" is allowed.
@MainActor
enum CareReminders {
    static let receiverClass = "care.planner.ReminderAlarmReceiver"
    private static let prefix = "careplanner."

    /// Asks once (Android 13 and later); whether reminders may be shown.
    static func requestAuthorization() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    static func schedule(_ batch: CosmeticBatch) {
        scheduleObservation(batch)
        let id = prefix + "batch." + batch.id
        ExactReminders.cancel(identifiers: [id], receiverClass: receiverClass)
        guard CareSettings.batchReminders, let date = CosmeticBatchMaking.reminderDate(for: batch) else { return }
        let day = batch.bestBefore.shortDay
        ExactReminders.schedule(identifier: id, date: date, title: batch.recipeName,
                                body: String(localized: "Haltbar bis \(day /*%@*/).", bundle: .module),
                                extraKeys: [], extraValues: [], receiverClass: receiverClass)
    }

    static func cancel(batchID: String) {
        ExactReminders.cancel(identifiers: [prefix + "batch." + batchID, prefix + "observe." + batchID], receiverClass: receiverClass)
    }

    /// The next look at a batch after one, four or twelve weeks
    /// (CosmeticObservationPlan), replaced when an observation is noted.
    static func scheduleObservation(_ batch: CosmeticBatch) {
        let id = prefix + "observe." + batch.id
        ExactReminders.cancel(identifiers: [id], receiverClass: receiverClass)
        guard CareSettings.observationReminders, let check = CosmeticObservationPlan.next(for: batch),
              let date = CosmeticObservationPlan.reminderDate(for: batch) else { return }
        let week = check.week
        let body = week == 1 ? String(localized: "Nach einer Woche nachsehen: Geruch, Farbe, Konsistenz.", bundle: .module)
            : String(localized: "Nach \(week) Wochen nachsehen: Geruch, Farbe, Konsistenz.", bundle: .module)
        ExactReminders.schedule(identifier: id, date: date, title: batch.recipeName, body: body,
                                extraKeys: [], extraValues: [], receiverClass: receiverClass)
    }

    /// A raw material on the shelf two weeks before its date.
    static func schedule(_ item: CosmeticStockItem, materialName: String) {
        let id = prefix + "stock." + item.id
        ExactReminders.cancel(identifiers: [id], receiverClass: receiverClass)
        guard CareSettings.stockReminders, let date = CosmeticStockKeeping.reminderDate(for: item),
              let bestBefore = item.bestBefore else { return }
        let day = bestBefore.shortDay
        ExactReminders.schedule(identifier: id, date: date, title: materialName,
                                body: String(localized: "Rohstoff haltbar bis \(day /*%@*/).", bundle: .module),
                                extraKeys: [], extraValues: [], receiverClass: receiverClass)
    }

    static func cancel(stockItemID: String) {
        ExactReminders.cancel(identifiers: [prefix + "stock." + stockItemID], receiverClass: receiverClass)
    }

    /// Every batch and stock reminder again: at launch (a backup brought
    /// new ones, a switch changed) and after a switch in Einstellungen.
    /// Reminders of batches and items no longer there go first.
    static func rescheduleAll(batches: [CosmeticBatch], stock: [CosmeticStockItem], materials: [String: CosmeticMaterial]) {
        let kept = Set(batches.map { prefix + "batch." + $0.id } + batches.map { prefix + "observe." + $0.id }
                       + stock.map { prefix + "stock." + $0.id })
        let gone = ExactReminders.pendingIdentifiers().filter {
            ($0.hasPrefix(prefix + "batch.") || $0.hasPrefix(prefix + "observe.") || $0.hasPrefix(prefix + "stock."))
                && !kept.contains($0)
        }
        ExactReminders.cancel(identifiers: gone, receiverClass: receiverClass)
        for batch in batches { schedule(batch) }
        for item in stock { schedule(item, materialName: materials[item.materialID]?.name ?? "") }
    }

    /// A one-off reminder of the stir mode: a timer that runs out while the
    /// phone is away, or a rest that ends hours later.
    static func schedule(id: String, at date: Date, title: String, body: String) {
        let identifier = prefix + "stir." + id
        ExactReminders.cancel(identifiers: [identifier], receiverClass: receiverClass)
        guard date > Date() else { return }
        ExactReminders.schedule(identifier: identifier, date: date, title: title, body: body,
                                extraKeys: [], extraValues: [], receiverClass: receiverClass)
    }

    static func cancel(id: String) {
        ExactReminders.cancel(identifiers: [prefix + "stir." + id], receiverClass: receiverClass)
    }
}
