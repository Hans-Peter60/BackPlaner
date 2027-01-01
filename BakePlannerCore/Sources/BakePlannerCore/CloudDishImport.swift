//
//  CloudDishImport.swift
//  BakePlannerCore
//
//  What the cloud AI answers when it reads a cooking recipe for
//  CookPlanner (Cloud Function analyzeDishSteps), and the dish built from
//  it: every number held to a plausible range, dependencies only
//  backwards so no step waits for itself, the rest filled by the defaults.
//

import Foundation

public struct CloudDishAnalysis: Decodable, Sendable {
    public let dish: CloudDish
    public let model: String
    public let freeImports: CloudRecipeAnalysis.FreeImports?

    public init(dish: CloudDish, model: String, freeImports: CloudRecipeAnalysis.FreeImports? = nil) {
        self.dish = dish
        self.model = model
        self.freeImports = freeImports
    }
}

public struct CloudDish: Decodable, Sendable {
    public var title: String?
    public var servings: Int?
    public var sourceLanguage: String?
    public var components: [String]?
    public var steps: [CloudDishStep]
    public var ingredients: [CloudDishIngredient]?
    public var warnings: [String]?

    public init(title: String? = nil, servings: Int? = nil, sourceLanguage: String? = nil,
                components: [String]? = nil, steps: [CloudDishStep], ingredients: [CloudDishIngredient]? = nil,
                warnings: [String]? = nil) {
        self.title = title
        self.servings = servings
        self.sourceLanguage = sourceLanguage
        self.components = components
        self.steps = steps
        self.ingredients = ingredients
        self.warnings = warnings
    }
}

public struct CloudDishIngredient: Decodable, Sendable {
    public var name: String?
    /// 0 when the recipe gives no amount.
    public var amount: Double?
    public var unit: String?
    public var componentName: String?
    public var note: String?

    public init(name: String? = nil, amount: Double? = nil, unit: String? = nil, componentName: String? = nil,
                note: String? = nil) {
        self.name = name
        self.amount = amount
        self.unit = unit
        self.componentName = componentName
        self.note = note
    }
}

public struct CloudDishStep: Decodable, Sendable {
    public var text: String?
    public var componentName: String?
    public var handsMinutes: Int?
    public var unattendedMinutes: Int?
    public var unattendedMinMinutes: Int?
    public var unattendedMaxMinutes: Int?
    /// "none", "burner" or "oven".
    public var station: String?
    public var ovenTemperature: Int?
    /// -1 when the result keeps.
    public var maxWaitMinutes: Int?
    /// Indices of the steps this one waits for.
    public var dependsOn: [Int]?
    /// Indices into the dish's ingredients this step uses.
    public var ingredientIndices: [Int]?
    /// Whether the step belongs right before serving; nil from a function
    /// that does not say.
    public var beforeServing: Bool?

    public init(text: String? = nil, componentName: String? = nil, handsMinutes: Int? = nil,
                unattendedMinutes: Int? = nil, unattendedMinMinutes: Int? = nil, unattendedMaxMinutes: Int? = nil,
                station: String? = nil, ovenTemperature: Int? = nil, maxWaitMinutes: Int? = nil,
                dependsOn: [Int]? = nil, ingredientIndices: [Int]? = nil, beforeServing: Bool? = nil) {
        self.beforeServing = beforeServing
        self.ingredientIndices = ingredientIndices
        self.text = text
        self.componentName = componentName
        self.handsMinutes = handsMinutes
        self.unattendedMinutes = unattendedMinutes
        self.unattendedMinMinutes = unattendedMinMinutes
        self.unattendedMaxMinutes = unattendedMaxMinutes
        self.station = station
        self.ovenTemperature = ovenTemperature
        self.maxWaitMinutes = maxWaitMinutes
        self.dependsOn = dependsOn
    }
}

public enum CloudDishImport {

