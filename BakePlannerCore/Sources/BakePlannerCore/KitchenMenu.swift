//
//  KitchenMenu.swift
//  BakePlannerCore
//
//  Several dishes as one plan: a menu of courses cooked against one clock
//  in one kitchen. The courses become one combined dish — every step and
//  ingredient keeps its course as a prefix ("Vorspeise – Salat"; the list
//  joins components with a middle dot, so the dash keeps them apart) — and the
//  gap between two courses is a step of its own with no hands and no
//  station: "Vorspeise servieren", as long as the guests eat. The next
//  course's final steps wait for it, so the scheduler plates the starter
//  that many minutes before the main and cooks the main while it is eaten.
//  The result is an ordinary dish: planned, cooked, shared and synced like
//  any other.
//

import Foundation

/// One course of a menu: the dish, how it is called in the plan ("Vorspeise"),
/// and how many minutes pass between serving it and plating the next.
public struct KitchenMenuCourse: Equatable, Sendable {
    public var dish: KitchenDish
    public var label: String
    /// Minutes between this course on the table and the next one plated; 0
    /// serves them together. Ignored on the last course.
    public var gapAfterMinutes: Int

    public init(dish: KitchenDish, label: String, gapAfterMinutes: Int = 0) {
        self.dish = dish
        self.label = label
        self.gapAfterMinutes = max(0, gapAfterMinutes)
    }
}

public enum KitchenMenu {

    /// The id of the serving step of course `index`.
    public static func servingStepID(course index: Int) -> String { "c\(index)-serve" }

    /// The serving steps of a menu the cook eats along — the meals the
    /// scheduler keeps the hands off (KitchenScheduler `table`); empty for
    /// any other dish.
    public static func tableSteps(of dish: KitchenDish) -> Set<String> {
        guard dish.menu?.hostEats == true else { return [] }
        let ids = Set(dish.tasks.map(\.id))
        return Set((0..<max(dish.tasks.count, 1)).map(servingStepID(course:)).filter(ids.contains))
    }

    /// The courses as one dish. `serveTitle` words the serving step for a
    /// course label — the app passes its localized "%@ servieren".
    public static func combined(name: String, courses: [KitchenMenuCourse], id: String = UUID().uuidString,
                                createdAt: Date = Date(), serveTitle: (String) -> String) -> KitchenDish {
        var tasks = [KitchenTask]()
        var ingredients = [KitchenIngredient]()
        /// The steps of the previous course that the next course's final
        /// steps wait for: its serving step, or its own finals with no gap.
        var waitFor: [String] = []
        for (index, course) in courses.enumerated() {
            let prefix = "c\(index)-"
            let label = course.label.trimmingCharacters(in: .whitespaces)
            func component(_ name: String) -> String {
                let trimmed = name.trimmingCharacters(in: .whitespaces)
                return trimmed.isEmpty || trimmed == label ? label : label + " – " + trimmed
            }
            let ids = Set(course.dish.tasks.map(\.id))
            let dependedOn = Set(course.dish.tasks.flatMap(\.after))
            let finals = course.dish.tasks.filter { !dependedOn.contains($0.id) }.map { prefix + $0.id }
            for task in course.dish.tasks {
                var after = task.after.filter(ids.contains).map { prefix + $0 }
                if finals.contains(prefix + task.id) { after += waitFor }
                tasks.append(KitchenTask(id: prefix + task.id, name: task.name, component: component(task.component),
                                         hands: task.handsMinutes, unattended: task.unattendedMinutes,
                                         station: task.station, after: after, maxWait: task.maxWait,
                                         window: task.unattendedWindow, ovenTemperature: task.ovenTemperature,
                                         ingredientIDs: task.ingredientIDs.map { prefix + $0 }, fresh: task.fresh))
            }
            for ingredient in course.dish.ingredients {
                ingredients.append(KitchenIngredient(id: prefix + ingredient.id, name: ingredient.name,
                                                     amount: ingredient.amount, unit: ingredient.unit,
                                                     component: component(ingredient.component), note: ingredient.note))
            }
            if index < courses.count - 1, course.gapAfterMinutes > 0 {
                let serve = servingStepID(course: index)
                tasks.append(KitchenTask(id: serve, name: serveTitle(label), component: label,
                                         hands: 0, unattended: course.gapAfterMinutes, after: finals))
                waitFor = [serve]
            } else {
                waitFor = finals
            }
        }
        return KitchenDish(id: id, name: name, source: .menu, servings: nil, createdAt: createdAt,
                           tasks: tasks, ingredients: ingredients).consistent()
    }

    /// The id of the plating step of a course made of several parts.
    public static let platingStepID = "plate"

    /// One course made of parts of several dishes — whole dishes or slices
    /// of them (KitchenComponents.slice) — as a dish of its own: every part
    /// keeps its steps and ingredients under the prefix "p<index>-", and a
    /// last step `plateTitle` waits for the end of every part. Components of
    /// the same name in two parts get their dish's name ("Sauce
    /// (Rinderbraten)"). A single part is returned as it is.
    public static func course(name: String, parts: [KitchenDish], plateTitle: String,
                              plateMinutes: Int = 2) -> KitchenDish {
        if parts.count == 1, var only = parts.first {
            only.name = name
            return only
        }
        let counts = parts.flatMap { Set($0.components) }.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        var tasks = [KitchenTask]()
        var ingredients = [KitchenIngredient]()
        var finals = [String]()
        for (index, part) in parts.enumerated() {
            let prefix = "p\(index)-"
            func component(_ name: String) -> String {
                (counts[name] ?? 0) > 1 ? name + " (" + part.name + ")" : name
            }
            let dependedOn = Set(part.tasks.flatMap(\.after))
            finals += part.tasks.filter { !dependedOn.contains($0.id) }.map { prefix + $0.id }
            for task in part.tasks {
                tasks.append(KitchenTask(id: prefix + task.id, name: task.name, component: component(task.component),
                                         hands: task.handsMinutes, unattended: task.unattendedMinutes,
                                         station: task.station, after: task.after.map { prefix + $0 }, maxWait: task.maxWait,
                                         window: task.unattendedWindow, ovenTemperature: task.ovenTemperature,
                                         ingredientIDs: task.ingredientIDs.map { prefix + $0 }, fresh: task.fresh))
            }
            for ingredient in part.ingredients {
                ingredients.append(KitchenIngredient(id: prefix + ingredient.id, name: ingredient.name,
                                                     amount: ingredient.amount, unit: ingredient.unit,
                                                     component: component(ingredient.component), note: ingredient.note))
            }
        }
        if !finals.isEmpty {
            tasks.append(KitchenTask(id: platingStepID, name: plateTitle, hands: plateMinutes, after: finals))
        }
        return KitchenDish(name: name, source: .menu, tasks: tasks, ingredients: ingredients).consistent()
    }
}
