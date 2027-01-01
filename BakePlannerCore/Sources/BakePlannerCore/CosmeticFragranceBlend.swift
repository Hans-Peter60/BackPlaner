//
//  CosmeticFragranceBlend.swift
//  BakePlannerCore
//
//  Fragrance blends of one's own ("Guten Morgen": orange, litsea,
//  lavender) kept as recipes of their own, their amounts for 100 g of
//  product, and put into another recipe as a fragrance block scaled to its
//  size. The block is a copy: the recipe keeps its scent when the blend is
//  changed later, and its essential oils count like any other – for the
//  allergens on the label, the stock and the shopping list.
//

import Foundation

public enum CosmeticFragranceBlend {

    /// The product weight a blend's amounts are written for.
    public static let referenceGrams = 100.0

    /// The blends among `recipes`, by name.
    public static func blends(in recipes: [CosmeticRecipe]) -> [CosmeticRecipe] {
        recipes.filter(\.isFragranceBlend).sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// Puts `blend` into `recipe` as a new fragrance block at the end,
    /// scaled from 100 g to what the recipe makes as written. When the
    /// recipe already offers scents to choose from, the new one joins
    /// their group. The new block's id; nil when the blend has nothing in it.
    @discardableResult
    public static func insert(_ blend: CosmeticRecipe, into recipe: inout CosmeticRecipe,
                              materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe] = [:]) -> String? {
        let positions = CosmeticComposer.positions(of: blend)
        guard !positions.isEmpty else { return nil }
        // The recipe's own weight, without the scents already in it.
        var plain = recipe
        plain.blocks.removeAll { $0.role == .fragrance }
        let grams = CosmeticComposer.compose(plain, CosmeticSelection(), materials: materials, recipes: recipes).totalGrams
        let factor = grams > 0 ? grams / referenceGrams : 1
        let copies = positions.map { position in
            CosmeticPosition(position.content, position.quantity.scaled(by: factor), optional: position.optional,
                             condition: position.condition, followsDosingRule: position.followsDosingRule)
        }
        let group = recipe.blocks.lazy.compactMap { block -> String? in
            guard block.role == .fragrance, case .choice(let group) = block.kind else { return nil }
            return group
        }.first
        let block = CosmeticBlock(name: blend.name, role: .fragrance, kind: group.map { .choice(group: $0) } ?? .fixed,
                                  positions: copies)
        recipe.blocks.append(block)
        return block.id
    }
}
