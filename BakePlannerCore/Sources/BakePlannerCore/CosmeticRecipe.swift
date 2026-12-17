//
//  CosmeticRecipe.swift
//  BakePlannerCore
//
//  A CarePlanner recipe (docs/careplanner/Datenmodell.md): blocks of
//  positions — fixed, one of a choice, or optional — whose positions name a
//  raw material or an intermediate (a fat phase kept in the fridge) and may
//  offer alternatives; ways to preserve the product, each with its shelf
//  life; and steps that end at a temperature rather than after a time.
//

import Foundation

public enum CosmeticProductType: String, CaseIterable, Sendable, Codable {
    /// Shower gel, shampoo, wash gel: surfactants stirred lukewarm and thickened.
    case surfactant
    /// Cream, lotion: fat and water phase heated to 70 °C and stirred cold.
    case emulsion
    /// A thickener boiled up in water and cooled (starch deodorant).
    case gel
    /// No water: melted, poured, set (lip balm, balm, body butter).
    case anhydrous

    /// Whether the product holds water, and so can spoil without a preservative.
    public var containsWater: Bool { self != .anhydrous }

    /// A cautious shelf life when neither the recipe nor a preservation
    /// option names one: unpreserved surfactant products keep about two
    /// months, an unpreserved emulsion about a week in the fridge.
    public var defaultShelfLifeDays: Int {
        switch self {
        case .surfactant: return 56
        case .emulsion: return 7
        case .gel: return 14
        case .anhydrous: return 180
        }
    }

    /// The pH the product should end at, nil when no target applies.
    public var targetPH: ClosedRange<Double>? {
        switch self {
        case .surfactant: return 5.5...6.0
        case .emulsion: return 5.0...6.0
        case .gel, .anhydrous: return nil
        }
    }
}

public struct CosmeticPosition: Identifiable, Equatable, Hashable, Sendable, Codable {

    /// What the position puts in: a raw material, or a share of an
    /// intermediate made by another recipe.
    public enum Content: Equatable, Hashable, Sendable, Codable {
        case material(id: String)
        case intermediate(recipeID: String)
    }

    /// "Basiswasser replaces part of the water": the amount taken off the
    /// named position when this one is used.
    public struct Replacement: Equatable, Hashable, Sendable, Codable {
        public var positionID: String
        public var quantity: CosmeticQuantity

        public init(positionID: String, quantity: CosmeticQuantity) {
            self.positionID = positionID
            self.quantity = quantity
        }
    }

    public let id: String
    public var content: Content
    public var quantity: CosmeticQuantity
    /// Other ways to fill the position: each a list, so one material can
    /// stand in for a group ("6 g beeswax" or "3 g cocoa butter + 3 g
    /// beeswax").
    public var alternatives: [[CosmeticPosition]]
    /// Used only when chosen ("eventuell", "bei trockener Haut").
    public var optional: Bool
    public var condition: String
    /// The amount follows the material's dosing rule and the batch size,
    /// not `quantity` (which keeps what the recipe printed).
    public var followsDosingRule: Bool
    public var replaces: Replacement?
    /// In a recipe written in percent: this position takes what is left
    /// to 100 % (usually the water). Optional, so positions kept before read.
    public var storedFillsRest: Bool?

    public var fillsRest: Bool {
        get { storedFillsRest ?? false }
        set { storedFillsRest = newValue ? true : nil }
    }

    public init(id: String = UUID().uuidString, _ content: Content, _ quantity: CosmeticQuantity,
                alternatives: [[CosmeticPosition]] = [], optional: Bool = false, condition: String = "",
                followsDosingRule: Bool = false, replaces: Replacement? = nil) {
        self.id = id
        self.content = content
        self.quantity = quantity
        self.alternatives = alternatives
        self.optional = optional
        self.condition = condition
        self.followsDosingRule = followsDosingRule
        self.replaces = replaces
    }

    /// A position of a raw material.
    public static func material(_ id: String, _ quantity: CosmeticQuantity, position: String = UUID().uuidString,
                                alternatives: [[CosmeticPosition]] = [], optional: Bool = false,
                                followsDosingRule: Bool = false, replaces: Replacement? = nil) -> CosmeticPosition {
        CosmeticPosition(id: position, .material(id: id), quantity, alternatives: alternatives, optional: optional,
                         followsDosingRule: followsDosingRule, replaces: replaces)
    }
}

public struct CosmeticBlock: Identifiable, Equatable, Hashable, Sendable, Codable {

    public enum Role: String, CaseIterable, Sendable, Codable { case base, fatPhase, waterPhase, actives, fragrance, adjustment }

