//
//  CosmeticComposition.swift
//  BakePlannerCore
//
//  What a CarePlanner batch is made of, in grams: the recipe's positions as
//  chosen (blocks, alternatives, optional parts, the preservation), scaled
//  to the batch size, with dosing rules applied ("1 drop per 10 ml"),
//  replacements taken off ("Basiswasser replaces part of the water") and
//  intermediates opened up into their own materials (10 g of a fat phase
//  are 10 g of its oils, emulsifier and butter in their proportions).
//  Nothing here is stored; it follows from the recipe and the materials.
//

import Foundation

public struct CosmeticComposition: Equatable, Sendable {

    /// A position as it goes into this batch.
    public struct Part: Equatable, Sendable {
        public var position: CosmeticPosition
        /// The amount to measure, in the recipe's unit.
        public var quantity: CosmeticQuantity
        /// Its weight; nil when it cannot be known (a piece, an unknown material).
        public var grams: CosmeticGrams?
    }

    /// Grams of one raw material, from one part (directly or through an intermediate).
    public struct Line: Equatable, Sendable {
        public var materialID: String
        public var grams: Double
        public var estimated: Bool
        public var positionID: String
        /// The intermediate recipe the material came in with, nil when added directly.
        public var intermediateID: String?
    }

    public var parts: [Part]
    public var lines: [Line]

    /// All grams of the batch.
    public var totalGrams: Double { lines.reduce(0) { $0 + $1.grams } }

    /// Whether any weight rests on an assumed density or drop size.
    public var isEstimated: Bool { lines.contains(where: \.estimated) }

    /// Positions whose weight is unknown: a piece, a material or an
    /// intermediate that cannot be found.
    public var unresolved: [CosmeticPosition] { parts.filter { $0.grams == nil }.map(\.position) }

    public func grams(of materialID: String) -> Double {
        lines.filter { $0.materialID == materialID }.reduce(0) { $0 + $1.grams }
    }

    /// The material's share of the batch (0…1).
    public func share(of materialID: String) -> Double {
        let total = totalGrams
        return total > 0 ? grams(of: materialID) / total : 0
    }

    /// The share of all materials of one category ("29 % wax").
    public func share(of category: CosmeticMaterial.Category, materials: [String: CosmeticMaterial]) -> Double {
        let total = totalGrams
        guard total > 0 else { return 0 }
        return lines.filter { materials[$0.materialID]?.category == category }.reduce(0) { $0 + $1.grams } / total
    }

    /// The materials in order of their first appearance, once each.
    public var materialIDs: [String] {
        var seen = Set<String>()
        return lines.map(\.materialID).filter { seen.insert($0).inserted }
    }
}

public enum CosmeticComposer {

    /// The positions a selection uses, in recipe order: blocks that are
    /// fixed, chosen in their group (the first of a group when nothing is
    /// chosen) or included; optional positions only when included; an
    /// alternative in place of its position when chosen; then the chosen
    /// preservation's positions.
    public static func positions(of recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection()) -> [CosmeticPosition] {
        var firstOfGroup: [String: String] = [:]
        for block in recipe.blocks {
            if case .choice(let group) = block.kind, firstOfGroup[group] == nil { firstOfGroup[group] = block.id }
        }
        var result: [CosmeticPosition] = []
        for block in recipe.blocks {
            switch block.kind {
            case .fixed: break
            case .choice(let group):
                // A choice whose block was deleted falls back to the group's first.
                let chosen = selection.choices[group].flatMap { id in recipe.blocks.contains { $0.id == id } ? id : nil }
                guard (chosen ?? firstOfGroup[group]) == block.id else { continue }
            case .optional:
                guard selection.included.contains(block.id) else { continue }
            }
            for position in block.positions where !position.optional || selection.included.contains(position.id) {
                let choice = selection.alternatives[position.id] ?? 0
                if choice > 0, choice <= position.alternatives.count {
                    result.append(contentsOf: position.alternatives[choice - 1])
                } else {
                    result.append(position)
                }
            }
        }
        if let id = selection.preservationID, let preservation = recipe.preservations.first(where: { $0.id == id }) {
            result.append(contentsOf: preservation.positions)
        }
        return result
    }

