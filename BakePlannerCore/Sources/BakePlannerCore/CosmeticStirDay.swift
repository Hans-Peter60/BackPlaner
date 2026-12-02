//
//  CosmeticStirDay.swift
//  BakePlannerCore
//
//  A stirring day: several recipes made together, usually to refill what
//  is used up. The plan fills in the intermediates the products need and
//  the stock does not hold (a fat phase for three creams), adds up all raw
//  materials against the shelf, and lays the work out as Hans-Peter
//  stirs: everything that is heated, heated together (all fat phases and
//  the water in one water bath), then recipe by recipe – intermediates
//  first, because the products take from them. At the end every batch is
//  made at once, each one drawing from what the earlier ones made.
//

import Foundation

public struct CosmeticStirDay: Identifiable, Equatable, Sendable, Codable {

    public struct Entry: Identifiable, Equatable, Sendable, Codable {
        public let id: String
        public var recipeID: String
        public var factor: Double
        public var selection: CosmeticSelection
        /// Added by the plan for an intermediate the products need; it goes
        /// again when they no longer need it. Optional in the stored form.
        public var storedAutomatic: Bool?

        public var isAutomatic: Bool {
            get { storedAutomatic ?? false }
            set { storedAutomatic = newValue ? true : nil }
        }

        public init(id: String = UUID().uuidString, recipeID: String, factor: Double = 1,
                    selection: CosmeticSelection = CosmeticSelection(), isAutomatic: Bool = false) {
            self.id = id
            self.recipeID = recipeID
            self.factor = factor.isFinite && factor > 0 ? factor : 1
            self.selection = selection
            self.storedAutomatic = isAutomatic ? true : nil
        }
    }

    public let id: String
    public var createdAt: Date
    public var entries: [Entry]

    public init(id: String = UUID().uuidString, createdAt: Date, entries: [Entry] = []) {
        self.id = id
        self.createdAt = createdAt
        self.entries = entries
    }

    public var isComplete: Bool { !id.isEmpty }
}

public enum CosmeticStirDayPlanning {

    // MARK: Suggestions

    /// Recipes to refill: products whose batches are all used up, and
    /// intermediates made before whose stock is empty. Most recently made
    /// first.
    public static func suggestions(recipes: [CosmeticRecipe], batches: [CosmeticBatch], now: Date = Date(),
                                   calendar: Calendar = .current) -> [CosmeticRecipe] {
        var lastMade: [String: Date] = [:]
        for batch in batches { lastMade[batch.recipeID] = max(lastMade[batch.recipeID] ?? .distantPast, batch.madeAt) }
        return recipes.filter { recipe in
            let own = batches.filter { $0.recipeID == recipe.id }
            guard !own.isEmpty else { return false }
            if recipe.isIntermediate {
                return CosmeticBatchMaking.stockGrams(of: recipe.id, in: batches, now: now, calendar: calendar) <= 0.0001
            }
            return own.allSatisfy(\.isUsedUp)
        }
        .sorted { (lastMade[$0.id] ?? .distantPast) > (lastMade[$1.id] ?? .distantPast) }
    }

    /// A new entry for `recipe` the way it was last made: its factor and
    /// choices, fitted to the recipe as it is now.
    public static func entry(for recipe: CosmeticRecipe, batches: [CosmeticBatch]) -> CosmeticStirDay.Entry {
        guard let last = batches.filter({ $0.recipeID == recipe.id }).max(by: { $0.madeAt < $1.madeAt }) else {
            return CosmeticStirDay.Entry(recipeID: recipe.id)
        }
        return CosmeticStirDay.Entry(recipeID: recipe.id, factor: last.factor, selection: last.selection.fitted(to: recipe))
    }

    // MARK: Completing the plan

    /// The day with the intermediates filled in that its products need and
    /// neither the stock nor the day's own entries give: added as automatic
    /// entries, sized up to whole quarters of the recipe. Automatic entries
    /// no longer needed go. Entries of recipes that are gone are dropped.
    public static func completed(_ day: CosmeticStirDay, recipes: [String: CosmeticRecipe], materials: [String: CosmeticMaterial],
                                 batches: [CosmeticBatch], now: Date = Date(), calendar: Calendar = .current) -> CosmeticStirDay {
        var result = day
        result.entries = day.entries.filter { !$0.isAutomatic && recipes[$0.recipeID] != nil }
        // Nested intermediates (a fat phase from a base) settle in a few rounds.
        for _ in 0..<4 {
            let short = shortfalls(result.entries, recipes: recipes, materials: materials, batches: batches, now: now, calendar: calendar)
            guard !short.isEmpty else { break }
            for (recipeID, grams) in short.sorted(by: { $0.key < $1.key }) {
                guard let recipe = recipes[recipeID] else { continue }
                let base = CosmeticComposer.compose(recipe, materials: materials, recipes: recipes).totalGrams
                guard base > 0 else { continue }
                let factor = max(0.25, ((grams / base) * 4).rounded(.up) / 4)
                // Keep the id of an automatic entry the day had, so a synced plan stays steady.
                let kept = day.entries.first { $0.isAutomatic && $0.recipeID == recipeID }
                if let index = result.entries.firstIndex(where: { $0.isAutomatic && $0.recipeID == recipeID }) {
                    result.entries[index].factor += factor
                } else {
                    result.entries.append(.init(id: kept?.id ?? UUID().uuidString, recipeID: recipeID, factor: factor,
                                                selection: kept?.selection ?? CosmeticSelection(), isAutomatic: true))
                }
            }
        }
        result.entries = ordered(result.entries, recipes: recipes)
        return result
    }