    /// The dish as the editor shows it before the cook keeps it. Steps
    /// without text are dropped; a dependency on a later step or on
    /// itself is dropped too, so the plan cannot run in a circle.
    /// Dependencies: when the answer names any, they are taken as given
    /// (an empty list then means the step can start right away; a list
    /// that named only invalid steps falls back to the component's
    /// previous step); when the answer names none at all, the defaults
    /// chain each component and let the last step wait for everything.
    /// `fallbackName` is the app's word for a dish without a title.
    public static func dish(from cloud: CloudDish, source: KitchenDishSource, now: Date = Date(),
                            fallbackName: String = "Gericht") -> KitchenDish {
        let steps = cloud.steps.enumerated().compactMap { index, step -> (Int, CloudDishStep, String)? in
            let text = (step.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : (index, step, text)
        }
        // Original index → id, for the dependencies.
        var ids = [Int: String]()
        for (position, entry) in steps.enumerated() { ids[entry.0] = "step-\(position + 1)" }

        // Ingredients without a name are dropped; the rest keep their
        // index for the steps that name them.
        var ingredientIDs = [Int: String]()
        var ingredients = [KitchenIngredient]()
        for (index, cloudIngredient) in (cloud.ingredients ?? []).enumerated() {
            let name = (cloudIngredient.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { continue }
            let id = "ingredient-\(ingredients.count + 1)"
            ingredientIDs[index] = id
            ingredients.append(KitchenIngredient(
                id: id, name: name, amount: cloudIngredient.amount,
                unit: (cloudIngredient.unit ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                component: (cloudIngredient.componentName ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                note: (cloudIngredient.note ?? "").trimmingCharacters(in: .whitespacesAndNewlines)))
        }

        let explicitDependencies = steps.contains { !($0.1.dependsOn ?? []).isEmpty }
        var previousInComponent = [String: String]()
        let tasks = steps.map { original, step, text -> KitchenTask in
            let id = ids[original] ?? "step-\(original)"
            let hands = Plausible.minutes(step.handsMinutes ?? 0)
            let unattended = Plausible.minutes(step.unattendedMinutes ?? 0)
            var window: ClosedRange<Int>?
            if let low = step.unattendedMinMinutes, let high = step.unattendedMaxMinutes, high > 0, low <= high {
                window = Plausible.minutes(low)...Plausible.minutes(high)
            }
            let station: KitchenStation?
            switch (step.station ?? "").lowercased() {
            case "burner", "herd", "platte": station = .burner
            case "oven", "ofen", "backofen": station = .oven
            default: station = nil
            }
            let temperature = step.ovenTemperature.flatMap { $0 > 0 ? Plausible.temperature(Double($0)).map(Int.init) : nil }
            let maxWait = step.maxWaitMinutes.flatMap { $0 >= 0 ? Plausible.minutes($0) : nil }
            let named = step.dependsOn ?? []
            var after = named.filter { $0 < original && $0 >= 0 }.compactMap { ids[$0] }
            let component = (step.componentName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if explicitDependencies, after.isEmpty, !named.isEmpty, let previous = previousInComponent[component] {
                after = [previous]
            }
            previousInComponent[component] = id
            let used = (step.ingredientIndices ?? []).compactMap { ingredientIDs[$0] }
            return KitchenTask(id: id, name: text, component: component, hands: hands, unattended: unattended, station: station, after: after,
                               maxWait: maxWait, window: window, ovenTemperature: temperature, ingredientIDs: used,
                               fresh: step.beforeServing)
        }

        let title = (cloud.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let servings = cloud.servings.flatMap { $0 > 0 ? min($0, 99) : nil }
        return KitchenDish(name: title.isEmpty ? fallbackName : title,
                           source: source, servings: servings, createdAt: now,
                           tasks: explicitDependencies ? tasks : KitchenDishDefaults.withDependencies(tasks),
                           ingredients: ingredients)
    }
}