    public enum Kind: Equatable, Hashable, Sendable, Codable {
        case fixed
        /// One block of all those with the same group is used.
        case choice(group: String)
        /// Used only when chosen.
        case optional
    }

    public let id: String
    public var name: String
    public var role: Role
    public var kind: Kind
    public var condition: String
    public var positions: [CosmeticPosition]

    public init(id: String = UUID().uuidString, name: String, role: Role = .base, kind: Kind = .fixed,
                condition: String = "", positions: [CosmeticPosition]) {
        self.id = id
        self.name = name
        self.role = role
        self.kind = kind
        self.condition = condition
        self.positions = positions
    }
}

public struct CosmeticPreservation: Identifiable, Equatable, Hashable, Sendable, Codable {

    public enum Storage: String, Sendable, Codable { case room, fridge, freezer }

    public let id: String
    public var name: String
    /// Empty for "unpreserved" or "freeze".
    public var positions: [CosmeticPosition]
    public var shelfLifeDays: Int
    public var storage: Storage

    public init(id: String = UUID().uuidString, name: String, positions: [CosmeticPosition] = [],
                shelfLifeDays: Int, storage: Storage = .room) {
        self.id = id
        self.name = name
        self.positions = positions
        self.shelfLifeDays = max(1, shelfLifeDays)
        self.storage = storage
    }
}

public struct CosmeticStep: Identifiable, Equatable, Hashable, Sendable, Codable {

    /// "Heat to 70 °C" or "stir until hand-warm, 30 °C".
    public struct Temperature: Equatable, Hashable, Sendable, Codable {
        public enum Direction: String, Sendable, Codable { case heatTo, coolTo }
        public var celsius: Double
        public var direction: Direction

        public init(_ celsius: Double, _ direction: Direction) {
            self.celsius = celsius
            self.direction = direction
        }
    }

    public let id: String
    public var text: String
    /// The positions this step adds, which need not be those of one block
    /// (Q10 goes into the hot fat phase).
    public var positionIDs: [String]
    public var temperature: Temperature?
    /// A short wait inside the step, in minutes ("2–3 minutes to swell").
    public var waitMinutes: ClosedRange<Double>?
    /// A long rest after the step, in hours ("set in the fridge for a few hours").
    public var restHours: ClosedRange<Double>?
    /// Steps that must be done before this one; empty means "after the
    /// previous step". Two steps after the same one run side by side.
    public var after: [String]
    /// "Too thick → a little water".
    public var troubleshooting: [String]

    public init(id: String = UUID().uuidString, text: String, positionIDs: [String] = [], temperature: Temperature? = nil,
                waitMinutes: ClosedRange<Double>? = nil, restHours: ClosedRange<Double>? = nil, after: [String] = [],
                troubleshooting: [String] = []) {
        self.id = id
        self.text = text
        self.positionIDs = positionIDs
        self.temperature = temperature
        self.waitMinutes = waitMinutes
        self.restHours = restHours
        self.after = after
        self.troubleshooting = troubleshooting
    }
}

public struct CosmeticRecipe: Identifiable, Equatable, Hashable, Sendable, Codable {
    public let id: String
    public var name: String
    public var productType: CosmeticProductType
    /// Made to be kept and used by other recipes (a fat phase), not applied.
    public var isIntermediate: Bool
    /// What the recipe makes, as it says ("ca. 35 ml", "5 Stifte").
    public var yield: CosmeticQuantity?
    public var blocks: [CosmeticBlock]
    public var preservations: [CosmeticPreservation]
    public var steps: [CosmeticStep]
    /// Overrides the product type's target pH; nil uses the type's.
    public var targetPH: ClosedRange<Double>?
    /// How long the product keeps without a preservation option chosen
    /// (a fat phase: a year in the fridge); nil uses the product type's.
    public var storageLifeDays: Int?
    public var source: String
    public var notes: String
    /// The photo of the product, a file name in the app's photo folder.
    public var photoID: String?
    /// The person's own words to find it by ("Gesicht", "Winter");
    /// optional in the stored form, so recipes kept before still read.
    public var storedTags: [String]?
    public var storedFavorite: Bool?
    /// The recipe this one branched off ("Handcreme V2" of "Handcreme");
    /// nil for a recipe of its own. Optional, so recipes kept before read.
    public var variantOfID: String?
    /// Written in percent of this many grams: the editor shows and takes
    /// every amount as a share of it, and the amounts are kept in grams,
    /// so older versions and the recipe page read them as before. Nil for
    /// a recipe written in amounts.
    public var percentBaseGrams: Double?
    /// A fragrance blend kept to be put into other recipes, its amounts
    /// for 100 g of product; optional, so recipes kept before read.
    public var storedIsFragranceBlend: Bool?

