//
//  CosmeticObservation.swift
//  BakePlannerCore
//
//  Looking at a batch again after one, four and twelve weeks – smell,
//  colour, does it separate – turns "keeps three months" into a shelf life
//  one has seen for oneself. A batch keeps what was seen; the plan says
//  which look is due next, for the reminder and the batch page.
//

import Foundation

/// One look at a batch: unchanged, or what changed.
public struct CosmeticBatchObservation: Identifiable, Equatable, Hashable, Sendable, Codable {
    public let id: String
    public var observedAt: Date
    /// Smell, colour and texture as on the first day.
    public var unchanged: Bool
    public var note: String

    public init(id: String = UUID().uuidString, observedAt: Date, unchanged: Bool, note: String = "") {
        self.id = id
        self.observedAt = observedAt
        self.unchanged = unchanged
        self.note = note
    }
}

public enum CosmeticObservationPlan {

    /// The weeks after making when a batch is looked at again.
    public static let weeks = [1, 4, 12]

    /// One planned look: after how many weeks, on which day at 9, and
    /// whether an observation covers it.
    public struct Check: Equatable, Sendable {
        public var week: Int
        public var date: Date
        public var done: Bool
    }

    /// The looks a batch gets, up to its best-before date. A look counts
    /// as done when an observation was made from a day before its date on
    /// (a day early is fine): a look made late also stands for the ones
    /// missed before it.
    public static func checks(for batch: CosmeticBatch, calendar: Calendar = .current) -> [Check] {
        let start = calendar.startOfDay(for: batch.madeAt)
        let dates: [(Int, Date)] = weeks.compactMap { week in
            guard let day = calendar.date(byAdding: .day, value: week * 7, to: start),
                  let moment = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day),
                  moment <= batch.bestBefore else { return nil }
            return (week, moment)
        }
        let seen = batch.observations.map(\.observedAt)
        return dates.map { week, date in
            let from = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: date)) ?? date
            return Check(week: week, date: date, done: seen.contains { $0 >= from })
        }
    }

    /// The first look not done yet, nil when all are, or the batch is used
    /// up. It may lie in the past: then it is due.
    public static func next(for batch: CosmeticBatch, calendar: Calendar = .current) -> Check? {
        guard !batch.isUsedUp else { return nil }
        return checks(for: batch, calendar: calendar).first { !$0.done }
    }

    /// When to remind of the next look: the first one not done that still
    /// lies ahead – a missed look one week in must not silence the ones
    /// after four and twelve weeks. Nil when there is none.
    public static func reminderDate(for batch: CosmeticBatch, now: Date = Date(), calendar: Calendar = .current) -> Date? {
        reminder(for: batch, now: now, calendar: calendar)?.date
    }

    /// The look the next reminder is for (its week names it), see `reminderDate`.
    public static func reminder(for batch: CosmeticBatch, now: Date = Date(), calendar: Calendar = .current) -> Check? {
        guard !batch.isUsedUp else { return nil }
        return checks(for: batch, calendar: calendar).first { !$0.done && $0.date > now }
    }
}

/// Batches of one recipe side by side: what differed between them – the
/// size, the choices, the amounts that went in otherwise – and how they
/// turned out. The values are kept raw; the apps write them out.
public struct CosmeticBatchComparison: Equatable, Sendable {

    /// The batches, oldest first.
    public var batches: [CosmeticBatch]
    /// The batch sizes differ.
    public var factorsDiffer: Bool
    /// The choices (scent, alternatives, preservation) differ.
    public var selectionsDiffer: Bool
    /// Position ids whose amount went in otherwise in at least one batch,
    /// in recipe order.
    public var changedPositionIDs: [String]

    public init(batches: [CosmeticBatch], recipe: CosmeticRecipe?) {
        let sorted = batches.sorted { $0.madeAt == $1.madeAt ? $0.id < $1.id : $0.madeAt < $1.madeAt }
        self.batches = sorted
        factorsDiffer = Set(sorted.map { ($0.factor * 1000).rounded() }).count > 1
        let selections = sorted.map { recipe.map($0.selection.fitted(to:)) ?? $0.selection }
        selectionsDiffer = Set(selections).count > 1
        let order = recipe?.allPositions.map(\.id) ?? []
        let changed = Set(sorted.flatMap(\.actuals.keys))
        changedPositionIDs = order.filter(changed.contains) + changed.subtracting(order).sorted()
    }

    /// The batches of a recipe worth comparing: two or more, the newest
    /// `limit` of them.
    public static func of(recipeID: String, batches: [CosmeticBatch], recipe: CosmeticRecipe?, limit: Int = 6) -> CosmeticBatchComparison? {
        let own = batches.filter { $0.recipeID == recipeID }.sorted { $0.madeAt > $1.madeAt }.prefix(limit)
        guard own.count >= 2 else { return nil }
        return CosmeticBatchComparison(batches: Array(own), recipe: recipe)
    }

    /// The last observation of a batch, nil without one.
    public static func lastObservation(of batch: CosmeticBatch) -> CosmeticBatchObservation? {
        batch.observations.last
    }
}

extension CosmeticSelection {

    /// What was chosen, in words of the recipe: the block of each choice
    /// group (the first when none was chosen), optional blocks and
    /// ingredients that were in, alternatives by their ingredients, the
    /// way to preserve. Empty when the recipe offers no choice.
    public func chosenNames(in recipe: CosmeticRecipe, materials: [String: CosmeticMaterial],
                            recipes: [String: CosmeticRecipe] = [:]) -> [String] {
        let selection = fitted(to: recipe)
        func name(_ position: CosmeticPosition) -> String {
            switch position.content {
            case .material(let id): return materials[id]?.name ?? id
            case .intermediate(let id): return recipes[id]?.name ?? id
            }
        }
        var names: [String] = []
        var groups = Set<String>()
        for block in recipe.blocks {
            switch block.kind {
            case .fixed: break
            case .choice(let group):
                guard groups.insert(group).inserted else { continue }
                let chosen = selection.choices[group] ?? recipe.blocks.first { $0.kind == .choice(group: group) }?.id
                if let chosen, let picked = recipe.block(id: chosen) { names.append(picked.name) }
            case .optional:
                if selection.included.contains(block.id) { names.append(block.name) }
            }
            for position in block.positions {
                if position.optional, selection.included.contains(position.id) { names.append(name(position)) }
                if let choice = selection.alternatives[position.id], choice > 0, choice <= position.alternatives.count {
                    names.append(position.alternatives[choice - 1].map(name).joined(separator: " + "))
                }
            }
        }
        if let id = selection.preservationID, let preservation = recipe.preservation(id: id) { names.append(preservation.name) }
        return names
    }
}
