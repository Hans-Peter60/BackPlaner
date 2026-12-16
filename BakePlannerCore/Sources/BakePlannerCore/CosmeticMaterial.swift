//
//  CosmeticMaterial.swift
//  BakePlannerCore
//
//  A raw material of the CarePlanner app (docs/careplanner/Datenmodell.md):
//  an oil, a surfactant, a preservative … under the name the shop sells it
//  by, with what is needed to turn spoons and drops into grams, to write
//  the INCI list and to check a recipe. CarePlanner's data stay apart from
//  BakePlanner's and CookPlanner's; only the code is shared.
//

import Foundation

public struct CosmeticMaterial: Identifiable, Equatable, Hashable, Sendable, Codable {

    public enum Category: String, CaseIterable, Sendable, Codable {
        case water, surfactant, oil, butter, wax, emulsifier, thickener, preservative, fragrance, active, phAdjuster, other

        /// Grams per millilitre when the material gives none: oils and fats
        /// a little lighter than water, the rest as water.
        var defaultDensity: Double {
            switch self {
            case .oil, .fragrance: return 0.92
            case .butter: return 0.90
            case .wax: return 0.96
            default: return 1.0
            }
        }

        /// Drops per millilitre when the material gives none: essential
        /// oils run in smaller drops than watery liquids.
        var defaultDropsPerMl: Double {
            self == .fragrance ? 25 : 20
        }

        /// Grams per millilitre of a solid measured loose with a spoon
        /// (pastilles, flakes, chunks), when the material gives none.
        var defaultBulkDensity: Double? {
            switch self {
            case .wax: return 0.6
            case .butter: return 0.8
            default: return nil
            }
        }
    }

    /// One INCI name in a material and its share of it (0…1); nil when
    /// the share is unknown, then the parts with no share split what the
    /// others leave.
    public struct InciPart: Equatable, Hashable, Sendable, Codable {
        public var name: String
        public var share: Double?

        public init(_ name: String, share: Double? = nil) {
            self.name = name
            self.share = share
        }
    }

    /// How much of a material goes into a given amount of product:
    /// "1 drop per 10 ml".
    public struct DosingRule: Equatable, Hashable, Sendable, Codable {
        public var amount: CosmeticQuantity
        /// Grams (≈ millilitres) of product the amount is meant for.
        public var perGrams: Double

        public init(_ amount: CosmeticQuantity, perGrams: Double) {
            self.amount = amount
            self.perGrams = perGrams
        }
    }

    /// A remark shown wherever the material is used.
    public struct Note: Equatable, Hashable, Sendable, Codable {
        public enum Kind: String, Sendable, Codable { case handling, effect, troubleshooting }
        public var kind: Kind
        public var text: String

        public init(_ kind: Kind, _ text: String) {
            self.kind = kind
            self.text = text
        }
    }

    public let id: String
    public var name: String
    /// Other names for the same material: older trade names, spellings.
    public var synonyms: [String]
    public var category: Category
    /// Empty while nobody has said which INCI names the trade name stands for.
    public var inci: [InciPart]
    /// Grams per millilitre of the liquid (or melted) material. Zero,
    /// negative and endless values are no value (an editor field set to 0);
    /// decoded files skip this, so the converter reads the `usable…` values.
    public var density: Double? { didSet { density = Self.usable(density) } }
    /// Grams per millilitre when a solid is measured loose with a spoon.
    public var bulkDensity: Double? { didSet { bulkDensity = Self.usable(bulkDensity) } }
    public var dropsPerMl: Double? { didSet { dropsPerMl = Self.usable(dropsPerMl) } }

    /// A conversion value that can be divided and multiplied by, or nil.
    static func usable(_ value: Double?) -> Double? {
        value.flatMap { $0 > 0 && $0.isFinite ? $0 : nil }
    }

