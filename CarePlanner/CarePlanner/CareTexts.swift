//
//  CareTexts.swift
//  CarePlanner
//
//  How the package's CarePlanner types read on screen: names of
//  categories, product types and units, quantities as the recipe gives
//  them, grams, shares and the hints of the plausibility check.
//

import BakePlannerCore
import Foundation

extension CosmeticMaterial.Category {
    var title: String {
        switch self {
        case .water: return String(localized: "Wasser")
        case .surfactant: return String(localized: "Tensid")
        case .oil: return String(localized: "Öl")
        case .butter: return String(localized: "Butter")
        case .wax: return String(localized: "Wachs")
        case .emulsifier: return String(localized: "Emulgator")
        case .thickener: return String(localized: "Verdicker")
        case .preservative: return String(localized: "Konservierer")
        case .fragrance: return String(localized: "Duft")
        case .active: return String(localized: "Wirkstoff")
        case .phAdjuster: return String(localized: "pH-Regler")
        case .other: return String(localized: "Sonstiges")
        }
    }

    var symbol: String {
        switch self {
        case .water: return "drop"
        case .surfactant: return "bubbles.and.sparkles"
        case .oil: return "drop.fill"
        case .butter, .wax: return "square.stack.3d.up"
        case .emulsifier: return "arrow.triangle.merge"
        case .thickener: return "circle.lefthalf.filled"
        case .preservative: return "shield"
        case .fragrance: return "leaf"
        case .active: return "sparkles"
        case .phAdjuster: return "gauge.with.dots.needle.50percent"
        case .other: return "questionmark.circle"
        }
    }
}

extension CosmeticProductType {
    var title: String {
        switch self {
        case .surfactant: return String(localized: "Tensidprodukt")
        case .emulsion: return String(localized: "Emulsion")
        case .gel: return String(localized: "Gel")
        case .anhydrous: return String(localized: "Wasserfrei")
        }
    }

    var symbol: String {
        switch self {
        case .surfactant: return "bubbles.and.sparkles"
        case .emulsion: return "flask"
        case .gel: return "drop.halffull"
        case .anhydrous: return "rectangle.portrait"
        }
    }
}

extension CosmeticQuantity.Unit {
    /// The short label after a number.
    var label: String {
        switch self {
        case .gram: return String(localized: "g")
        case .milliliter: return String(localized: "ml")
        case .measuringSpoon: return String(localized: "ML", comment: "Hobbythek measuring spoon, 2.5 ml")
        case .teaspoon: return String(localized: "TL", comment: "teaspoon")
        case .tablespoon: return String(localized: "EL", comment: "tablespoon")
        case .drop: return String(localized: "Tr.", comment: "drops")
        case .piece: return String(localized: "Stück")
        }
    }
}

extension CosmeticPreservation.Storage {
    var title: String {
        switch self {
        case .room: return String(localized: "Raumtemperatur")
        case .fridge: return String(localized: "Kühlschrank")
        case .freezer: return String(localized: "Gefrierfach")
        }
    }
}

enum CareFormat {