    /// Grams of each intermediate the day's entries take beyond what the
    /// stock and the day's own batches of it give.
    static func shortfalls(_ entries: [CosmeticStirDay.Entry], recipes: [String: CosmeticRecipe], materials: [String: CosmeticMaterial],
                           batches: [CosmeticBatch], now: Date, calendar: Calendar) -> [String: Double] {
        var needed: [String: Double] = [:]
        var made: [String: Double] = [:]
        for entry in entries {
            guard let recipe = recipes[entry.recipeID] else { continue }
            let composition = CosmeticComposer.compose(recipe, entry.selection, factor: entry.factor, materials: materials, recipes: recipes)
            if recipe.isIntermediate { made[recipe.id, default: 0] += composition.totalGrams }
            for part in composition.parts {
                guard case .intermediate(let id) = part.position.content, let grams = part.grams?.grams, grams > 0 else { continue }
                needed[id, default: 0] += grams
            }
        }
        var short: [String: Double] = [:]
        for (id, grams) in needed {
            let have = CosmeticBatchMaking.stockGrams(of: id, in: batches, now: now, calendar: calendar) + (made[id] ?? 0)
            if grams - have > 0.0001 { short[id] = grams - have }
        }
        return short
    }

    /// Intermediates first, each before the intermediates that use it; then
    /// the products in the order chosen.
    public static func ordered(_ entries: [CosmeticStirDay.Entry], recipes: [String: CosmeticRecipe]) -> [CosmeticStirDay.Entry] {
        var depth: [String: Int] = [:]
        func level(_ recipeID: String, _ visiting: Set<String>) -> Int {
            if let known = depth[recipeID] { return known }
            guard let recipe = recipes[recipeID], !visiting.contains(recipeID) else { return 0 }
            var deepest = 0
            for position in recipe.allPositions {
                if case .intermediate(let inner) = position.content { deepest = max(deepest, level(inner, visiting.union([recipeID])) + 1) }
            }
            depth[recipeID] = deepest
            return deepest
        }
        let intermediates = entries.enumerated().filter { recipes[$0.element.recipeID]?.isIntermediate == true }
            .sorted { lhs, rhs in
                let (a, b) = (level(lhs.element.recipeID, []), level(rhs.element.recipeID, []))
                return a == b ? lhs.offset < rhs.offset : a < b
            }
            .map(\.element)
        return intermediates + entries.filter { recipes[$0.recipeID]?.isIntermediate != true }
    }

    // MARK: Raw materials

    /// The raw materials the day takes directly, added up over its entries
    /// (what an intermediate made today contains is counted with it).
    public static func needs(_ day: CosmeticStirDay, recipes: [String: CosmeticRecipe],
                             materials: [String: CosmeticMaterial]) -> [String: Double] {
        var total: [String: Double] = [:]
        for entry in day.entries {
            guard let recipe = recipes[entry.recipeID] else { continue }
            let composition = CosmeticComposer.compose(recipe, entry.selection, factor: entry.factor, materials: materials, recipes: recipes)
            for (id, grams) in CosmeticStockKeeping.needs(composition) { total[id, default: 0] += grams }
        }
        return total
    }

    /// What the shelf lacks for the whole day, of the materials that are tracked.
    public static func missing(_ day: CosmeticStirDay, recipes: [String: CosmeticRecipe], materials: [String: CosmeticMaterial],
                               items: [CosmeticStockItem], now: Date = Date(), calendar: Calendar = .current) -> [String: Double] {
        let tracked = Set(items.map(\.materialID))
        let onShelf = CosmeticStockKeeping.grams(in: items, now: now, calendar: calendar)
        var result: [String: Double] = [:]
        for (id, need) in needs(day, recipes: recipes, materials: materials) where tracked.contains(id) {
            let lack = need - (onShelf[id] ?? 0)
            if lack > 0.0001 { result[id] = lack }
        }
        return result
    }

    // MARK: The work

    /// One page of the day's stirring.
    public struct Page: Equatable, Sendable {
        public enum Kind: Equatable, Sendable {
            /// Everything heated at once, from several recipes.
            case warmUp
            /// The further steps of one entry.
            case entry(String)
        }
        public struct Step: Equatable, Sendable {
            public var entryID: String
            public var step: CosmeticStep

            public init(entryID: String, step: CosmeticStep) {
                self.entryID = entryID
                self.step = step
            }
        }
        public var kind: Kind
        public var steps: [Step]

        public init(kind: Kind, steps: [Step]) {
            self.kind = kind
            self.steps = steps
        }
    }

