//
//  KitchenComponent.swift
//  BakePlannerCore
//
//  The components of CookPlanner's dishes as parts of their own — the
//  sauce of one dish, the dumplings of another — so the cook can put a menu
//  together from them. A component is not stored on its own: it is the
//  steps and ingredients of a dish that carry its name, read whenever it is
//  needed, so a corrected dish shows its corrected components at once.
//

import Foundation

/// Which component of which dish.
public struct KitchenComponentRef: Hashable, Codable, Sendable {
    public let dishID: String
    public let component: String

    public init(dishID: String, component: String) {
        self.dishID = dishID
        self.component = component
    }
}

/// One component taken out of its dish, with everything it needs from it.
public struct KitchenComponentPart: Identifiable, Equatable, Sendable {
    public let ref: KitchenComponentRef
    public let dishName: String
    /// The other components of the dish this one cannot do without — the
    /// pasta a sauce is tossed with — brought along in `tasks`.
    public let requires: [String]
    /// The steps of the component and of what it requires, waiting only for
    /// each other.
    public let tasks: [KitchenTask]
    public let ingredients: [KitchenIngredient]

    public var id: String { ref.dishID + "|" + ref.component }
    public var name: String { ref.component }
    public var handsMinutes: Int { tasks.map(\.handsMinutes).reduce(0, +) }

    /// Nil when the component lists no ingredients.
    public var diet: KitchenDiet? { KitchenDiet.diet(of: ingredients) }

    public func isSeasonal(month: Int) -> Bool {
        SeasonalProduce.isSeasonal(ingredients, month: month)
    }

    /// The part as a dish of its own, to be planned or combined.
    public func dish(source: KitchenDishSource = .manual) -> KitchenDish {
        KitchenDish(id: id, name: name, source: source, tasks: tasks, ingredients: ingredients).consistent()
    }
}

public enum KitchenComponents {

    /// Every component of `dishes` that can stand on its own, dish by dish in
    /// their order, each dish's in the order of its steps. Menus are left
    /// out — their components are other dishes' — as are plating steps.
    public static func parts(of dishes: [KitchenDish]) -> [KitchenComponentPart] {
        dishes.filter { $0.source != .menu }.flatMap { dish in
            dish.components.compactMap { part(KitchenComponentRef(dishID: dish.id, component: $0), in: dish) }
        }
    }

    /// The component `ref` of `dish`; nil when the dish has no such
    /// component or it is the plating at the end.
    public static func part(_ ref: KitchenComponentRef, in dish: KitchenDish) -> KitchenComponentPart? {
        guard ref.dishID == dish.id, let slice = slice([ref.component], of: dish) else { return nil }
        let requires = slice.components.filter { $0 != ref.component }
        return KitchenComponentPart(ref: ref, dishName: dish.name, requires: requires,
                                    tasks: slice.tasks, ingredients: slice.ingredients)
    }

    /// The components `names` of `dish` with everything they wait for, as one
    /// dish under the dish's id and name — several components of the same
    /// dish taken together, so what two of them need is cooked once. Nil
    /// when none of the names is a component that stands on its own.
    public static func slice(_ names: [String], of dish: KitchenDish) -> KitchenDish? {
        let plating = platingComponents(of: dish)
        let wanted = names.filter { !$0.isEmpty && dish.components.contains($0) && !plating.contains($0) }
        guard !wanted.isEmpty else { return nil }
        let included = wanted.reduce(into: Set<String>()) { $0.formUnion(requiredComponents(of: $1, in: dish)) }
        let taskIDs = Set(dish.tasks.filter { included.contains($0.component) }.map(\.id))
        let ingredients = dish.ingredients.filter { included.contains($0.component) }
        let ingredientIDs = Set(ingredients.map(\.id))
        let tasks = dish.tasks.filter { taskIDs.contains($0.id) }.map { task in
            task.withAfter(task.after.filter(taskIDs.contains))
                .withIngredientIDs(task.ingredientIDs.filter(ingredientIDs.contains))
        }
        return KitchenDish(id: dish.id, name: dish.name, source: dish.source, servings: dish.servings,
                           createdAt: dish.createdAt, tasks: tasks, ingredients: ingredients)
    }

