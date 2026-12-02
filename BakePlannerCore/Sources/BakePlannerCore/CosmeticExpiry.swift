//
//  CosmeticExpiry.swift
//  BakePlannerCore
//
//  What in CarePlanner runs out soon or already has: batches still there
//  (not used up) and raw materials on the shelf, within the pantry's
//  warning days of their best-before date. One list, soonest first, for
//  Siri's answer and the widget; the app words it.
//

import Foundation

public struct CosmeticExpiryEntry: Equatable, Sendable, Identifiable {
    public enum Kind: Equatable, Sendable { case batch, material }

    public var kind: Kind
    /// The batch's or the stock item's id.
    public var id: String
    /// The batch's recipe name or the raw material's name.
    public var name: String
    public var bestBefore: Date
    /// When the batch was made; nil for a raw material.
    public var madeAt: Date?
    /// Days from today to the date; negative once it is over.
    public var days: Int

    public var isExpired: Bool { days < 0 }
}

public enum CosmeticExpiry {

    /// Batches and stock items due within `warningDays` (or over), soonest
    /// first; used-up batches and empty items are left out.
    public static func soon(batches: [CosmeticBatch], stock: [CosmeticStockItem], materials: [String: CosmeticMaterial],
                            now: Date = Date(), warningDays: Int = PantryShelfLife.warningDays,
                            calendar: Calendar = .current) -> [CosmeticExpiryEntry] {
        let today = calendar.startOfDay(for: now)
        func days(to date: Date) -> Int {
            calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: date)).day ?? 0
        }
        var entries: [CosmeticExpiryEntry] = []
        for batch in batches where (batch.remainingGrams ?? 1) > 0 {
            let left = days(to: batch.bestBefore)
            if left <= warningDays {
                entries.append(.init(kind: .batch, id: batch.id, name: batch.recipeName, bestBefore: batch.bestBefore,
                                     madeAt: batch.madeAt, days: left))
            }
        }
        for item in stock where item.grams > 0 {
            guard let bestBefore = item.bestBefore else { continue }
            let left = days(to: bestBefore)
            if left <= warningDays {
                entries.append(.init(kind: .material, id: item.id, name: materials[item.materialID]?.name ?? "",
                                     bestBefore: bestBefore, days: left))
            }
        }
        return entries.sorted { ($0.bestBefore, $0.name) < ($1.bestBefore, $1.name) }
    }
}
