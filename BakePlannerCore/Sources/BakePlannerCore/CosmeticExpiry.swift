//
//  CosmeticExpiry.swift
//  BakePlannerCore
//
//  What in CarePlanner runs out soon or already has: batches still there
//  (not used up – an intermediate with grams left, a product not marked used up) and raw materials on the shelf, within the pantry's
//  warning days of their best-before date. One list, soonest first, for
//  Siri's answer and the widget; the app words it. The widget reads a
//  snapshot the app leaves in the App Group (CosmeticExpirySnapshot) and
//  counts the days again for each day it shows.
//

import Foundation

public struct CosmeticExpiryEntry: Equatable, Sendable, Identifiable, Codable {
    public enum Kind: String, Equatable, Sendable, Codable { case batch, material }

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

    public init(kind: Kind, id: String, name: String, bestBefore: Date, madeAt: Date? = nil, days: Int) {
        self.kind = kind
        self.id = id
        self.name = name
        self.bestBefore = bestBefore
        self.madeAt = madeAt
        self.days = days
    }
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
        for batch in batches where !batch.isUsedUp {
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

/// What the widget gets from the app: everything due within a wider
/// window than the widget shows, so it stays right on the days the app is
/// not opened; the days are counted again for the moment shown.
public struct CosmeticExpirySnapshot: Equatable, Sendable, Codable {

    /// How far ahead the app looks when it writes the snapshot.
    public static let horizonDays = 60

    public var entries: [CosmeticExpiryEntry]
    public var writtenAt: Date

    public init(entries: [CosmeticExpiryEntry], writtenAt: Date) {
        self.entries = entries
        self.writtenAt = writtenAt
    }

    /// The snapshot of the app's batches and stock right now.
    public static func make(batches: [CosmeticBatch], stock: [CosmeticStockItem], materials: [String: CosmeticMaterial],
                            now: Date = Date(), calendar: Calendar = .current) -> CosmeticExpirySnapshot {
        CosmeticExpirySnapshot(entries: CosmeticExpiry.soon(batches: batches, stock: stock, materials: materials, now: now,
                                                             warningDays: horizonDays, calendar: calendar),
                               writtenAt: now)
    }

    /// What is due on `now`'s day: within `warningDays` or over, with the
    /// days counted from that day, soonest first.
    public func due(at now: Date, warningDays: Int = PantryShelfLife.warningDays,
                    calendar: Calendar = .current) -> [CosmeticExpiryEntry] {
        let today = calendar.startOfDay(for: now)
        return entries.compactMap { entry in
            var entry = entry
            entry.days = calendar.dateComponents([.day], from: today, to: calendar.startOfDay(for: entry.bestBefore)).day ?? 0
            return entry.days <= warningDays ? entry : nil
        }
    }

    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    public static func decode(_ data: Data) throws -> CosmeticExpirySnapshot {
        try JSONDecoder().decode(CosmeticExpirySnapshot.self, from: data)
    }
}