    /// The composition of a batch `factor` times the recipe.
    public static func compose(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection(), factor: Double = 1,
                               materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe] = [:]) -> CosmeticComposition {
        compose(recipe, selection, factor: factor, materials: materials, recipes: recipes, opening: [recipe.id])
    }

    /// The factor that makes about `grams` of the product.
    public static func factor(toMake grams: Double, _ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection(),
                              materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe] = [:]) -> Double {
        let base = compose(recipe, selection, materials: materials, recipes: recipes).totalGrams
        guard grams.isFinite, grams > 0, base > 0 else { return 1 }
        return grams / base
    }

    /// The volume of the batch in millilitres, from each raw material's
    /// density (the category's default where none is given, so a cream of
    /// water and oils comes out a little lighter than water). Nil when no
    /// line has a weight.
    public static func milliliters(of composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> Double? {
        guard !composition.lines.isEmpty else { return nil }
        let volume = composition.lines.reduce(0.0) { sum, line in
            let material = materials[line.materialID]
            let density = material?.usableDensity ?? material?.category.defaultDensity ?? 1
            return sum + line.grams / density
        }
        return volume > 0 ? volume : nil
    }

    /// The factor that fills a jar of `milliliters`: how often the recipe
    /// has to be made so its volume reaches the jar's. Nil when the recipe
    /// has no weight to go by (pieces, unknown materials).
    public static func factor(toFill milliliters: Double, _ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection(),
                              materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe] = [:]) -> Double? {
        guard milliliters.isFinite, milliliters > 0,
              let base = self.milliliters(of: compose(recipe, selection, materials: materials, recipes: recipes), materials: materials)
        else { return nil }
        return milliliters / base
    }

    /// The factor for a number of pieces ("10 lip balms" from a recipe for
    /// 5); nil when the recipe does not count pieces.
    public static func factor(pieces: Double, _ recipe: CosmeticRecipe) -> Double? {
        guard let yield = recipe.yield, yield.unit == .piece, yield.amount > 0, pieces.isFinite, pieces > 0 else { return nil }
        return pieces / yield.amount
    }

    private static func compose(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection, factor: Double,
                                materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe],
                                opening: Set<String>) -> CosmeticComposition {
        let factor = factor.isFinite && factor > 0 ? factor : 1
        let chosen = positions(of: recipe, selection)

        var parts: [CosmeticComposition.Part] = chosen.map { position in
            let quantity = position.quantity.scaled(by: factor)
            return CosmeticComposition.Part(position: position, quantity: quantity,
                                            grams: grams(of: quantity, position.content, materials: materials, recipes: recipes, opening: opening))
        }

        // Replacements: the replacing amount comes off the replaced position
        // – or, when an alternative of it is chosen, off that alternative's
        // first part. The amount to measure shrinks with the grams, also
        // when the two are given in different units (10 g off 100 ml water).
        for part in parts {
            guard let replacement = part.position.replaces,
                  let index = replacedIndex(replacement.positionID, in: parts, recipe: recipe, selection: selection),
                  let before = parts[index].grams else { continue }
            let taken = replacement.quantity.scaled(by: factor)
            guard let off = grams(of: taken, parts[index].position.content, materials: materials, recipes: recipes, opening: opening) else { continue }
            let left = max(0, before.grams - off.grams)
            parts[index].grams = CosmeticGrams(left, estimated: before.estimated || off.estimated)
            let quantity = parts[index].quantity
            let amount: Double
            if quantity.unit == taken.unit {
                amount = quantity.amount - taken.amount
            } else {
                amount = before.grams > 0 ? quantity.amount * left / before.grams : 0
            }
            parts[index].quantity = CosmeticQuantity(max(0, amount), quantity.unit, approximate: quantity.approximate).measurable
        }

        // An intermediate whose own weight is unknown (only pieces, or
        // nothing) cannot be split into its materials: it counts as unknown,
        // so the page says so instead of dropping it from the total.
        for index in parts.indices {
            guard case .intermediate(let recipeID) = parts[index].position.content, parts[index].grams != nil,
                  let inner = recipes[recipeID] else { continue }
            let made = compose(inner, CosmeticSelection(), factor: 1, materials: materials, recipes: recipes,
                               opening: opening.union([recipeID]))
            if made.totalGrams <= 0 { parts[index].grams = nil }
        }

        // Dosing rules follow the weight of everything else in the batch.
        let ruled = parts.indices.filter { index in
            guard parts[index].position.followsDosingRule, case .material(let id) = parts[index].position.content else { return false }
            return materials[id]?.dosingRule != nil
        }
        let rest = parts.indices.filter { !ruled.contains($0) }.reduce(0.0) { $0 + (parts[$1].grams?.grams ?? 0) }
        for index in ruled {
            guard case .material(let id) = parts[index].position.content, let material = materials[id],
                  let rule = material.dosingRule, rule.perGrams > 0 else { continue }
            let quantity = CosmeticQuantity(rule.amount.amount * rest / rule.perGrams, rule.amount.unit).measurable
            parts[index].quantity = quantity
            parts[index].grams = CosmeticQuantityConverter.grams(of: quantity, material)
        }

        var lines: [CosmeticComposition.Line] = []
        for part in parts {
            guard let weight = part.grams else { continue }
            switch part.position.content {
            case .material(let id):
                lines.append(.init(materialID: id, grams: weight.grams, estimated: weight.estimated, positionID: part.position.id, intermediateID: nil))
            case .intermediate(let recipeID):
                guard let inner = recipes[recipeID], !opening.contains(recipeID) else { continue }
                let made = compose(inner, CosmeticSelection(), factor: 1, materials: materials, recipes: recipes,
                                   opening: opening.union([recipeID]))
                let total = made.totalGrams
                guard total > 0 else { continue }
                for line in made.lines {
                    lines.append(.init(materialID: line.materialID, grams: weight.grams * line.grams / total,
                                       estimated: weight.estimated || line.estimated, positionID: part.position.id, intermediateID: recipeID))
                }
            }
        }
        return CosmeticComposition(parts: parts, lines: lines)
    }

    /// Where a replacement takes its amount from: the replaced position, or
    /// the first part of the alternative chosen for it.
    private static func replacedIndex(_ positionID: String, in parts: [CosmeticComposition.Part], recipe: CosmeticRecipe,
                                      selection: CosmeticSelection) -> Int? {
        if let index = parts.firstIndex(where: { $0.position.id == positionID }) { return index }
        guard let position = recipe.blocks.flatMap(\.positions).first(where: { $0.id == positionID }),
              let choice = selection.alternatives[positionID], choice > 0, choice <= position.alternatives.count,
              let first = position.alternatives[choice - 1].first else { return nil }
        return parts.firstIndex { $0.position.id == first.id }
    }

    /// Grams of a quantity of a material or an intermediate. An
    /// intermediate measured by volume counts as water-heavy (1 g/ml,
    /// estimated); recipes give fat phases in grams.
    private static func grams(of quantity: CosmeticQuantity, _ content: CosmeticPosition.Content,
                              materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe],
                              opening: Set<String>) -> CosmeticGrams? {
        switch content {
        case .material(let id):
            guard let material = materials[id] else { return nil }
            return CosmeticQuantityConverter.grams(of: quantity, material)
        case .intermediate(let recipeID):
            guard recipes[recipeID] != nil, !opening.contains(recipeID) else { return nil }
            if quantity.unit == .gram { return CosmeticGrams(quantity.amount, estimated: false) }
            return quantity.unit.milliliters.map { CosmeticGrams(quantity.amount * $0, estimated: true) }
        }
    }
}
