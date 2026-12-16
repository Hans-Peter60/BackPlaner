//
//  CosmeticStock.swift
//  BakePlannerCore
//
//  The raw materials on CarePlanner's shelf: one item per bottle or bag,
//  with the grams left and a best-before date. A batch books off what its
//  raw materials need, from the item that runs out first; materials with
//  no item at all are not tracked and never count as missing, so nobody
//  has to note the tap water. What a batch still lacks goes on the
//  shopping list.
//

import Foundation

public struct CosmeticStockItem: Identifiable, Equatable, Hashable, Sendable, Codable {
    public let id: String
    public var materialID: String
    public var grams: Double
    public var bestBefore: Date?
    public var note: String

    public init(id: String = UUID().uuidString, materialID: String, grams: Double, bestBefore: Date? = nil, note: String = "") {
        self.id = id
        self.materialID = materialID
        self.grams = grams.isFinite ? max(0, grams) : 0
        self.bestBefore = bestBefore
        self.note = note
    }

    public var isComplete: Bool { !id.isEmpty && !materialID.isEmpty }
}

extension CosmeticBatch {
    /// Grams a batch took from one stock item.
    public struct StockBooking: Equatable, Hashable, Sendable, Codable {
        public var itemID: String
        public var grams: Double

        public init(itemID: String, grams: Double) {
            self.itemID = itemID
            self.grams = grams
        }
    }
}

public protocol CosmeticStockStore {
    /// Every stock item, by material, then the one that runs out first.
    func stockItems() throws -> [CosmeticStockItem]
    func save(_ item: CosmeticStockItem) throws
    /// Removes the item. Nothing happens for an unknown id.
    func deleteStockItem(id: String) throws
}

extension CosmeticStoreOrder {
    /// By material, then by best-before (none last), then by id.
    public static func stock(_ lhs: CosmeticStockItem, _ rhs: CosmeticStockItem) -> Bool {
        if lhs.materialID != rhs.materialID { return lhs.materialID < rhs.materialID }
        switch (lhs.bestBefore, rhs.bestBefore) {
        case let (l?, r?) where l != r: return l < r
        case (nil, _?): return false
        case (_?, nil): return true
        default: return lhs.id < rhs.id
        }
    }
}

public struct CosmeticStockBooking: Equatable, Sendable {
    /// The items booked from, with their grams after the booking.
    public var updatedItems: [CosmeticStockItem]
    public var bookings: [CosmeticBatch.StockBooking]
    /// Grams of tracked materials the stock could not give, by material id.
    public var shortfall: [String: Double]
}

public enum CosmeticStockKeeping {

    /// Grams on the shelf per material, over items not past their date.
    public static func grams(in items: [CosmeticStockItem], now: Date = Date(), calendar: Calendar = .current) -> [String: Double] {
        let today = calendar.startOfDay(for: now)
        var result: [String: Double] = [:]
        for item in items where item.bestBefore.map({ calendar.startOfDay(for: $0) >= today }) ?? true {
            result[item.materialID, default: 0] += item.grams
        }
        return result
    }

    /// The grams of each raw material a batch adds directly; what comes in
    /// through an intermediate was booked when the intermediate was made.
    public static func needs(_ composition: CosmeticComposition) -> [String: Double] {
        var result: [String: Double] = [:]
        for line in composition.lines where line.intermediateID == nil {
            result[line.materialID, default: 0] += line.grams
        }
        return result
    }

    /// What the batch lacks of the materials that are tracked (have at least
    /// one item, even an empty one), by material id.
    public static func missing(_ composition: CosmeticComposition, items: [CosmeticStockItem], now: Date = Date(),
                               calendar: Calendar = .current) -> [String: Double] {
        let tracked = Set(items.map(\.materialID))
        let onShelf = grams(in: items, now: now, calendar: calendar)
        var result: [String: Double] = [:]
        for (id, need) in needs(composition) where tracked.contains(id) {
            let lack = need - (onShelf[id] ?? 0)
            if lack > 0.0001 { result[id] = lack }
        }
        return result
    }

