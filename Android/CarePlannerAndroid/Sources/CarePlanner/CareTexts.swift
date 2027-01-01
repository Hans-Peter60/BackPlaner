//
//  CareTexts.swift
//  CarePlanner (Android)
//
//  As on the iPhone (CarePlanner/CarePlanner/CareTexts.swift): how the package's CarePlanner types read on screen: names of
//  categories, product types and units, quantities as the recipe gives
//  them, grams, shares and the hints of the plausibility check. Numbers
//  and dates in the app's language (AppSettings.locale): Android does not
//  follow the device language on its own.
//

import BakePlannerCore
import Foundation

extension CosmeticMaterial.Category {
    var title: String {
        switch self {
        case .water: return String(localized: "Wasser", bundle: .module)
        case .surfactant: return String(localized: "Tensid", bundle: .module)
        case .oil: return String(localized: "Öl", bundle: .module)
        case .butter: return String(localized: "Butter", bundle: .module)
        case .wax: return String(localized: "Wachs", bundle: .module)
        case .emulsifier: return String(localized: "Emulgator", bundle: .module)
        case .thickener: return String(localized: "Verdicker", bundle: .module)
        case .preservative: return String(localized: "Konservierer", bundle: .module)
        case .fragrance: return String(localized: "Duft", bundle: .module)
        case .active: return String(localized: "Wirkstoff", bundle: .module)
        case .phAdjuster: return String(localized: "pH-Regler", bundle: .module)
        case .other: return String(localized: "Sonstiges", bundle: .module)
        }
    }
}

extension CosmeticProductType {
    var title: String {
        switch self {
        case .surfactant: return String(localized: "Tensidprodukt", bundle: .module)
        case .emulsion: return String(localized: "Emulsion", bundle: .module)
        case .gel: return String(localized: "Gel", bundle: .module)
        case .anhydrous: return String(localized: "Wasserfrei", bundle: .module)
        }
    }
}

extension CosmeticQuantity.Unit {
    /// The short label after a number.
    var label: String {
        switch self {
        case .gram: return String(localized: "g", bundle: .module)
        case .milliliter: return String(localized: "ml", bundle: .module)
        case .measuringSpoon: return String(localized: "ML", bundle: .module)
        case .teaspoon: return String(localized: "TL", bundle: .module)
        case .tablespoon: return String(localized: "EL", bundle: .module)
        case .drop: return String(localized: "Tr.", bundle: .module)
        case .piece: return String(localized: "Stück", bundle: .module)
        }
    }
}

extension CosmeticPreservation.Storage {
    var title: String {
        switch self {
        case .room: return String(localized: "Raumtemperatur", bundle: .module)
        case .fridge: return String(localized: "Kühlschrank", bundle: .module)
        case .freezer: return String(localized: "Gefrierfach", bundle: .module)
        }
    }
}

