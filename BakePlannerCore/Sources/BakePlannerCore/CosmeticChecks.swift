//
//  CosmeticChecks.swift
//  BakePlannerCore
//
//  What CarePlanner works out from a batch's composition: the INCI list for
//  the jar's label, how long the batch keeps, and hints where a recipe
//  looks off. The hints are hints, not a safety assessment; CarePlanner is
//  for one's own use.
//

import Foundation

public enum CosmeticInciList {

    public struct Entry: Equatable, Sendable {
        public var name: String
        public var grams: Double
        public var share: Double
        /// False when the name is a trade name because nobody has said
        /// which INCI names stand behind it yet.
        public var known: Bool
    }

    /// The INCI names of a batch, each once, by falling share. Below 1 %
    /// the order is free; they stay by share as well.
    public static func entries(_ composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> [Entry] {
        var order: [String] = []
        var byKey: [String: Entry] = [:]
        func add(_ name: String, _ grams: Double, known: Bool) {
            let key = name.trimmingCharacters(in: .whitespaces).lowercased()
            guard !key.isEmpty, grams > 0 else { return }
            if var entry = byKey[key] {
                entry.grams += grams
                entry.known = entry.known && known
                byKey[key] = entry
            } else {
                order.append(key)
                byKey[key] = Entry(name: name.trimmingCharacters(in: .whitespaces), grams: grams, share: 0, known: known)
            }
        }
        for line in composition.lines {
            guard let material = materials[line.materialID] else { continue }
            let parts = material.resolvedInci
            if parts.isEmpty {
                add(material.name, line.grams, known: false)
            } else {
                for part in parts { add(part.name, line.grams * part.share, known: true) }
            }
        }
        let total = composition.totalGrams
        let entries = order.compactMap { byKey[$0] }.map { entry -> Entry in
            var entry = entry
            entry.share = total > 0 ? entry.grams / total : 0
            return entry
        }
        // A stable sort: equal shares keep the order of the recipe.
        return entries.enumerated().sorted { a, b in
            a.element.grams != b.element.grams ? a.element.grams > b.element.grams : a.offset < b.offset
        }.map(\.element)
    }

    /// The list as it goes on a label: "Aqua, Cocamidopropyl Betaine, …".
    public static func text(_ entries: [Entry]) -> String {
        entries.map(\.name).joined(separator: ", ")
    }
}

public enum CosmeticShelfLife {

    /// Days the product keeps: the chosen preservation's, else the
    /// recipe's own, else the product type's cautious default.
    public static func days(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection()) -> Int {
        if let id = selection.preservationID, let preservation = recipe.preservations.first(where: { $0.id == id }) {
            return preservation.shelfLifeDays
        }
        return recipe.storageLifeDays ?? recipe.productType.defaultShelfLifeDays
    }

    /// The day a batch made on `madeAt` should be used up by: its shelf
    /// life, but never later than a batch it was made from (the fat phase).
    public static func bestBefore(madeAt: Date, _ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection(),
                                  usedBatchesBestBefore: [Date] = [], calendar: Calendar = .current) -> Date {
        let start = calendar.startOfDay(for: madeAt)
        let own = calendar.date(byAdding: .day, value: days(recipe, selection), to: start) ?? start
        return ([own] + usedBatchesBestBefore.map { calendar.startOfDay(for: $0) }).min() ?? own
    }
}

/// A hint about a batch. Shares are 0…1.
public enum CosmeticFinding: Equatable, Sendable {
    /// More or less of a material than it is usually used at.
    case outsideUsageRange(materialID: String, share: Double, range: ClosedRange<Double>)
    /// A material that makes the product spoil sooner, without a preservative.
    case sensitiveWithoutPreservative(materialID: String)
    /// A product with water and no preservative: keeps only this many days.
    case unpreserved(days: Int)
    /// A position whose weight is unknown, so sums and shares leave it out.
    case unknownWeight(positionID: String)
}

public enum CosmeticPlausibility {

    public static func findings(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection(),
                                composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> [CosmeticFinding] {
        var findings: [CosmeticFinding] = []
        for position in composition.unresolved {
            findings.append(.unknownWeight(positionID: position.id))
        }
        for id in composition.materialIDs {
            guard let range = materials[id]?.usageRange else { continue }
            let share = composition.share(of: id)
            if !range.contains(share) {
                findings.append(.outsideUsageRange(materialID: id, share: share, range: range))
            }
        }
        // Preserved by a preservative, or by a chosen option that adds something (alcohol, Basiswasser).
        let chosenOption = recipe.preservations.first { $0.id == selection.preservationID }
        // A preservative counts when some of it goes in, not as a 0 g line.
        let preserved = composition.lines.contains { $0.grams > 0 && materials[$0.materialID]?.category == .preservative }
            || !(chosenOption?.positions.isEmpty ?? true)
        if !preserved {
            for id in composition.materialIDs where materials[id]?.makesProductSensitive == true {
                findings.append(.sensitiveWithoutPreservative(materialID: id))
            }
            if recipe.productType.containsWater, !recipe.isIntermediate {
                findings.append(.unpreserved(days: CosmeticShelfLife.days(recipe, selection)))
            }
        }
        return findings
    }
}
