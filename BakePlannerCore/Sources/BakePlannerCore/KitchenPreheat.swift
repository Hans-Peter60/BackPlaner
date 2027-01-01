//
//  KitchenPreheat.swift
//  BakePlannerCore
//
//  A dish that goes into the oven needs the oven hot first, as BakePlanner
//  puts a preheating step in front of baking. The plan gets one step
//  "Backofen auf 200 °C vorheizen" per oven temperature: the oven is held
//  at that temperature for the preheating time, and every oven step at it
//  waits for the step. The scheduler switches the oven on before other
//  work, then holds the step back until it ends right when the first step
//  at that temperature goes in — not at minute 0 for a roast at minute 60
//  — as long as that does not make the plan longer (KitchenScheduler).
//
//  The steps are added for planning only (DishPlan in the apps), never to
//  the stored dish: a menu combined from several dishes gets one step per
//  temperature for its one oven, and a recipe that already says "Ofen
//  vorheizen" keeps its own step and gets none.
//

import Foundation

public enum KitchenPreheat {

    /// The prefix of the ids of the added steps.
    public static let idPrefix = "preheat-"

    /// Whether a step id belongs to an added preheating step.
    public static func isPreheat(_ id: String) -> Bool { id.hasPrefix(idPrefix) }

    /// The dish with a preheating step in front of its oven steps, one per
    /// temperature; `title` words the step for a temperature (nil: the
    /// steps do not say one). Oven steps without a temperature go in at
    /// whatever the oven is at and get a step of their own only when no
    /// oven step names one. The dish is returned as it is when it has no
    /// oven step, or already a step that preheats the oven.
    public static func adding(to dish: KitchenDish, minutes: Int = AppSettings.defaultPreheatTime,
                              title: (Int?) -> String) -> KitchenDish {
        let ovenSteps = dish.tasks.filter { $0.station == .oven }
        guard minutes > 0, !ovenSteps.isEmpty,
              !dish.tasks.contains(where: { StructuredWebRecipe.describesOvenPreheating($0.name) }) else { return dish }
        let temperatures = ovenSteps.compactMap(\.ovenTemperature)
        // The temperatures in the order their first step appears; nil
        // stands for the one step of a dish whose oven steps name none.
        var order: [Int?] = []
        if temperatures.isEmpty {
            order = [nil]
        } else {
            for temperature in temperatures where !order.contains(temperature) { order.append(temperature) }
        }
        var preheats = [KitchenTask]()
        var preheatID = [Int?: String]()
        for temperature in order {
            let id = idPrefix + (temperature.map(String.init) ?? "oven")
            guard !dish.tasks.contains(where: { $0.id == id }) else { continue }
            let first = ovenSteps.first { $0.ovenTemperature == temperature }
            // A minute to switch it on, the rest it heats on its own.
            preheats.append(KitchenTask(id: id, name: title(temperature), component: first?.component ?? "",
                                        hands: 1, unattended: max(0, minutes - 1), station: .oven,
                                        ovenTemperature: temperature))
            preheatID[temperature] = id
        }
        var result = dish
        result.tasks = preheats + dish.tasks.map { task in
            guard task.station == .oven, let id = preheatID[task.ovenTemperature] else { return task }
            return KitchenTask(id: task.id, name: task.name, component: task.component,
                               hands: task.handsMinutes, unattended: task.unattendedMinutes, station: task.station,
                               after: task.after + [id], maxWait: task.maxWait, window: task.unattendedWindow,
                               ovenTemperature: task.ovenTemperature, ingredientIDs: task.ingredientIDs, fresh: task.fresh)
        }
        return result
    }
}
