//
//  CosmeticPercentFormula.swift
//  BakePlannerCore
//
//  A cosmetic recipe written in percent, the way people formulate their
//  own: every amount a share of a batch size, one position (usually the
//  water) taking what is left to 100 %. The amounts stay in grams in the
//  recipe – the percentages are only how the editor shows and takes them –
//  so the recipe page, batches, backups and older versions read them as
//  before. The sum is taken over the recipe as it is usually made: fixed
//  blocks, the first block of each choice, the first way to preserve.
//

import Foundation

public enum CosmeticPercentFormula {

    /// The selection the percentages add up over: nothing optional, the
    /// first block of each choice group, the first way to preserve.
    public static func referenceSelection(of recipe: CosmeticRecipe) -> CosmeticSelection {
        CosmeticSelection(preservationID: recipe.preservations.first?.id)
    }

    /// The recipe written in percent: every amount that has a weight
    /// turned into grams (drops, spoons and millilitres through the
    /// material's density), the batch size the total of those grams.
    /// Pieces and amounts without a known weight stay as they are.
    public static func start(_ recipe: CosmeticRecipe, materials: [String: CosmeticMaterial],
                             recipes: [String: CosmeticRecipe] = [:]) -> CosmeticRecipe {
        var result = recipe
        func convert(_ position: inout CosmeticPosition) {
            if let grams = grams(of: position.quantity, position.content, materials: materials, recipes: recipes) {
                position.quantity = CosmeticQuantity(rounded(grams), .gram, approximate: position.quantity.approximate)
            }
            if let replaces = position.replaces,
               let target = recipe.allPositions.first(where: { $0.id == replaces.positionID }),
               let grams = grams(of: replaces.quantity, target.content, materials: materials, recipes: recipes) {
                position.replaces = .init(positionID: replaces.positionID, quantity: CosmeticQuantity(rounded(grams), .gram))
            }
            for group in position.alternatives.indices {
                for part in position.alternatives[group].indices { convert(&position.alternatives[group][part]) }
            }
        }
        for block in result.blocks.indices {
            for index in result.blocks[block].positions.indices { convert(&result.blocks[block].positions[index]) }
        }
        for option in result.preservations.indices {
            for index in result.preservations[option].positions.indices { convert(&result.preservations[option].positions[index]) }
        }
        let total = CosmeticComposer.compose(result, referenceSelection(of: result), materials: materials, recipes: recipes).totalGrams
        result.percentBaseGrams = total > 0 ? rounded(total) : 100
        return result
    }

    /// Back to amounts: the grams stay, nothing fills the rest any more.
    public static func stop(_ recipe: CosmeticRecipe) -> CosmeticRecipe {
        var result = recipe
        result.percentBaseGrams = nil
        for block in result.blocks.indices {
            for index in result.blocks[block].positions.indices { result.blocks[block].positions[index].fillsRest = false }
        }
        return result
    }

    /// The position that fills up to 100 %, nil when none does. A mark on
    /// a position that can no longer fill (made optional, put under a
    /// dosing rule, its block made a choice) does not count: it would grow
    /// without the sum ever moving.
    public static func fillerID(of recipe: CosmeticRecipe) -> String? {
        recipe.blocks.flatMap(\.positions).first { $0.fillsRest && canFill($0, in: recipe) }?.id
    }

    /// Whether a position can fill the rest: a raw material in a block
    /// that is always used, not optional, not following a dosing rule.
    public static func canFill(_ position: CosmeticPosition, in recipe: CosmeticRecipe) -> Bool {
        guard case .material = position.content, !position.optional, !position.followsDosingRule else { return false }
        return recipe.blocks.contains { $0.kind == .fixed && $0.positions.contains { $0.id == position.id } }
    }

    /// Makes the position with `id` fill the rest (nil: none), and fills.
    public static func setFiller(_ id: String?, in recipe: inout CosmeticRecipe, materials: [String: CosmeticMaterial],
                                 recipes: [String: CosmeticRecipe] = [:]) {
        let original = recipe
        for block in recipe.blocks.indices {
            for index in recipe.blocks[block].positions.indices {
                let position = original.blocks[block].positions[index]
                recipe.blocks[block].positions[index].fillsRest = position.id == id && canFill(position, in: original)
            }
        }
        fill(&recipe, materials: materials, recipes: recipes)
    }

    /// The share of the batch size the position (or a part of an
    /// alternative) puts in, in percent. A position of the usual recipe
    /// counts as it goes in – the water less what Basiswasser replaces of
    /// it, a preservative as its dosing rule makes it –, any other by its
    /// own amount. Nil without a batch size or a known weight.
    public static func percent(ofPosition id: String, in recipe: CosmeticRecipe, materials: [String: CosmeticMaterial],
                               recipes: [String: CosmeticRecipe] = [:]) -> Double? {
        guard let base = recipe.percentBaseGrams, base > 0 else { return nil }
        let composition = CosmeticComposer.compose(recipe, referenceSelection(of: recipe), materials: materials, recipes: recipes)
        if let part = composition.parts.first(where: { $0.position.id == id }) {
            return part.grams.map { $0.grams / base * 100 }
        }
        guard let position = recipe.allPositions.first(where: { $0.id == id }),
              let grams = grams(of: position.quantity, position.content, materials: materials, recipes: recipes) else { return nil }
        return grams / base * 100
    }

