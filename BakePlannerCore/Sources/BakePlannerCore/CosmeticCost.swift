//
//  CosmeticCost.swift
//  BakePlannerCore
//
//  What a batch costs and how a recipe's pH turns out over its batches.
//  The cost comes from the pack price and pack size of each raw material;
//  what has no price is named, so the sum is read as "at least". The pH
//  series is the measured values of the batches, oldest first, with the
//  axis the chart should span.
//

import Foundation

public struct CosmeticCost: Equatable, Sendable {
    /// The sum over the materials with a price, in the person's currency.
    public var amount: Double
    /// The materials without a price, in the order of the recipe.
    public var unpricedMaterialIDs: [String]
    /// Grams the sum covers, to give a price per 100 g.
    public var pricedGrams: Double

    public var isComplete: Bool { unpricedMaterialIDs.isEmpty }
    /// Nil when nothing has a price.
    public var isEmpty: Bool { pricedGrams <= 0 }

    /// The cost of a composition (a batch or the recipe at its factor).
    /// Materials coming in through an intermediate count like the others.
    public static func of(_ composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> CosmeticCost {
        var amount = 0.0, grams = 0.0
        var unpriced: [String] = []
        for id in composition.materialIDs {
            let lineGrams = composition.lines.filter { $0.materialID == id }.reduce(0) { $0 + $1.grams }
            guard lineGrams > 0 else { continue }
            if let perGram = materials[id]?.pricePerGram {
                amount += lineGrams * perGram
                grams += lineGrams
            } else {
                unpriced.append(id)
            }
        }
        return CosmeticCost(amount: amount, unpricedMaterialIDs: unpriced, pricedGrams: grams)
    }

    /// The price of 100 g at the rate of what is priced; nil when nothing is.
    public var per100Grams: Double? {
        pricedGrams > 0 ? amount / pricedGrams * 100 : nil
    }
}

public enum CosmeticPHSeries {

    public struct Point: Equatable, Sendable {
        public var batchID: String
        public var madeAt: Date
        public var ph: Double
    }

    public struct Series: Equatable, Sendable {
        public var points: [Point]
        /// What the chart spans: the target range and every point, with a
        /// little room, in whole or half pH units.
        public var axis: ClosedRange<Double>
        public var target: ClosedRange<Double>?
    }

    /// The measured pH of a recipe's batches, oldest first, at most the
    /// last `limit`; nil when no batch has one.
    public static func of(_ batches: [CosmeticBatch], target: ClosedRange<Double>?, limit: Int = 12) -> Series? {
        let points = batches.compactMap { batch -> Point? in
            guard let ph = batch.measuredPH else { return nil }
            return Point(batchID: batch.id, madeAt: batch.madeAt, ph: ph)
        }.sorted { $0.madeAt < $1.madeAt }.suffix(limit)
        guard !points.isEmpty else { return nil }
        var low = points.map(\.ph).min() ?? 0, high = points.map(\.ph).max() ?? 14
        if let target {
            low = min(low, target.lowerBound)
            high = max(high, target.upperBound)
        }
        low = max(0, (low * 2).rounded(.down) / 2 - 0.5)
        high = min(14, (high * 2).rounded(.up) / 2 + 0.5)
        return Series(points: Array(points), axis: low...high, target: target)
    }
}