    /// The day laid out in two rounds. First the intermediates and the
    /// products that need nothing made today: all their hot work on one
    /// page, then each to the end. Then the products that take from an
    /// intermediate made today, the same way. A recipe's leading stages in
    /// which every step is hot (50 °C or more – heating, or boiled water let
    /// down to 70 °C) count as hot work; the rest keeps the recipe's order.
    public static func pages(_ day: CosmeticStirDay, recipes: [String: CosmeticRecipe]) -> [Page] {
        let entries = ordered(day.entries, recipes: recipes)
        let madeToday = Set(entries.compactMap { recipes[$0.recipeID]?.isIntermediate == true ? $0.recipeID : nil })
        func waits(_ entry: CosmeticStirDay.Entry) -> Bool {
            guard let recipe = recipes[entry.recipeID], !recipe.isIntermediate else { return false }
            return recipe.allPositions.contains { position in
                if case .intermediate(let id) = position.content { return madeToday.contains(id) }
                return false
            }
        }
        return group(entries.filter { !waits($0) }, recipes: recipes) + group(entries.filter(waits), recipes: recipes)
    }

    /// Heat a step works at: heating, or water boiled and let down to 70 °C.
    static func isHot(_ step: CosmeticStep) -> Bool {
        (step.temperature?.celsius ?? 0) >= 50
    }

    private static func group(_ entries: [CosmeticStirDay.Entry], recipes: [String: CosmeticRecipe]) -> [Page] {
        var warm: [Page.Step] = []
        var rest: [Page] = []
        for entry in entries {
            guard let recipe = recipes[entry.recipeID] else { continue }
            var stages = CosmeticStirPlan.stages(of: recipe.steps)
            while let first = stages.first, first.allSatisfy(isHot) {
                warm += first.map { Page.Step(entryID: entry.id, step: $0) }
                stages.removeFirst()
            }
            for stage in stages {
                rest.append(Page(kind: .entry(entry.id), steps: stage.map { Page.Step(entryID: entry.id, step: $0) }))
            }
        }
        return (warm.isEmpty ? [] : [Page(kind: .warmUp, steps: warm)]) + rest
    }

    // MARK: Making it

    public struct Made: Equatable, Sendable {
        /// The new batches, in the day's order.
        public var batches: [CosmeticBatch]
        /// Batches of earlier days drawn from, with their grams afterwards.
        public var drawnBatches: [CosmeticBatch]
        /// Stock items booked from, with their grams afterwards.
        public var updatedItems: [CosmeticStockItem]
        /// Grams of intermediates and raw materials nothing could give.
        public var missingIntermediates: [String: Double]
        public var missingMaterials: [String: Double]
    }

    /// Every batch of the day, made in order: a product draws from the
    /// intermediate made just before it as from any stock.
    public static func make(_ day: CosmeticStirDay, madeAt: Date, recipes: [String: CosmeticRecipe],
                            materials: [String: CosmeticMaterial], batches: [CosmeticBatch], items: [CosmeticStockItem],
                            calendar: Calendar = .current) -> Made {
        var stock = batches
        var shelf = items
        var made: [CosmeticBatch] = []
        var drawnIDs: [String] = []
        var bookedIDs: [String] = []
        var missingIntermediates: [String: Double] = [:]
        var missingMaterials: [String: Double] = [:]
        for entry in ordered(day.entries, recipes: recipes) {
            guard let recipe = recipes[entry.recipeID] else { continue }
            var draft = CosmeticBatchMaking.make(recipe, entry.selection, factor: entry.factor, madeAt: madeAt, materials: materials,
                                                 recipes: recipes, stock: stock, calendar: calendar)
            let composition = CosmeticComposer.compose(recipe, entry.selection, factor: entry.factor, materials: materials, recipes: recipes)
            let booking = CosmeticStockKeeping.book(composition, items: shelf, now: madeAt, calendar: calendar)
            draft.batch.stockBookings = booking.bookings
            for source in draft.drawnBatches {
                if let index = stock.firstIndex(where: { $0.id == source.id }) { stock[index] = source }
                if !drawnIDs.contains(source.id) { drawnIDs.append(source.id) }
            }
            for item in booking.updatedItems {
                if let index = shelf.firstIndex(where: { $0.id == item.id }) { shelf[index] = item }
                if !bookedIDs.contains(item.id) { bookedIDs.append(item.id) }
            }
            for (id, grams) in draft.shortfall { missingIntermediates[id, default: 0] += grams }
            for (id, grams) in booking.shortfall { missingMaterials[id, default: 0] += grams }
            stock.append(draft.batch)
            made.append(draft.batch)
        }
        let madeIDs = Set(made.map(\.id))
        // Batches made today and then drawn from are kept with what is left.
        let finalMade = made.map { batch in stock.first { $0.id == batch.id } ?? batch }
        return Made(batches: finalMade,
                    drawnBatches: drawnIDs.filter { !madeIDs.contains($0) }.compactMap { id in stock.first { $0.id == id } },
                    updatedItems: bookedIDs.compactMap { id in shelf.first { $0.id == id } },
                    missingIntermediates: missingIntermediates, missingMaterials: missingMaterials)
    }
}
