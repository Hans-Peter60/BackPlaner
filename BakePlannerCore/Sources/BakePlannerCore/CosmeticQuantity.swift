//
//  CosmeticQuantity.swift
//  BakePlannerCore
//
//  An amount in a CarePlanner recipe, kept the way the recipe gives it —
//  grams, millilitres, Hobbythek measuring spoons, teaspoons, drops — and
//  turned into grams only for the sums, the percentages and the INCI list.
//  Grams that rest on an assumed density or drop size are marked estimated.
//

import Foundation

public struct CosmeticQuantity: Equatable, Hashable, Sendable, Codable {

    public enum Unit: String, CaseIterable, Sendable, Codable {
        case gram = "g"
        case milliliter = "ml"
        /// The Hobbythek measuring spoon, 2.5 ml.
        case measuringSpoon = "ML"
        case teaspoon = "TL"
        case tablespoon = "EL"
        case drop = "Tr"
        case piece = "Stück"

        /// Millilitres of one unit, nil for weights, drops and pieces.
        public var milliliters: Double? {
            switch self {
            case .milliliter: return 1
            case .measuringSpoon: return 2.5
            case .teaspoon: return 5
            case .tablespoon: return 15
            case .gram, .drop, .piece: return nil
            }
        }

        var isSpoon: Bool { self == .measuringSpoon || self == .teaspoon || self == .tablespoon }
    }

    /// The amount the recipe plans with; for a range ("1–2 ML, better start
    /// with one") the lower end.
    public var amount: Double
    /// The upper end of a range, nil for a single amount.
    public var amountMax: Double?
    public var unit: Unit
    /// "ca. 16 ml": the recipe itself calls the amount rough.
    public var approximate: Bool

    public init(_ amount: Double, _ unit: Unit, upTo amountMax: Double? = nil, approximate: Bool = false) {
        let lower = amount.isFinite ? max(0, amount) : 0
        self.amount = lower
        self.amountMax = amountMax.flatMap { $0.isFinite && $0 > lower ? $0 : nil }
        self.unit = unit
        self.approximate = approximate
    }

    /// The same quantity `factor` times, rounded to what one can measure.
    public func scaled(by factor: Double) -> CosmeticQuantity {
        guard factor.isFinite, factor > 0, factor != 1 else { return self }
        return CosmeticQuantity(amount * factor, unit, upTo: amountMax.map { $0 * factor }, approximate: approximate).measurable
    }

    /// Rounded to what one can measure: whole drops, half pieces, quarter
    /// spoons, and grams or millilitres to 0.1 below 10 and to whole
    /// numbers above, to 0.01 below 1. Nothing is rounded away (a
    /// preservative of a small batch keeps its 0.04 g), and nothing comes
    /// from nothing (an amount the recipe does not give stays 0).
    public var measurable: CosmeticQuantity {
        func round(_ value: Double) -> Double {
            guard value > 0 else { return 0 }
            switch unit {
            case .drop: return max(1, value.rounded())
            case .piece: return max(0.5, (value * 2).rounded() / 2)
            case .measuringSpoon, .teaspoon, .tablespoon: return max(0.25, (value * 4).rounded() / 4)
            case .gram, .milliliter:
                if value < 1 { return max(0.01, (value * 100).rounded() / 100) }
                return value < 10 ? (value * 10).rounded() / 10 : value.rounded()
            }
        }
        return CosmeticQuantity(round(amount), unit, upTo: amountMax.map(round), approximate: approximate)
    }
}

/// Grams of a quantity of one material, and whether they rest on an
/// assumption (a default density, a drop size).
public struct CosmeticGrams: Equatable, Sendable {
    public var grams: Double
    public var estimated: Bool

    public init(_ grams: Double, estimated: Bool) {
        self.grams = grams
        self.estimated = estimated
    }
}

public enum CosmeticQuantityConverter {

    /// The millilitres of a quantity, nil for grams and pieces. Drops use
    /// the material's drop size or its category's.
    public static func milliliters(of quantity: CosmeticQuantity, _ material: CosmeticMaterial) -> Double? {
        if quantity.unit == .drop {
            return quantity.amount / (material.usableDropsPerMl ?? material.category.defaultDropsPerMl)
        }
        return quantity.unit.milliliters.map { quantity.amount * $0 }
    }

    /// The grams of a quantity of `material`, nil for pieces. A solid
    /// measured with a spoon uses its bulk density (wax pastilles weigh far
    /// less per spoon than melted wax), everything else its density.
    public static func grams(of quantity: CosmeticQuantity, _ material: CosmeticMaterial) -> CosmeticGrams? {
        switch quantity.unit {
        case .gram:
            return CosmeticGrams(quantity.amount, estimated: false)
        case .piece:
            return nil
        default:
            guard let volume = milliliters(of: quantity, material) else { return nil }
            if quantity.unit.isSpoon, let bulk = material.usableBulkDensity ?? material.category.defaultBulkDensity {
                return CosmeticGrams(volume * bulk, estimated: material.usableBulkDensity == nil)
            }
            let density = material.usableDensity ?? material.category.defaultDensity
            // Water is water: its density is no assumption; a drop size always is unless given.
            let assumedDensity = material.usableDensity == nil && material.category != .water
            let assumedDrop = quantity.unit == .drop && material.usableDropsPerMl == nil
            return CosmeticGrams(volume * density, estimated: assumedDensity || assumedDrop)
        }
    }
}