    /// An amount of money in the person's currency: "1,23 €".
    static func money(_ amount: Double) -> String {
        amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(2)))
    }

    /// The currency symbol for field titles: "€".
    static var currencySymbol: String { Locale.current.currencySymbol ?? "€" }

    /// A small share as on a data sheet: "0,305 %".
    static func allergenShare(_ share: Double) -> String {
        (share * 100).formatted(.number.precision(.fractionLength(0...3))) + " %"
    }

    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)))
    }

    /// "2–3", or "3" when both ends are the same.
    static func range(_ range: ClosedRange<Double>) -> String {
        range.lowerBound == range.upperBound ? number(range.upperBound) : "\(number(range.lowerBound))–\(number(range.upperBound))"
    }

    /// "1–2 ML", "ca. 16 ml", "15 Tr.".
    static func quantity(_ quantity: CosmeticQuantity) -> String {
        var amount = number(quantity.amount)
        if let upper = quantity.amountMax { amount += "–" + number(upper) }
        let text = "\(amount) \(quantity.unit.label)"
        return quantity.approximate ? String(localized: "ca. \(text)") : text
    }

    /// "12,5 g" or "≈ 12,5 g".
    static func grams(_ grams: Double, estimated: Bool) -> String {
        let value = grams.formatted(.number.precision(.fractionLength(grams < 10 ? 0...1 : 0...0)))
        return estimated ? "≈ \(value) g" : "\(value) g"
    }

    /// "7,2 %".
    static func share(_ share: Double) -> String {
        share.formatted(.percent.precision(.fractionLength(share < 0.01 ? 0...2 : 0...1)))
    }

    /// An HLB value to one decimal: "6,9".
    static func hlb(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }

    /// "12,5 %" from 12.5, as a recipe written in percent gives it.
    static func percent(_ percent: Double) -> String {
        (percent / 100).formatted(.percent.precision(.fractionLength(0...2)))
    }

    /// The name of what a position puts in.
    static func name(of content: CosmeticPosition.Content, materials: [String: CosmeticMaterial],
                     recipes: [String: CosmeticRecipe]) -> String {
        switch content {
        case .material(let id): return materials[id]?.name ?? String(localized: "Unbekannter Rohstoff")
        case .intermediate(let id): return recipes[id]?.name ?? String(localized: "Unbekanntes Rezept")
        }
    }

    /// A hint of the plausibility check as a sentence.
    /// One difference of a variant's formula: "+ Mandelöl 10 g", "– Jojobaöl 10 g", "Sheabutter: 15 g → 20 g".
    static func difference(_ difference: CosmeticRecipeVariants.Difference, materials: [String: CosmeticMaterial]) -> String {
        switch difference {
        case .added(let id, let grams):
            return "+ \(materials[id]?.name ?? id) \(CareFormat.grams(grams, estimated: false))"
        case .removed(let id, let grams):
            return "– \(materials[id]?.name ?? id) \(CareFormat.grams(grams, estimated: false))"
        case .changed(let id, let from, let to):
            return "\(materials[id]?.name ?? id): \(CareFormat.grams(from, estimated: false)) → \(CareFormat.grams(to, estimated: false))"
        }
    }

    /// What the recipe page says about preserving: no water, or by what.
    static func preservation(_ advice: CosmeticPreservationAdvice, materials: [String: CosmeticMaterial]) -> String {
        switch advice {
        case .anhydrous:
            return String(localized: "Wasserfrei – braucht keinen Konservierer, solange kein Wasser hineinkommt (trockener Spatel).")
        case .preserved(let ids):
            let names = ids.map { id -> String in
                guard let material = materials[id] else { return id }
                guard let range = material.effectivePHRange else { return material.name }
                return String(localized: "\(material.name) (wirkt bei pH \(CareFormat.range(range)))")
            }
            return names.formatted(.list(type: .and))
        case .unpreserved:
            return String(localized: "Keine – das Produkt enthält Wasser.")
        }
    }

    static func finding(_ finding: CosmeticFinding, materials: [String: CosmeticMaterial]) -> String {
        switch finding {
        case .outsideUsageRange(let id, let share, let range):
            let name = materials[id]?.name ?? id
            return String(localized: "\(name): \(CareFormat.share(share)), üblich sind \(CareFormat.share(range.lowerBound)) bis \(CareFormat.share(range.upperBound)).")
        case .sensitiveWithoutPreservative(let id):
            let name = materials[id]?.name ?? id
            return String(localized: "\(name) macht das Produkt anfälliger. Besser konservieren.")
        case .unpreserved(let days):
            return String(localized: "Ohne Konservierung etwa \(days) Tage haltbar.")
        case .unknownWeight:
            return String(localized: "Für eine Zutat ist das Gewicht unbekannt; Summe und Anteile lassen sie aus.")
        case .preservativeOutsidePH(let id, let range, let target):
            let name = materials[id]?.name ?? id
            return String(localized: "\(name) wirkt bei pH \(CareFormat.range(range)), das Rezept zielt auf \(CareFormat.range(target)).")
        }
    }
}
