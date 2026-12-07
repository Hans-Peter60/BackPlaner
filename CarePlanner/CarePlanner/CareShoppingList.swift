//
//  CareShoppingList.swift
//  CarePlanner
//
//  The raw materials to buy: what a batch lacked, or what was put on the
//  list by hand. Kept as a small JSON list in UserDefaults; it only names
//  materials and grams, and is gone once bought.
//

import BakePlannerCore
import Foundation

struct CareShoppingEntry: Codable, Equatable, Identifiable {
    var materialID: String
    /// Grams still needed; nil when just noted to buy.
    var grams: Double?

    var id: String { materialID }

    private static let key = "shoppingList"

    static func load() -> [CareShoppingEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let entries = try? JSONDecoder().decode([CareShoppingEntry].self, from: data) else { return [] }
        return entries
    }

    static func save(_ entries: [CareShoppingEntry]) {
        UserDefaults.standard.set(try? JSONEncoder().encode(entries), forKey: key)
    }

    /// The list as text for a note or a message: "Jojobaöl (≈ 8 g)".
    static func text(_ entries: [CareShoppingEntry], materials: [String: CosmeticMaterial]) -> String {
        entries.map { entry in
            let name = materials[entry.materialID]?.name ?? entry.materialID
            guard let grams = entry.grams else { return "• \(name)" }
            return "• \(name) (\(CareFormat.grams(grams, estimated: true)))"
        }.joined(separator: "\n")
    }
}