    public var isFragranceBlend: Bool {
        get { storedIsFragranceBlend ?? false }
        set { storedIsFragranceBlend = newValue ? true : nil }
    }

    public var tags: [String] {
        get { storedTags ?? [] }
        set { storedTags = newValue.isEmpty ? nil : newValue }
    }

    public var isFavorite: Bool {
        get { storedFavorite ?? false }
        set { storedFavorite = newValue ? true : nil }
    }

    public init(id: String = UUID().uuidString, name: String, productType: CosmeticProductType, isIntermediate: Bool = false,
                yield: CosmeticQuantity? = nil, blocks: [CosmeticBlock], preservations: [CosmeticPreservation] = [],
                steps: [CosmeticStep] = [], targetPH: ClosedRange<Double>? = nil, storageLifeDays: Int? = nil,
                source: String = "", notes: String = "") {
        self.id = id
        self.name = name
        self.productType = productType
        self.isIntermediate = isIntermediate
        self.yield = yield
        self.blocks = blocks
        self.preservations = preservations
        self.steps = steps
        self.targetPH = targetPH
        self.storageLifeDays = storageLifeDays
        self.source = source
        self.notes = notes
    }

    /// The same recipe under another id (a received recipe whose id is
    /// already taken here).
    public init(copying recipe: CosmeticRecipe, id: String) {
        self.init(id: id, name: recipe.name, productType: recipe.productType, isIntermediate: recipe.isIntermediate,
                  yield: recipe.yield, blocks: recipe.blocks, preservations: recipe.preservations, steps: recipe.steps,
                  targetPH: recipe.targetPH, storageLifeDays: recipe.storageLifeDays, source: recipe.source, notes: recipe.notes)
        photoID = recipe.photoID
        storedTags = recipe.storedTags
        storedFavorite = recipe.storedFavorite
        variantOfID = recipe.variantOfID
        percentBaseGrams = recipe.percentBaseGrams
        storedIsFragranceBlend = recipe.storedIsFragranceBlend
    }
}

/// What the person stirring chose: which block of each choice group, which
/// optional blocks and positions, which alternative of a position (0 = the
/// position itself, 1… = its alternatives), and how to preserve.
public struct CosmeticSelection: Equatable, Hashable, Sendable, Codable {
    public var choices: [String: String]
    public var included: Set<String>
    public var alternatives: [String: Int]
    public var preservationID: String?

    public init(choices: [String: String] = [:], included: Set<String> = [], alternatives: [String: Int] = [:],
                preservationID: String? = nil) {
        self.choices = choices
        self.included = included
        self.alternatives = alternatives
        self.preservationID = preservationID
    }

    /// The selection with what `recipe` no longer has dropped — a choice
    /// block, an optional part, an alternative or a preservation option
    /// deleted in the editor or on another device.
    public func fitted(to recipe: CosmeticRecipe) -> CosmeticSelection {
        let blockIDs = Set(recipe.blocks.map(\.id))
        let positions = recipe.blocks.flatMap(\.positions)
        let alternativeCounts = Dictionary(positions.map { ($0.id, $0.alternatives.count) }, uniquingKeysWith: { first, _ in first })
        return CosmeticSelection(
            choices: choices.filter { blockIDs.contains($0.value) },
            included: included.filter { blockIDs.contains($0) || alternativeCounts[$0] != nil },
            alternatives: alternatives.filter { id, choice in choice > 0 && choice <= (alternativeCounts[id] ?? 0) },
            preservationID: preservationID.flatMap { id in recipe.preservations.contains { $0.id == id } ? id : nil })
    }
}

extension CosmeticRecipe {

    /// Whether any position names the material: in a block, an
    /// alternative or a preservation option.
    public func uses(materialID: String) -> Bool {
        allPositions.contains { $0.content == .material(id: materialID) }
    }

    /// The recipe with every position of `oldID` naming `newID` instead,
    /// alternatives and preservation options included; amounts, units and
    /// position ids stay, so steps and batches keep pointing at them.
    public func replacingMaterial(_ oldID: String, with newID: String) -> CosmeticRecipe {
        var recipe = self
        func replace(_ position: inout CosmeticPosition) {
            if position.content == .material(id: oldID) { position.content = .material(id: newID) }
            for group in position.alternatives.indices {
                for part in position.alternatives[group].indices { replace(&position.alternatives[group][part]) }
            }
        }
        for block in recipe.blocks.indices {
            for index in recipe.blocks[block].positions.indices { replace(&recipe.blocks[block].positions[index]) }
        }
        for option in recipe.preservations.indices {
            for index in recipe.preservations[option].positions.indices { replace(&recipe.preservations[option].positions[index]) }
        }
        return recipe
    }