    /// Books the batch's raw materials off the shelf: from each tracked
    /// material's item that runs out first, skipping items past their date.
    public static func book(_ composition: CosmeticComposition, items: [CosmeticStockItem], now: Date = Date(),
                            calendar: Calendar = .current) -> CosmeticStockBooking {
        let today = calendar.startOfDay(for: now)
        let tracked = Set(items.map(\.materialID))
        var updated: [CosmeticStockItem] = []
        var bookings: [CosmeticBatch.StockBooking] = []
        var shortfall: [String: Double] = [:]
        for (id, need) in needs(composition).sorted(by: { $0.key < $1.key }) where tracked.contains(id) {
            var want = need
            let usable = items
                .filter { $0.materialID == id && $0.grams > 0 && ($0.bestBefore.map { calendar.startOfDay(for: $0) >= today } ?? true) }
                .sorted(by: CosmeticStoreOrder.stock)
            for var item in usable where want > 0.0001 {
                let take = min(want, item.grams)
                item.grams -= take
                want -= take
                updated.append(item)
                bookings.append(.init(itemID: item.id, grams: take))
            }
            if want > 0.0001 { shortfall[id] = want }
        }
        return CosmeticStockBooking(updatedItems: updated, bookings: bookings, shortfall: shortfall)
    }

    /// The items with a booking given back (a deleted batch), for those
    /// items that still exist.
    public static func giveBack(_ bookings: [CosmeticBatch.StockBooking], to items: [CosmeticStockItem]) -> [CosmeticStockItem] {
        var byID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var changed: [String] = []
        for booking in bookings {
            guard var item = byID[booking.itemID] else { continue }
            item.grams += booking.grams
            byID[booking.itemID] = item
            if !changed.contains(booking.itemID) { changed.append(booking.itemID) }
        }
        return changed.compactMap { byID[$0] }
    }
}

extension CosmeticStockKeeping {

    /// Days before a stock item's best-before date it counts as running
    /// out, as the pantry of the other apps warns.
    public static let warningDays = PantryShelfLife.warningDays

    /// When to remind of a stock item running out: at 9:00, `warningDays`
    /// before its date; nil without a date, when empty or when that moment
    /// has passed.
    public static func reminderDate(for item: CosmeticStockItem, now: Date = Date(), calendar: Calendar = .current) -> Date? {
        guard item.grams > 0, let bestBefore = item.bestBefore,
              let day = calendar.date(byAdding: .day, value: -warningDays, to: calendar.startOfDay(for: bestBefore)),
              let moment = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day), moment > now else { return nil }
        return moment
    }
}

extension CosmeticStarterMaterials {

    /// The starter materials brought up to this build: those missing are
    /// added again, those there learn the synonyms this build gives them;
    /// what the person changed (name, values, INCI) stays. Missing ones come
    /// in `languageCode` (German without one); a synonym that is the stored
    /// material's own name is not added.
    public static func refreshed(_ existing: [CosmeticMaterial], languageCode: String? = nil) -> [CosmeticMaterial] {
        let byID = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return all(languageCode: languageCode).compactMap { starter in
            guard var material = byID[starter.id] else { return starter }
            let missing = starter.synonyms.filter { name in
                name.caseInsensitiveCompare(material.name) != .orderedSame
                    && !material.synonyms.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
            }
            material.synonyms += missing
            // Values added in later builds (allergens, a preservative's pH range) fill
            // in where the stored material still has none; what the person set stays.
            if material.allergens == nil, let allergens = starter.allergens { material.allergens = allergens }
            if material.effectivePHRange == nil, let range = starter.effectivePHRange { material.effectivePHRange = range }
            if material.hlb == nil, let hlb = starter.hlb, material.category == starter.category { material.hlb = hlb }
            return material == byID[starter.id] ? nil : material
        }
    }
}
