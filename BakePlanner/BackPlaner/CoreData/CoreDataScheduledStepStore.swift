//
//  CoreDataScheduledStepStore.swift
//  BackPlaner
//
//  The scheduled steps kept in Core Data as `NextStep` objects — the iOS
//  side of ScheduledStepStore. The queries are the ones the planning code
//  used to run on the context itself.
//

import BakePlannerCore
import Foundation
import CoreData

struct CoreDataScheduledStepStore: ScheduledStepStore {

    let context: NSManagedObjectContext

    func steps(excludingRecipe recipeName: String) -> [ScheduledStepData] {
        let request = NextStep.fetchRequest()
        request.predicate = NSPredicate(format: "recipeName != %@", recipeName)
        guard let steps = try? context.fetch(request) else { return [] }
        return steps.map { ScheduledStepData($0) }
    }

    func hasSteps(recipeName: String) -> Bool {
        let request = NextStep.fetchRequest()
        request.predicate = NSPredicate(format: "recipeName == %@", recipeName)
        request.fetchLimit = 1
        return ((try? context.count(for: request)) ?? 0) > 0
    }

    func hasSteps(recipeName: String, onOrAfter date: Date) -> Bool {
        let request = NextStep.fetchRequest()
        request.predicate = NSPredicate(format: "recipeName == %@ AND date >= %@", recipeName, date as NSDate)
        request.fetchLimit = 1
        return ((try? context.count(for: request)) ?? 0) > 0
    }

    func add(_ steps: [ScheduledStepData]) {
        for data in steps {
            let next = NextStep(context: context)
            next.id           = data.id
            next.planID       = data.planID
            next.recipeName   = data.recipeName
            next.servingScale = data.servingScale
            next.instruction  = data.instruction
            next.step         = data.step
            next.duration     = data.duration
            next.startTime    = data.startTime
            next.date         = data.date
            next.isAutomaticRecurrence = data.isAutomaticRecurrence
            next.ovenProfileID = data.ovenProfileID
            next.usesConvection = data.usesConvection
            next.recipeID     = data.recipeID.flatMap(UUID.init(uuidString:))
        }
        do {
            try context.save()
        } catch {
            AppLog.planning.error("Scheduled steps could not be saved: \(error.localizedDescription)")
        }
    }

    func removeSteps(recipeName: String) {
        let request = NextStep.fetchRequest()
        request.predicate = NSPredicate(format: "recipeName == %@", recipeName)
        if let previousSteps = try? context.fetch(request) {
            previousSteps.forEach { context.delete($0) }
            try? context.save()
        }
    }

    func allSteps() -> [StoredScheduledStep] {
        let request = NextStep.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true),
                                   NSSortDescriptor(key: "step", ascending: true)]
        guard let steps = try? context.fetch(request) else { return [] }
        // Keys are object IDs: steps stored before they had an id have none
        // of their own.
        return steps.map { StoredScheduledStep(key: $0.storeKey, data: ScheduledStepData($0)) }
    }

    func setDates(_ dates: [String: Date]) {
        var changed = false
        for (key, date) in dates {
            guard let step: NextStep = context.existingObject(storeKey: key), step.date != date else { continue }
            step.date = date
            changed = true
        }
        guard changed else { return }
        do {
            try context.save()
        } catch {
            context.rollback()
            AppLog.planning.error("The moved steps could not be saved: \(error.localizedDescription)")
        }
    }

    func removeStep(key: String) {
        guard let step: NextStep = context.existingObject(storeKey: key) else { return }
        context.delete(step)
        do {
            try context.save()
        } catch {
            AppLog.planning.error("The step done could not be removed: \(error.localizedDescription)")
        }
    }
}

extension ScheduledStepData {
    init(_ step: NextStep) {
        self.init(id: step.id,
                  planID: step.planID,
                  recipeName: step.recipeName,
                  instruction: step.instruction,
                  step: step.step,
                  startTime: step.startTime,
                  duration: step.duration,
                  date: step.date,
                  isAutomaticRecurrence: step.isAutomaticRecurrence,
                  servingScale: step.servingScale,
                  ovenProfileID: step.ovenProfileID,
                  usesConvection: step.usesConvection,
                  recipeID: step.recipeID?.uuidString)
    }
}