    public var usableDensity: Double? { Self.usable(density) }
    public var usableBulkDensity: Double? { Self.usable(bulkDensity) }
    public var usableDropsPerMl: Double? { Self.usable(dropsPerMl) }
    /// Usual share in a finished product (0…1), for the plausibility check.
    public var usageRange: ClosedRange<Double>?
    public var dosingRule: DosingRule?
    /// Added only below this temperature (°C): heat-sensitive actives.
    public var maxTemperature: Double?
    /// Makes a product spoil sooner (lecithin), so it should be preserved.
    public var makesProductSensitive: Bool
    public var notes: [Note]
    /// Fragrance allergens the material brings in (Linalool, Limonene …)
    /// and their share of it; nil in documents from before they were kept.
    public var allergens: [CosmeticAllergen]?
    /// The pH range a preservative works in; nil when not known or not a
    /// preservative.
    public var effectivePHRange: ClosedRange<Double>?
    /// What a pack costs, in the person's currency, and how many grams it
    /// holds; both together give the price per gram for the cost of a batch.
    public var packPrice: Double?
    public var packGrams: Double?
    /// The HLB value: for an emulsifier its own, for an oil, a butter or a
    /// wax the HLB an oil-in-water emulsion of it needs ("required HLB").
    /// Nil when not known; optional, so materials kept before read.
    public var hlb: Double?

    /// Whether the HLB value means "needs" (oil phase) rather than "brings" (emulsifier).
    public var isOilPhase: Bool { [.oil, .butter, .wax].contains(category) }

    /// Whether an HLB value says anything about this material.
    public var takesHLB: Bool { isOilPhase || category == .emulsifier }

    /// Grams of a volume of the liquid (or melted) material, by its own
    /// density or the category's estimate: a 100 ml bottle of oil as grams.
    public func grams(ofMilliliters milliliters: Double) -> Double {
        milliliters * (usableDensity ?? category.defaultDensity)
    }

    /// Price per gram; nil until both pack values are there and usable.
    public var pricePerGram: Double? {
        guard let price = packPrice, let grams = Self.usable(packGrams), price >= 0, price.isFinite else { return nil }
        return price / grams
    }

    public init(id: String = UUID().uuidString, name: String, synonyms: [String] = [], category: Category,
                inci: [InciPart] = [], density: Double? = nil, bulkDensity: Double? = nil, dropsPerMl: Double? = nil,
                usageRange: ClosedRange<Double>? = nil, dosingRule: DosingRule? = nil, maxTemperature: Double? = nil,
                makesProductSensitive: Bool = false, notes: [Note] = [], allergens: [CosmeticAllergen]? = nil,
                effectivePHRange: ClosedRange<Double>? = nil, packPrice: Double? = nil, packGrams: Double? = nil) {
        self.id = id
        self.name = name
        self.synonyms = synonyms
        self.category = category
        self.inci = inci
        self.density = density.flatMap { $0 > 0 && $0.isFinite ? $0 : nil }
        self.bulkDensity = bulkDensity.flatMap { $0 > 0 && $0.isFinite ? $0 : nil }
        self.dropsPerMl = dropsPerMl.flatMap { $0 > 0 && $0.isFinite ? $0 : nil }
        self.usageRange = usageRange
        self.dosingRule = dosingRule
        self.maxTemperature = maxTemperature
        self.makesProductSensitive = makesProductSensitive
        self.notes = notes
        self.allergens = allergens
        self.effectivePHRange = effectivePHRange
        self.packPrice = packPrice
        self.packGrams = packGrams
    }

    /// The INCI parts with every share filled in: parts without a share
    /// split what the given shares leave, equally. Empty when the INCI
    /// names are not known.
    public var resolvedInci: [(name: String, share: Double)] {
        let given = inci.compactMap(\.share).reduce(0, +)
        let open = inci.filter { $0.share == nil }.count
        let rest = open > 0 ? max(0, 1 - given) / Double(open) : 0
        return inci.map { (name: $0.name, share: $0.share ?? rest) }
    }
}
