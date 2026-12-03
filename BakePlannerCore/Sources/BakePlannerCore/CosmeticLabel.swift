//
//  CosmeticLabel.swift
//  BakePlannerCore
//
//  What goes on the jar of a CarePlanner batch: name, when it was made and
//  until when it keeps, how much is in it, how to store it, and the INCI
//  list. Worked out again from the recipe and the batch's choices, so a
//  corrected INCI name of a raw material shows on the next label printed.
//

import Foundation

public struct CosmeticLabel: Equatable, Sendable {
    public var name: String
    public var madeAt: Date
    public var bestBefore: Date
    /// Grams in the batch; nil when the recipe is gone.
    public var grams: Double?
    public var gramsEstimated: Bool
    /// Where to keep it, from the chosen preservation; nil when none was chosen.
    public var storage: CosmeticPreservation.Storage?
    /// The INCI names by falling share; empty when the recipe is gone.
    public var inci: [String]
    /// Trade names still standing in for INCI names.
    public var unknownInci: [String]
    /// Fragrance allergens above the declaration threshold, by falling
    /// share; they go into the ingredients list when not already named.
    public var allergens: [String] = []

    /// The label of `batch`; the recipe, materials and intermediates it was
    /// made from as they are now.
    public static func of(_ batch: CosmeticBatch, recipe: CosmeticRecipe?, materials: [String: CosmeticMaterial],
                          recipes: [String: CosmeticRecipe]) -> CosmeticLabel {
        guard let recipe else {
            return CosmeticLabel(name: batch.recipeName, madeAt: batch.madeAt, bestBefore: batch.bestBefore, grams: nil,
                                 gramsEstimated: false, storage: nil, inci: [], unknownInci: [])
        }
        let composition = CosmeticComposer.compose(recipe, batch.selection, factor: batch.factor, materials: materials, recipes: recipes)
        let entries = CosmeticInciList.entries(composition, materials: materials)
        let storage = recipe.preservations.first { $0.id == batch.selection.preservationID }?.storage
        let allergens = CosmeticAllergens.declarable(composition, materials: materials, productType: recipe.productType)
        return CosmeticLabel(name: batch.recipeName, madeAt: batch.madeAt, bestBefore: batch.bestBefore,
                             grams: batch.remainingGrams ?? composition.totalGrams, gramsEstimated: composition.isEstimated,
                             storage: storage, inci: entries.map(\.name), unknownInci: entries.filter { !$0.known }.map(\.name),
                             allergens: allergens.map(\.name))
    }

    /// "Aqua, Glycerin, …, Linalool" as printed: the INCI names, then the
    /// declarable allergens the list does not name yet (Regulation (EC)
    /// 1223/2009 wants them in the ingredients list).
    public var inciText: String {
        let named = Set(inci.map { $0.lowercased() })
        return (inci + allergens.filter { !named.contains($0.lowercased()) }).joined(separator: ", ")
    }
}