// MARK: - The steps of one own recipe

extension CoreDataScheduledStepStore {

    /// The steps that belong to the own recipe: those carrying its id, and
    /// those going by name — no recipe id, or the id of a recipe no longer
    /// there — whose name is the recipe's. Steps of another recipe with the
    /// same name carry that recipe's id and stay out. The rule the Android
    /// store follows (SQLiteScheduledStepStore).
    func stepObjects(of recipe: Recipe) -> [NextStep] {
        let request = NextStep.fetchRequest()
        if let id = recipe.id {
            request.predicate = NSPredicate(format: "recipeID == %@ OR recipeName == %@", id as CVarArg, recipe.name)
        } else {
            request.predicate = NSPredicate(format: "recipeName == %@", recipe.name)
        }
        guard let candidates = try? context.fetch(request), !candidates.isEmpty else { return [] }
        let living = livingRecipeIDs()
        return candidates.filter { step in
            if let id = step.recipeID, living.contains(id) {
                return id == recipe.id
            }
            return step.recipeName == recipe.name
        }
    }

    /// Whether the own recipe has a plan.
    func hasSteps(of recipe: Recipe) -> Bool {
        !stepObjects(of: recipe).isEmpty
    }

    /// Whether the own recipe has a step dated at or after `date`.
    func hasSteps(of recipe: Recipe, onOrAfter date: Date) -> Bool {
        stepObjects(of: recipe).contains { $0.date >= date }
    }

    /// The scheduled steps of the own recipe, as data.
    func steps(of recipe: Recipe) -> [StoredScheduledStep] {
        stepObjects(of: recipe)
            .sorted { ($0.date, $0.step) < ($1.date, $1.step) }
            .map { StoredScheduledStep(key: $0.storeKey, data: ScheduledStepData($0)) }
    }

    /// Deletes the plans of the own recipe and saves.
    func removeSteps(of recipe: Recipe) {
        let steps = stepObjects(of: recipe)
        guard !steps.isEmpty else { return }
        steps.forEach { context.delete($0) }
        try? context.save()
    }

    /// The own recipe was renamed from `oldName`: its plans and their pantry
    /// reservations take the new name, and steps that went by the old name
    /// now carry the recipe's id. Saves.
    func renameSteps(of recipe: Recipe, from oldName: String) {
        guard oldName != recipe.name else { return }
        // Looked up under the old name, by the rule of stepObjects(of:).
        let request = NextStep.fetchRequest()
        let steps: [NextStep]
        if let id = recipe.id {
            request.predicate = NSPredicate(format: "recipeID == %@ OR recipeName == %@", id as CVarArg, oldName)
            let living = livingRecipeIDs()
            steps = ((try? context.fetch(request)) ?? []).filter { step in
                if let stepID = step.recipeID, living.contains(stepID) { return stepID == id }
                return step.recipeName == oldName
            }
        } else {
            request.predicate = NSPredicate(format: "recipeName == %@", oldName)
            steps = (try? context.fetch(request)) ?? []
        }
        guard !steps.isEmpty else { return }
        let planIDs = Array(Set(steps.compactMap(\.planID)))
        for step in steps {
            step.recipeName = recipe.name
            step.recipeID = recipe.id
        }
        if !planIDs.isEmpty {
            let reservations = PantryReservation.fetchRequest()
            reservations.predicate = NSPredicate(format: "planID IN %@", planIDs)
            for reservation in (try? context.fetch(reservations)) ?? [] {
                reservation.recipeName = recipe.name
            }
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            AppLog.planning.error("The renamed recipe's plans could not be saved: \(error.localizedDescription)")
        }
    }

    /// The ids of the recipes in the store.
    private func livingRecipeIDs() -> Set<UUID> {
        let request = Recipe.fetchRequest()
        request.propertiesToFetch = ["id"]
        return Set(((try? context.fetch(request)) ?? []).compactMap(\.id))
    }
}