    /// The recipe as an editor or a file may leave it, made consistent:
    /// amounts never negative or endless, a range "5–3 g" read as "5 g",
    /// shelf lives at least a day. Done before keeping it.
    public var normalized: CosmeticRecipe {
        var recipe = self
        func fix(_ quantity: CosmeticQuantity) -> CosmeticQuantity {
            CosmeticQuantity(quantity.amount, quantity.unit, upTo: quantity.amountMax, approximate: quantity.approximate)
        }
        func fix(_ position: inout CosmeticPosition) {
            position.quantity = fix(position.quantity)
            if let replaces = position.replaces {
                position.replaces = .init(positionID: replaces.positionID, quantity: fix(replaces.quantity))
            }
            for group in position.alternatives.indices {
                for part in position.alternatives[group].indices { fix(&position.alternatives[group][part]) }
            }
        }
        for block in recipe.blocks.indices {
            for index in recipe.blocks[block].positions.indices { fix(&recipe.blocks[block].positions[index]) }
        }
        for option in recipe.preservations.indices {
            recipe.preservations[option].shelfLifeDays = max(1, recipe.preservations[option].shelfLifeDays)
            for index in recipe.preservations[option].positions.indices { fix(&recipe.preservations[option].positions[index]) }
        }
        if let days = recipe.storageLifeDays { recipe.storageLifeDays = max(1, days) }
        if let base = recipe.percentBaseGrams, !(base.isFinite && base > 0) { recipe.percentBaseGrams = nil }
        // Only one position fills the rest, and only one that can; a mark
        // left on any other (made optional, its block made a choice) goes.
        let filler = CosmeticPercentFormula.fillerID(of: recipe)
        for block in recipe.blocks.indices {
            for index in recipe.blocks[block].positions.indices where recipe.blocks[block].positions[index].fillsRest {
                recipe.blocks[block].positions[index].fillsRest = recipe.blocks[block].positions[index].id == filler
                    && recipe.percentBaseGrams != nil
            }
        }
        // A blend is put into recipes, not kept in stock.
        if recipe.isFragranceBlend { recipe.isIntermediate = false }
        return recipe
    }

    /// Every position, alternatives and preservation options included.
    public var allPositions: [CosmeticPosition] {
        let direct = blocks.flatMap(\.positions) + preservations.flatMap(\.positions)
        return direct + direct.flatMap { $0.alternatives.flatMap { $0 } }
    }
}

extension CosmeticMaterial {

    /// The material with what `duplicate` knows added: its name and
    /// synonyms as synonyms, and values this one leaves empty (INCI,
    /// density, drop size, usage range, dosing rule, notes).
    public func absorbing(_ duplicate: CosmeticMaterial) -> CosmeticMaterial {
        var merged = self
        var synonyms = merged.synonyms
        for name in [duplicate.name] + duplicate.synonyms
        where name.caseInsensitiveCompare(merged.name) != .orderedSame
            && !synonyms.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame }) {
            synonyms.append(name)
        }
        merged.synonyms = synonyms
        if merged.inci.isEmpty { merged.inci = duplicate.inci }
        merged.density = merged.density ?? duplicate.density
        merged.bulkDensity = merged.bulkDensity ?? duplicate.bulkDensity
        merged.dropsPerMl = merged.dropsPerMl ?? duplicate.dropsPerMl
        merged.usageRange = merged.usageRange ?? duplicate.usageRange
        merged.dosingRule = merged.dosingRule ?? duplicate.dosingRule
        merged.maxTemperature = merged.maxTemperature ?? duplicate.maxTemperature
        merged.makesProductSensitive = merged.makesProductSensitive || duplicate.makesProductSensitive
        merged.notes += duplicate.notes.filter { !merged.notes.contains($0) }
        if merged.allergens?.isEmpty ?? true { merged.allergens = duplicate.allergens }
        merged.effectivePHRange = merged.effectivePHRange ?? duplicate.effectivePHRange
        merged.hlb = merged.hlb ?? duplicate.hlb
        if merged.pricePerGram == nil, duplicate.pricePerGram != nil {
            merged.packPrice = duplicate.packPrice
            merged.packGrams = duplicate.packGrams
        }
        return merged
    }
}
