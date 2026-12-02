//
//  CosmeticBatchMaking.swift
//  BakePlannerCore
//
//  Making a CarePlanner batch: the batch with its weight and best-before
//  date, and the intermediates it draws on. A cream that takes 10 g of fat
//  phase takes them from the batches of that fat phase in stock, the one
//  that runs out first first; the batch keeps which ones, and never keeps
//  longer than they do. A batch of an intermediate goes into stock with
//  all its grams.
//

import Foundation

public struct CosmeticBatchDraft: Equatable, Sendable {
    /// The new batch, ready to keep.
    public var batch: CosmeticBatch
    /// The stock batches drawn on, with their grams left after the draw.
    public var drawnBatches: [CosmeticBatch]
    /// Grams of an intermediate the stock could not give, by recipe id:
    /// the batch is made anyway (a fresh fat phase may be stirred on the
    /// spot), but the app says so.
    public var shortfall: [String: Double]
}

public enum CosmeticBatchMaking {

    /// Days before the best-before date a batch counts as running out.
    public static let warningDays = 7

    /// The batch `recipe` makes with `selection` at `factor`, drawn from
    /// `stock` (batches of any recipe; only intermediates with grams left
    /// and not yet over are used).
    public static func make(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection = CosmeticSelection(), factor: Double = 1,
                            madeAt: Date, materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe],
                            stock: [CosmeticBatch], id: String = UUID().uuidString,
                            calendar: Calendar = .current) -> CosmeticBatchDraft {
        let composition = CosmeticComposer.compose(recipe, selection, factor: factor, materials: materials, recipes: recipes)

        // Grams of each intermediate the batch takes.
        var needed: [String: Double] = [:]
        var order: [String] = []
        for part in composition.parts {
            guard case .intermediate(let recipeID) = part.position.content, let grams = part.grams?.grams, grams > 0 else { continue }
            if needed[recipeID] == nil { order.append(recipeID) }
            needed[recipeID, default: 0] += grams
        }

        var used: [CosmeticBatch.UsedBatch] = []
        var drawn: [CosmeticBatch] = []
        var shortfall: [String: Double] = [:]
        let today = calendar.startOfDay(for: madeAt)
        for recipeID in order {
            var want = needed[recipeID] ?? 0
            let candidates = stock
                .filter { $0.recipeID == recipeID && ($0.remainingGrams ?? 0) > 0 && calendar.startOfDay(for: $0.bestBefore) >= today }
                .sorted { $0.bestBefore == $1.bestBefore ? $0.madeAt < $1.madeAt : $0.bestBefore < $1.bestBefore }
            for var source in candidates where want > 0.0001 {
                let take = min(want, source.remainingGrams ?? 0)
                source.remainingGrams = max(0, (source.remainingGrams ?? 0) - take)
                want -= take
                used.append(.init(batchID: source.id, grams: take))
                drawn.append(source)
            }
            if want > 0.0001 { shortfall[recipeID] = want }
        }

        let bestBefore = CosmeticShelfLife.bestBefore(madeAt: madeAt, recipe, selection,
                                                      usedBatchesBestBefore: drawn.map(\.bestBefore), calendar: calendar)
        let batch = CosmeticBatch(id: id, recipeID: recipe.id, recipeName: recipe.name, madeAt: madeAt, factor: factor,
                                  selection: selection, usedBatches: used, bestBefore: bestBefore,
                                  remainingGrams: recipe.isIntermediate ? composition.totalGrams : nil)
        return CosmeticBatchDraft(batch: batch, drawnBatches: drawn, shortfall: shortfall)
    }

    /// Grams of an intermediate in stock, over all its batches that are not over yet.
    public static func stockGrams(of recipeID: String, in batches: [CosmeticBatch], now: Date = Date(),
                                  calendar: Calendar = .current) -> Double {
        let today = calendar.startOfDay(for: now)
        return batches.filter { $0.recipeID == recipeID && calendar.startOfDay(for: $0.bestBefore) >= today }
            .reduce(0) { $0 + ($1.remainingGrams ?? 0) }
    }

    /// How many batches of `recipe` the stock still covers ("reicht für 7
    /// Cremes"), by the grams of each intermediate one batch at factor 1
    /// takes; nil when the recipe uses no intermediate.
    public static func uses(of recipe: CosmeticRecipe, stock: [CosmeticBatch], materials: [String: CosmeticMaterial],
                            recipes: [String: CosmeticRecipe], now: Date = Date(), calendar: Calendar = .current) -> Int? {
        let composition = CosmeticComposer.compose(recipe, materials: materials, recipes: recipes)
        var perUse: [String: Double] = [:]
        for part in composition.parts {
            guard case .intermediate(let recipeID) = part.position.content, let grams = part.grams?.grams, grams > 0 else { continue }
            perUse[recipeID, default: 0] += grams
        }
        guard !perUse.isEmpty else { return nil }
        return perUse.map { recipeID, grams in
            let uses = (stockGrams(of: recipeID, in: stock, now: now, calendar: calendar) / grams + 0.0001).rounded(.down)
            return uses.isFinite ? Int(max(0, min(uses, 1_000_000))) : 0
        }.min()
    }

    /// The batch's best-before date against today, warning a week ahead.
    public static func shelfLife(of batch: CosmeticBatch, now: Date = Date(), calendar: Calendar = .current) -> PantryShelfLife {
        PantryShelfLife.of(batch.bestBefore, now: now, warningDays: warningDays, calendar: calendar)
    }

    /// When to remind of a batch running out: at 9:00, `warningDays` before
    /// its best-before date; nil when that moment has passed or the batch
    /// is used up.
    public static func reminderDate(for batch: CosmeticBatch, now: Date = Date(), calendar: Calendar = .current) -> Date? {
        if let remaining = batch.remainingGrams, remaining <= 0 { return nil }
        guard let day = calendar.date(byAdding: .day, value: -warningDays, to: calendar.startOfDay(for: batch.bestBefore)),
              let moment = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day), moment > now else { return nil }
        return moment
    }
}