    /// The sum of the usual recipe in percent of the batch size; 100 when
    /// it adds up. Nil without a batch size.
    public static func sum(of recipe: CosmeticRecipe, materials: [String: CosmeticMaterial],
                           recipes: [String: CosmeticRecipe] = [:]) -> Double? {
        guard let base = recipe.percentBaseGrams, base > 0 else { return nil }
        let total = CosmeticComposer.compose(recipe, referenceSelection(of: recipe), materials: materials, recipes: recipes).totalGrams
        return total / base * 100
    }

    /// Sets the share of a position or of a part of an alternative; the
    /// amount becomes grams of the batch size, and the rest is filled
    /// again. Nothing for the position that fills the rest.
    public static func setPercent(_ percent: Double, ofPosition id: String, in recipe: inout CosmeticRecipe,
                                  materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe] = [:]) {
        guard let base = recipe.percentBaseGrams, base > 0, percent.isFinite, id != fillerID(of: recipe) else { return }
        let grams = rounded(max(0, percent) * base / 100)
        func set(_ position: inout CosmeticPosition) {
            position.quantity = CosmeticQuantity(grams, .gram, approximate: position.quantity.approximate)
        }
        if recipe.position(id: id) != nil {
            recipe.updatePosition(id: id, set)
        } else if let owner = recipe.allPositions.first(where: { $0.alternatives.contains { $0.contains { $0.id == id } } }) {
            recipe.updatePart(id: id, ofPosition: owner.id, set)
        }
        fill(&recipe, materials: materials, recipes: recipes)
    }

    /// A new batch size: every amount grows or shrinks with it – in grams,
    /// and also the drops or spoons of a fragrance blend put in later –,
    /// so the percentages stay.
    public static func setBase(_ grams: Double, in recipe: inout CosmeticRecipe, materials: [String: CosmeticMaterial],
                               recipes: [String: CosmeticRecipe] = [:]) {
        guard let old = recipe.percentBaseGrams, old > 0, grams.isFinite, grams > 0 else { return }
        let factor = grams / old
        func scale(_ quantity: CosmeticQuantity) -> CosmeticQuantity {
            return CosmeticQuantity(rounded(quantity.amount * factor), quantity.unit, upTo: quantity.amountMax.map { rounded($0 * factor) },
                                    approximate: quantity.approximate)
        }
        func scale(_ position: inout CosmeticPosition) {
            position.quantity = scale(position.quantity)
            if let replaces = position.replaces {
                position.replaces = .init(positionID: replaces.positionID, quantity: scale(replaces.quantity))
            }
            for group in position.alternatives.indices {
                for part in position.alternatives[group].indices { scale(&position.alternatives[group][part]) }
            }
        }
        for block in recipe.blocks.indices {
            for index in recipe.blocks[block].positions.indices { scale(&recipe.blocks[block].positions[index]) }
        }
        for option in recipe.preservations.indices {
            for index in recipe.preservations[option].positions.indices { scale(&recipe.preservations[option].positions[index]) }
        }
        recipe.percentBaseGrams = grams
        fill(&recipe, materials: materials, recipes: recipes)
    }

    /// The position that fills the rest gets what the others leave of the
    /// batch size, never less than nothing. A preservative following a
    /// dosing rule grows with the rest, so the amount is found in a few
    /// rounds rather than in one subtraction.
    public static func fill(_ recipe: inout CosmeticRecipe, materials: [String: CosmeticMaterial],
                            recipes: [String: CosmeticRecipe] = [:]) {
        guard let base = recipe.percentBaseGrams, base > 0, let id = fillerID(of: recipe),
              let current = recipe.position(id: id) else { return }
        let selection = referenceSelection(of: recipe)
        // A filler without a known weight (no raw material chosen yet, or
        // one that is gone) is no part of the sum: filling would only make
        // it grow, so it stays as it is.
        let before = CosmeticComposer.compose(recipe, selection, materials: materials, recipes: recipes)
        guard before.parts.contains(where: { $0.position.id == id && $0.grams != nil }) else { return }
        var amount = current.quantity.unit == .gram ? current.quantity.amount : base
        for _ in 0..<8 {
            let trial = amount
            recipe.updatePosition(id: id) { $0.quantity = CosmeticQuantity(trial, .gram) }
            let total = CosmeticComposer.compose(recipe, selection, materials: materials, recipes: recipes).totalGrams
            let difference = base - total
            if abs(difference) < 0.005 { break }
            let next = max(0, amount + difference)
            if next == amount { break }
            amount = next
        }
        let final = rounded(amount)
        recipe.updatePosition(id: id) { $0.quantity = CosmeticQuantity(final, .gram) }
    }

    // MARK: Helpers

    /// Grams kept to a millionth: a share typed as 5 % stays 5 %, and a
    /// batch size typed digit by digit (2, 20, 200 g) loses nothing on the
    /// way, while the noise of a division is gone.
    static func rounded(_ grams: Double) -> Double {
        (grams * 1_000_000).rounded() / 1_000_000
    }

    private static func grams(of quantity: CosmeticQuantity, _ content: CosmeticPosition.Content,
                              materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) -> Double? {
        switch content {
        case .material(let id):
            guard let material = materials[id] else { return nil }
            return CosmeticQuantityConverter.grams(of: quantity, material)?.grams
        case .intermediate(let recipeID):
            guard recipes[recipeID] != nil else { return nil }
            if quantity.unit == .gram { return quantity.amount }
            return quantity.unit.milliliters.map { quantity.amount * $0 }
        }
    }
}
