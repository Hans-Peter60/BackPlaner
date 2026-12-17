//
//  CosmeticHLB.swift
//  BakePlannerCore
//
//  Whether the emulsifiers of a cream fit its oils, by the HLB system: each
//  oil, butter and wax needs an HLB for an oil-in-water emulsion, the oil
//  phase needs their average by weight, and the emulsifiers bring theirs,
//  again averaged by weight. With two emulsifiers of different HLB the
//  check says how to split their amount so the blend meets the oils. It
//  is a guide for one's own formulas, not a guarantee that an emulsion holds.
//

import Foundation

public struct CosmeticHLBCheck: Equatable, Sendable {

    /// One emulsifier of a suggested blend and its grams in this batch.
    public struct Share: Equatable, Sendable {
        public var materialID: String
        public var grams: Double
    }

    /// The HLB the oil phase needs; nil when no oil in it has a value.
    public var requiredHLB: Double?
    /// Grams of oils, butters and waxes in the batch.
    public var oilGrams: Double
    /// Oils, butters and waxes without an HLB value, in recipe order;
    /// `requiredHLB` leaves them out.
    public var oilsWithoutValue: [String]
    /// The HLB the emulsifiers bring together; nil when none has a value.
    public var emulsifierHLB: Double?
    public var emulsifierGrams: Double
    public var emulsifiersWithoutValue: [String]
    /// The emulsifiers' weight against the oil phase's (0.2 = 20 %).
    public var emulsifierShareOfOils: Double? {
        oilGrams > 0 && emulsifierGrams > 0 ? emulsifierGrams / oilGrams : nil
    }
    /// Two emulsifiers split so their HLB meets the oil phase's, at the
    /// same total amount; nil with fewer than two emulsifiers of different
    /// HLB or when the oils need more or less than either can give.
    public var blend: [Share]?

    /// The emulsifiers' HLB is within one of what the oils need.
    public var fits: Bool? {
        guard let required = requiredHLB, let brought = emulsifierHLB else { return nil }
        return abs(required - brought) <= Self.tolerance
    }

    /// How far the HLB may be off and still count as fitting.
    public static let tolerance = 1.0
    /// The usual amount of emulsifier for an oil phase: a fifth to a quarter of it.
    public static let usualEmulsifierShare: ClosedRange<Double> = 0.2...0.25

    /// The check for a batch; nil when it has no oil phase or no emulsifier,
    /// so nothing is shown for a shower gel or a balm.
    public static func of(_ composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> CosmeticHLBCheck? {
        var oilGrams = 0.0, oilWeighted = 0.0, oilValued = 0.0
        var emulsifierGrams = 0.0, emulsifierWeighted = 0.0, emulsifierValued = 0.0
        var oilsWithoutValue: [String] = [], emulsifiersWithoutValue: [String] = []
        var valuedEmulsifiers: [(id: String, hlb: Double, grams: Double)] = []
        for id in composition.materialIDs {
            guard let material = materials[id] else { continue }
            let grams = composition.grams(of: id)
            guard grams > 0 else { continue }
            let hlb = material.hlb.flatMap { $0.isFinite && (0...20).contains($0) ? $0 : nil }
            if material.isOilPhase {
                oilGrams += grams
                if let hlb { oilWeighted += hlb * grams; oilValued += grams } else { oilsWithoutValue.append(id) }
            } else if material.category == .emulsifier {
                emulsifierGrams += grams
                if let hlb {
                    emulsifierWeighted += hlb * grams
                    emulsifierValued += grams
                    valuedEmulsifiers.append((id, hlb, grams))
                } else {
                    emulsifiersWithoutValue.append(id)
                }
            }
        }
        guard oilGrams > 0, emulsifierGrams > 0 else { return nil }
        let required = oilValued > 0 ? oilWeighted / oilValued : nil
        var check = CosmeticHLBCheck(requiredHLB: required, oilGrams: oilGrams, oilsWithoutValue: oilsWithoutValue,
                                     emulsifierHLB: emulsifierValued > 0 ? emulsifierWeighted / emulsifierValued : nil,
                                     emulsifierGrams: emulsifierGrams, emulsifiersWithoutValue: emulsifiersWithoutValue, blend: nil)
        // Two emulsifiers make the blend; the amount they have together
        // stays. With a third, or one without a value, the split of two
        // would leave the others out of the sum, so none is offered.
        if let required, valuedEmulsifiers.count == 2, emulsifiersWithoutValue.isEmpty, let low = valuedEmulsifiers.min(by: { $0.hlb < $1.hlb }),
           let high = valuedEmulsifiers.max(by: { $0.hlb < $1.hlb }), high.hlb > low.hlb,
           (low.hlb...high.hlb).contains(required) {
            let total = low.grams + high.grams
            let highShare = (required - low.hlb) / (high.hlb - low.hlb)
            check.blend = [Share(materialID: low.id, grams: total * (1 - highShare)),
                           Share(materialID: high.id, grams: total * highShare)]
        }
        return check
    }
}