    /// The components that only bring the others together: no ingredients
    /// of their own, nothing of another component waits for them, and they
    /// wait for other components — "Anrichten", or the unnamed last step of
    /// an imported dish.
    public static func platingComponents(of dish: KitchenDish) -> Set<String> {
        let componentOf = Dictionary(dish.tasks.map { ($0.id, $0.component) }, uniquingKeysWith: { first, _ in first })
        var plating = Set<String>()
        for component in dish.components {
            guard !dish.ingredients.contains(where: { $0.component == component }) else { continue }
            let own = dish.tasks.filter { $0.component == component }
            let ownIDs = Set(own.map(\.id))
            let waitedForByOthers = dish.tasks.contains { task in
                task.component != component && task.after.contains(where: ownIDs.contains)
            }
            let waitsForOthers = own.contains { task in
                task.after.contains { componentOf[$0].map { $0 != component } ?? false }
            }
            if !waitedForByOthers && waitsForOthers { plating.insert(component) }
        }
        return plating
    }

    /// `component` and every component its steps wait for, directly or not,
    /// without plating and unnamed steps.
    static func requiredComponents(of component: String, in dish: KitchenDish) -> Set<String> {
        let componentOf = Dictionary(dish.tasks.map { ($0.id, $0.component) }, uniquingKeysWith: { first, _ in first })
        let plating = platingComponents(of: dish)
        var included: Set<String> = [component]
        var queue = [component]
        while let current = queue.popLast() {
            for task in dish.tasks where task.component == current {
                for id in task.after {
                    guard let other = componentOf[id], !other.isEmpty, !plating.contains(other),
                          !included.contains(other) else { continue }
                    included.insert(other)
                    queue.append(other)
                }
            }
        }
        return included
    }
}

/// What the component picker of the menu composer shows: a search and the
/// same diet and season choices as the dish list.
public struct KitchenComponentFilter: Equatable, Sendable {
    public var searchText: String
    /// Vegetarian finds vegan components too.
    public var diet: KitchenDiet?
    public var seasonalOnly: Bool

    public init(searchText: String = "", diet: KitchenDiet? = nil, seasonalOnly: Bool = false) {
        self.searchText = searchText
        self.diet = diet
        self.seasonalOnly = seasonalOnly
    }

    /// Whether the part passes: the search finds it in its name, its dish's
    /// name or an ingredient, ignoring case and accents.
    public func matches(_ part: KitchenComponentPart, month: Int, locale: Locale = .current) -> Bool {
        if let diet, !(part.diet?.satisfies(diet) ?? false) { return false }
        if seasonalOnly && !part.isSeasonal(month: month) { return false }
        let needle = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return true }
        let haystack = [part.name, part.dishName] + part.ingredients.map(\.name)
        return haystack.contains {
            $0.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive], locale: locale) != nil
        }
    }

    /// One group per dish, in the order of `parts`.
    public struct Group: Identifiable, Equatable, Sendable {
        public let dishID: String
        public let dishName: String
        public let parts: [KitchenComponentPart]
        public var id: String { dishID }
    }

    /// The passing parts grouped by their dish; dishes without one are left out.
    public func groups(of parts: [KitchenComponentPart], month: Int) -> [Group] {
        var order: [String] = []
        var byDish: [String: [KitchenComponentPart]] = [:]
        for part in parts where matches(part, month: month) {
            if byDish[part.ref.dishID] == nil { order.append(part.ref.dishID) }
            byDish[part.ref.dishID, default: []].append(part)
        }
        return order.compactMap { id in
            byDish[id].map { Group(dishID: id, dishName: $0[0].dishName, parts: $0) }
        }
    }
}

