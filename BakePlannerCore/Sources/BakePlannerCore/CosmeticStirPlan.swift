//
//  CosmeticStirPlan.swift
//  BakePlannerCore
//
//  The order of a CarePlanner recipe's steps for the stirring mode: a list
//  of stages, each with the steps that run side by side. A step follows the
//  one before it, or waits for the steps it names; steps that a later step
//  waits for together run side by side ("heat the fat phase" and "heat the
//  water", then "stir the water into the fat phase").
//

import Foundation

public enum CosmeticStirPlan {

    /// The steps in stages: every step after the stages it depends on, side
    /// by side with the steps that are ready at the same time; recipe order
    /// within a stage. Unknown ids in `after` and loops are ignored.
    public static func stages(of steps: [CosmeticStep]) -> [[CosmeticStep]] {
        guard !steps.isEmpty else { return [] }
        let ids = Set(steps.map(\.id))
        // Steps that a later step waits for together with others.
        var joined: [Set<String>] = []
        for step in steps where step.after.filter(ids.contains).count > 1 {
            joined.append(Set(step.after.filter(ids.contains)))
        }

        var dependencies: [String: [String]] = [:]
        for (index, step) in steps.enumerated() {
            let named = step.after.filter { ids.contains($0) && $0 != step.id }
            if !named.isEmpty {
                dependencies[step.id] = named
            } else if index > 0 {
                let previous = steps[index - 1]
                // Two steps joined by a later one do not wait for each other:
                // this one starts where the previous one started.
                if joined.contains(where: { $0.contains(previous.id) && $0.contains(step.id) }) {
                    dependencies[step.id] = dependencies[previous.id] ?? []
                } else {
                    dependencies[step.id] = [previous.id]
                }
            } else {
                dependencies[step.id] = []
            }
        }

        // Each step's stage: one after the latest stage it depends on.
        var stage: [String: Int] = [:]
        func level(_ id: String, _ visiting: Set<String>) -> Int {
            if let known = stage[id] { return known }
            guard !visiting.contains(id) else { return 0 }
            let value = (dependencies[id] ?? []).map { level($0, visiting.union([id])) + 1 }.max() ?? 0
            stage[id] = value
            return value
        }
        for step in steps { _ = level(step.id, []) }
        let count = (stage.values.max() ?? 0) + 1
        return (0..<count).map { level in steps.filter { stage[$0.id] == level } }.filter { !$0.isEmpty }
    }

    /// The parts of a batch a step adds, in the batch's order. A position a
    /// step names stands for its chosen alternative too.
    public static func parts(of step: CosmeticStep, in recipe: CosmeticRecipe,
                             _ composition: CosmeticComposition) -> [CosmeticComposition.Part] {
        let named = Set(step.positionIDs)
        guard !named.isEmpty else { return [] }
        var ids = named
        for position in recipe.blocks.flatMap(\.positions) where named.contains(position.id) {
            for group in position.alternatives { ids.formUnion(group.map(\.id)) }
        }
        return composition.parts.filter { ids.contains($0.position.id) }
    }

    /// The parts no step names, in the batch's order: the stirring mode
    /// shows them with the last step, so nothing is left out. None when no
    /// step names any part.
    public static func unassignedParts(of recipe: CosmeticRecipe, _ composition: CosmeticComposition) -> [CosmeticComposition.Part] {
        // Steps that name no ingredient at all ("Alles aufschmelzen"): the
        // list to have at hand says everything, nothing is left over.
        guard recipe.steps.contains(where: { !$0.positionIDs.isEmpty }) else { return [] }
        let assigned = Set(recipe.steps.flatMap { parts(of: $0, in: recipe, composition).map(\.position.id) })
        return composition.parts.filter { !assigned.contains($0.position.id) }
    }
}
