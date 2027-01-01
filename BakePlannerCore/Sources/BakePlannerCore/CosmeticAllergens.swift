//
//  CosmeticAllergens.swift
//  BakePlannerCore
//
//  The fragrance allergens the EU wants named on a cosmetic's label when
//  they pass a threshold (Regulation (EC) 1223/2009, Annex III: 0.001 % in
//  a leave-on product, 0.01 % in one that is rinsed off). A raw material —
//  an essential oil, a perfume, a preservative with benzyl alcohol — says
//  which allergens it brings in and their share of it; CarePlanner sums
//  them over the batch and puts those above the threshold on the label.
//  For one's own use that is information, when a jar is given away it is
//  what the recipient needs.
//

import Foundation

/// One allergen in a raw material: its INCI name and its share of the
/// material (0…1); nil when the share is not known, then the allergen is
/// declared whenever the material goes in.
public struct CosmeticAllergen: Equatable, Hashable, Sendable, Codable {
    public var name: String
    public var share: Double?

    public init(_ name: String, share: Double? = nil) {
        self.name = name
        self.share = share
    }
}

public enum CosmeticAllergens {

    /// An allergen in a batch and the share of the batch it makes up.
    public struct Entry: Equatable, Sendable {
        public var name: String
        /// 0…1 of the batch; nil when a material does not give its share.
        public var share: Double?
        /// The materials it comes from, by falling contribution.
        public var materialIDs: [String]
    }

    /// The 26 fragrance allergens of Annex III as INCI names, for picking
    /// in the editor; others can still be typed.
    public static let known: [String] = [
        "Alpha-Isomethyl Ionone", "Amyl Cinnamal", "Amylcinnamyl Alcohol", "Anise Alcohol", "Benzyl Alcohol",
        "Benzyl Benzoate", "Benzyl Cinnamate", "Benzyl Salicylate", "Butylphenyl Methylpropional", "Cinnamal",
        "Cinnamyl Alcohol", "Citral", "Citronellol", "Coumarin", "Eugenol", "Evernia Furfuracea Extract",
        "Evernia Prunastri Extract", "Farnesol", "Geraniol", "Hexyl Cinnamal", "Hydroxycitronellal",
        "Hydroxyisohexyl 3-Cyclohexene Carboxaldehyde", "Isoeugenol", "Limonene", "Linalool", "Methyl 2-Octynoate",
    ]

    /// The share of the batch (0…1) from which an allergen is named:
    /// products that are rinsed off (surfactant products) 0.01 %, those
    /// that stay on the skin 0.001 %.
    public static func threshold(for productType: CosmeticProductType) -> Double {
        productType == .surfactant ? 0.0001 : 0.00001
    }

    /// The allergens of a batch above the threshold of its product type,
    /// by falling share; those with an unknown share last.
    public static func declarable(_ composition: CosmeticComposition, materials: [String: CosmeticMaterial],
                                  productType: CosmeticProductType) -> [Entry] {
        let total = composition.totalGrams
        guard total > 0 else { return [] }
        var order: [String] = []
        var names: [String: String] = [:]
        var grams: [String: Double] = [:]
        var unknown: Set<String> = []
        var sources: [String: [(id: String, grams: Double)]] = [:]
        for line in composition.lines where line.grams > 0 {
            guard let material = materials[line.materialID], let allergens = material.allergens else { continue }
            for allergen in allergens {
                let name = allergen.name.trimmingCharacters(in: .whitespaces)
                let key = name.lowercased()
                guard !key.isEmpty else { continue }
                if grams[key] == nil { order.append(key); grams[key] = 0; names[key] = name }
                if let share = allergen.share {
                    grams[key, default: 0] += line.grams * share
                    sources[key, default: []].append((line.materialID, line.grams * share))
                } else {
                    unknown.insert(key)
                    sources[key, default: []].append((line.materialID, 0))
                }
            }
        }
        let threshold = threshold(for: productType)
        var entries: [Entry] = []
        for key in order {
            let share = grams[key, default: 0] / total
            let isUnknown = unknown.contains(key)
            guard isUnknown || share >= threshold else { continue }
            let name = names[key] ?? key
            var ids: [String] = []
            for source in sources[key, default: []].sorted(by: { $0.grams > $1.grams }) where !ids.contains(source.id) {
                ids.append(source.id)
            }
            entries.append(Entry(name: name, share: isUnknown ? nil : share, materialIDs: ids))
        }
        return entries.enumerated().sorted { a, b in
            switch (a.element.share, b.element.share) {
            case let (x?, y?): return x != y ? x > y : a.offset < b.offset
            case (nil, nil): return a.offset < b.offset
            case (nil, _): return false
            case (_, nil): return true
            }
        }.map(\.element)
    }

    // MARK: Editor text

    /// "Linalool 30 %, Limonene 0,5 %, Geraniol" → the allergens; an entry
    /// is a name with an optional share in percent, entries parted by
    /// commas, semicolons or line breaks. A decimal comma inside a number
    /// is told from a parting comma by what follows it.
    public static func parse(_ text: String) -> [CosmeticAllergen] {
        var tokens: [String] = []
        for raw in text.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: ",").split(separator: ",") {
            let token = raw.trimmingCharacters(in: .whitespaces)
            guard !token.isEmpty else { continue }
            // "0" + "5 %" → "0.5 %": the piece after a decimal comma starts with a digit
            // and the piece before ends with one.
            if let last = tokens.last, let first = token.first, first.isNumber, let end = last.last, end.isNumber {
                tokens[tokens.count - 1] = last + "." + token
            } else {
                tokens.append(token)
            }
        }
        return tokens.compactMap { token in
            var words = token.split(separator: " ").map(String.init)
            var share: Double? = nil
            if let last = words.last {
                var number = last.replacingOccurrences(of: "%", with: "").replacingOccurrences(of: ",", with: ".")
                var percentOnly = last == "%"
                if percentOnly, words.count > 1 {
                    // "30 %" with a space before the sign.
                    number = words[words.count - 2].replacingOccurrences(of: ",", with: ".")
                    words.removeLast()
                    percentOnly = false
                }
                if let value = Double(number), !percentOnly {
                    // "nan" or "inf" parse as numbers, but are no share.
                    share = value.isFinite ? max(0, min(1, value / 100)) : nil
                    words.removeLast()
                }
            }
            let name = words.joined(separator: " ").trimmingCharacters(in: .whitespaces)
            return name.isEmpty ? nil : CosmeticAllergen(name, share: share)
        }
    }

    /// The allergens as the editor shows them: "Linalool 30 %, Limonene 0,5 %".
    public static func text(_ allergens: [CosmeticAllergen], decimalSeparator: String = ".") -> String {
        allergens.map { allergen in
            guard let share = allergen.share else { return allergen.name }
            return "\(allergen.name) \(percent(share, decimalSeparator: decimalSeparator)) %"
        }.joined(separator: ", ")
    }

    /// A share (0…1) in percent with up to three decimals, no trailing zeros.
    public static func percent(_ share: Double, decimalSeparator: String = ".") -> String {
        let value = (share * 100_000).rounded() / 1000
        var text = String(format: "%.3f", value)
        while text.hasSuffix("0") { text.removeLast() }
        if text.hasSuffix(".") { text.removeLast() }
        return text.replacingOccurrences(of: ".", with: decimalSeparator)
    }
}
