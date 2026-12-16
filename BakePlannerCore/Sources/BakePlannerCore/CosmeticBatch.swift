//
//  CosmeticBatch.swift
//  BakePlannerCore
//
//  One time a CarePlanner recipe was stirred: what was chosen, what really
//  went in, what was measured, and until when it keeps. A batch of an
//  intermediate (the fat phase) also knows how much of it is left.
//

import Foundation

public struct CosmeticBatch: Identifiable, Equatable, Hashable, Sendable, Codable {

    /// Grams of an earlier batch (the fat phase) that went into this one.
    public struct UsedBatch: Equatable, Hashable, Sendable, Codable {
        public var batchID: String
        public var grams: Double

        public init(batchID: String, grams: Double) {
            self.batchID = batchID
            self.grams = grams
        }
    }

    public let id: String
    public var recipeID: String
    /// The recipe's name when the batch was made, so the batch still reads
    /// well after the recipe is renamed or removed.
    public var recipeName: String
    public var madeAt: Date
    /// How many times the recipe; 1 for the recipe as written.
    public var factor: Double
    public var selection: CosmeticSelection
    /// What went in where it differed from the plan ("1.5 ML Tensoderm").
    public var actuals: [String: CosmeticQuantity]
    public var usedBatches: [UsedBatch]
    /// What the batch took off the raw-material shelf, to give back when
    /// it is deleted; nil for batches made before the shelf was kept.
    public var stockBookings: [StockBooking]?
    public var measuredPH: Double?
    public var bestBefore: Date
    /// Grams left of an intermediate; nil for a product that is used, not drawn from.
    public var remainingGrams: Double?
    /// 1…5, nil when not rated.
    public var rating: Int?
    public var notes: String
    /// The photo's file name in the app's photo folder; nil without one,
    /// and for batches kept before photos existed.
    public var photoID: String?
    /// When a product was used up (the jar empty); nil while it is in use,
    /// and for intermediates, which count their grams instead.
    public var usedUpAt: Date?
    /// What was seen when looking at the batch again weeks later;
    /// optional, so batches kept before read.
    public var storedObservations: [CosmeticBatchObservation]?

    /// The observations, oldest first.
    public var observations: [CosmeticBatchObservation] {
        get { (storedObservations ?? []).sorted { $0.observedAt == $1.observedAt ? $0.id < $1.id : $0.observedAt < $1.observedAt } }
        set { storedObservations = newValue.isEmpty ? nil : newValue }
    }

    /// Used up: an intermediate with no grams left, or a product marked so.
    /// It no longer runs out – no reminder, no widget, no Siri.
    public var isUsedUp: Bool {
        if let remaining = remainingGrams { return remaining <= 0 }
        return usedUpAt != nil
    }

    public init(id: String = UUID().uuidString, recipeID: String, recipeName: String, madeAt: Date, factor: Double = 1,
                selection: CosmeticSelection = CosmeticSelection(), actuals: [String: CosmeticQuantity] = [:],
                usedBatches: [UsedBatch] = [], stockBookings: [StockBooking]? = nil, measuredPH: Double? = nil, bestBefore: Date, remainingGrams: Double? = nil,
                rating: Int? = nil, notes: String = "") {
        self.id = id
        self.recipeID = recipeID
        self.recipeName = recipeName
        self.madeAt = madeAt
        self.factor = factor.isFinite && factor > 0 ? factor : 1
        self.selection = selection
        self.actuals = actuals
        self.usedBatches = usedBatches
        self.stockBookings = stockBookings
        self.measuredPH = measuredPH.flatMap { (0...14).contains($0) ? $0 : nil }
        self.bestBefore = bestBefore
        self.remainingGrams = remainingGrams.map { max(0, $0) }
        self.rating = rating.flatMap { (1...5).contains($0) ? $0 : nil }
        self.notes = notes
    }
}