enum CareFormat {

    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).locale(AppSettings.locale))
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
        return quantity.approximate ? String(localized: "ca. \(text /*%@*/)", bundle: .module) : text
    }

    /// "12,5 g" or "≈ 12,5 g".
    static func grams(_ grams: Double, estimated: Bool) -> String {
        let value = grams.formatted(.number.precision(.fractionLength(grams < 10 ? 0...1 : 0...0)).locale(AppSettings.locale))
        return estimated ? "≈ \(value) g" : "\(value) g"
    }

    /// "7,2 %".
    static func share(_ share: Double) -> String {
        share.formatted(.percent.precision(.fractionLength(share < 0.01 ? 0...2 : 0...1)).locale(AppSettings.locale))
    }

    /// An HLB value to one decimal: "6,9".
    static func hlb(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)).locale(AppSettings.locale))
    }

    /// "12,5 %" from 12.5, as a recipe written in percent gives it.
    static func percent(_ percent: Double) -> String {
        (percent / 100).formatted(.percent.precision(.fractionLength(0...2)).locale(AppSettings.locale))
    }

    /// The name of what a position puts in.
    static func name(of content: CosmeticPosition.Content, materials: [String: CosmeticMaterial],
                     recipes: [String: CosmeticRecipe]) -> String {
        switch content {
        case .material(let id): return materials[id]?.name ?? String(localized: "Unbekannter Rohstoff", bundle: .module)
        case .intermediate(let id): return recipes[id]?.name ?? String(localized: "Unbekanntes Rezept", bundle: .module)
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
            return String(localized: "Wasserfrei – braucht keinen Konservierer, solange kein Wasser hineinkommt (trockener Spatel).", bundle: .module)
        case .preserved(let ids):
            let names = ids.map { id -> String in
                guard let material = materials[id] else { return id }
                guard let range = material.effectivePHRange else { return material.name }
                let name = material.name, ph = CareFormat.range(range)
                return String(localized: "\(name /*%@*/) (wirkt bei pH \(ph /*%@*/))", bundle: .module)
            }
            return names.joined(separator: ", ")
        case .unpreserved:
            return String(localized: "Keine – das Produkt enthält Wasser.", bundle: .module)
        }
    }

    /// An amount of money in the person's currency: "1,23 €".
    static func money(_ amount: Double) -> String {
        amount.formatted(.currency(code: AppSettings.locale.currency?.identifier ?? "EUR").precision(.fractionLength(2)).locale(AppSettings.locale))
    }

    /// The currency symbol for field titles: "€".
    static var currencySymbol: String { AppSettings.locale.currencySymbol ?? "€" }

    /// A small share as on a data sheet: "0,305 %".
    static func allergenShare(_ share: Double) -> String {
        (share * 100).formatted(.number.precision(.fractionLength(0...3)).locale(AppSettings.locale)) + " %"
    }

    static func finding(_ finding: CosmeticFinding, materials: [String: CosmeticMaterial]) -> String {
        switch finding {
        case .outsideUsageRange(let id, let share, let range):
            let name = materials[id]?.name ?? id
            return String(localized: "\(name /*%@*/): \(CareFormat.share(share) /*%@*/), üblich sind \(CareFormat.share(range.lowerBound) /*%@*/) bis \(CareFormat.share(range.upperBound) /*%@*/).", bundle: .module)
        case .sensitiveWithoutPreservative(let id):
            let name = materials[id]?.name ?? id
            return String(localized: "\(name /*%@*/) macht das Produkt anfälliger. Besser konservieren.", bundle: .module)
        case .unpreserved(let days):
            return String(localized: "Ohne Konservierung etwa \(days) Tage haltbar.", bundle: .module)
        case .unknownWeight:
            return String(localized: "Für eine Zutat ist das Gewicht unbekannt; Summe und Anteile lassen sie aus.", bundle: .module)
        case .preservativeOutsidePH(let id, let range, let target):
            let name = materials[id]?.name ?? id
            let ranges = CareFormat.range(range), targets = CareFormat.range(target)
            return String(localized: "\(name /*%@*/) wirkt bei pH \(ranges /*%@*/), das Rezept zielt auf \(targets /*%@*/).", bundle: .module)
        }
    }
}

extension Date {
    /// "2. Dez. 2026" in the app's language.
    var shortDay: String {
        formatted(.dateTime.day().month(.abbreviated).year().locale(AppSettings.locale))
    }

    /// "2. Dezember 2026, 14:05" in the app's language.
    var dayAndTime: String {
        formatted(.dateTime.day().month(.wide).year().hour().minute().locale(AppSettings.locale))
    }
}

/// Texts as list rows with keys of their own. Compose lays a whole Form
/// out as one lazy list and wants every key once in it: a text used as its
/// own key crashes the page when it repeats (two hints alike, the same note
/// twice) or appears in another section.
func keyedRows(_ texts: [String], _ prefix: String) -> [(key: String, text: String)] {
    texts.indices.map { (key: prefix + ":" + String($0), text: texts[$0]) }
}
