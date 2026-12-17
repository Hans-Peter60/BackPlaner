//
//  CosmeticRecipeVariants.swift
//  BakePlannerCore
//
//  A variant of a CarePlanner recipe: the same cream "für den Winter" with
//  more fat phase, kept as a branch of the original rather than a copy
//  that drifts away unnoticed. Variants stay one level deep (a variant of
//  a variant branches off the same original), are listed under their
//  original, and the page of a variant says how its formula differs.
//

import Foundation

public enum CosmeticRecipeVariants {

    /// "Handcreme V2", "Handcreme V3" …: the first free number after the
    /// original and its variants, as BakePlanner names its variants.
    public static func name(for original: CosmeticRecipe, among recipes: [CosmeticRecipe]) -> String {
        let family = [original] + variants(of: original, in: recipes)
        return AdjustedRecipe.variantName(original: original.name, among: family.map(\.name))
    }

    /// A new recipe branched off `original`: the same formula and steps
    /// under a new id and name, without the photo and the favourite mark.
    /// Branching a variant branches its original, so the family stays flat.
    public static func variant(of original: CosmeticRecipe, named name: String, id: String = UUID().uuidString) -> CosmeticRecipe {
        var variant = CosmeticRecipe(copying: original, id: id)
        variant.name = name
        variant.photoID = nil
        variant.isFavorite = false
        variant.variantOfID = original.variantOfID ?? original.id
        return variant
    }

    /// The variants of `original` among `recipes`, by name.
    public static func variants(of original: CosmeticRecipe, in recipes: [CosmeticRecipe]) -> [CosmeticRecipe] {
        recipes.filter { $0.variantOfID == original.id && $0.id != original.id }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// The original of `recipe` when it is a variant and the original is
    /// still there.
    public static func original(of recipe: CosmeticRecipe, in recipes: [CosmeticRecipe]) -> CosmeticRecipe? {
        guard let id = recipe.variantOfID else { return nil }
        return recipes.first { $0.id == id }
    }

    /// A row of the recipe list: a recipe, and whether it stands under its
    /// original.
    public struct Row: Equatable, Sendable {
        public var recipe: CosmeticRecipe
        public var isVariant: Bool
    }

    /// The recipes in list order: each original followed by its variants.
    /// A variant whose original is not in the list (filtered out, deleted)
    /// stands on its own.
    public static func grouped(_ recipes: [CosmeticRecipe]) -> [Row] {
        let ids = Set(recipes.map(\.id))
        var rows: [Row] = []
        for recipe in recipes where recipe.variantOfID.map({ !ids.contains($0) || $0 == recipe.id }) ?? true {
            rows.append(Row(recipe: recipe, isVariant: false))
            for variant in variants(of: recipe, in: recipes) {
                rows.append(Row(recipe: variant, isVariant: true))
            }
        }
        // A variant of a variant, or two recipes pointing at each other
        // (only from a file or a later version): never placed above, so
        // it stands on its own rather than vanishing from the list.
        let placed = Set(rows.map(\.recipe.id))
        for recipe in recipes where !placed.contains(recipe.id) {
            rows.append(Row(recipe: recipe, isVariant: false))
        }
        return rows
    }

    // MARK: Differences

    /// How a variant's formula differs from its original: per raw material
    /// the grams of one recipe each, at factor 1 with the default choices.
    public enum Difference: Equatable, Sendable {
        case added(materialID: String, grams: Double)
        case removed(materialID: String, grams: Double)
        case changed(materialID: String, from: Double, to: Double)
    }

    /// The differences between `variant` and `original`, in the order of
    /// the variant's formula, then what the original had and the variant
    /// dropped. Differences under a tenth of a gram do not count.
    public static func differences(_ variant: CosmeticRecipe, from original: CosmeticRecipe,
                                   materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) -> [Difference] {
        let before = CosmeticComposer.compose(original, materials: materials, recipes: recipes)
        let after = CosmeticComposer.compose(variant, materials: materials, recipes: recipes)
        func grams(_ composition: CosmeticComposition, _ id: String) -> Double {
            composition.lines.filter { $0.materialID == id }.reduce(0) { $0 + $1.grams }
        }
        var differences: [Difference] = []
        for id in after.materialIDs {
            let now = grams(after, id), was = grams(before, id)
            if was == 0 {
                differences.append(.added(materialID: id, grams: now))
            } else if abs(now - was) >= 0.05 {
                differences.append(.changed(materialID: id, from: was, to: now))
            }
        }
        for id in before.materialIDs where !after.materialIDs.contains(id) {
            differences.append(.removed(materialID: id, grams: grams(before, id)))
        }
        return differences
    }
}
