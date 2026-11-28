//
//  BakePlanScheduler.swift
//  BackPlaner
//
//  The part of planning that touches the device: the reminders, the
//  scheduled steps and bake-history entries in Core Data, and the queries
//  for plans already scheduled. Kept apart from BakePlan, BakePlanValidator,
//  BakePlanAdvisor and RecurringBakePlanner, which only calculate, so those
//  can later move into a platform-neutral package unchanged.
//

import BakePlannerCore
import Foundation
import CoreData

/// Puts a `BakePlan` into effect: the reminders and the scheduled steps.
struct BakePlanScheduler {

    let plan: BakePlan
    /// Identifies the plan's reminders: the recipe's reminder id and the plan
    /// id, so two plans of one recipe never replace each other's reminders.
    let reminderID: String
    var manager = LocalNotificationManager()

    struct Result {
        /// The recipe's steps plus the generated ones.
        let reminderCount: Int
        /// When the oven is switched on; nil for a plan without a bake, such
        /// as feeding a starter.
        let ovenOnDate: Date?
        let finishDate: Date
        /// "250 °C", if the recipe states an oven temperature.
        let ovenTemperature: String?
    }

    /// Sets a reminder for every step. `details` gives the extra text of the
    /// recipe step at that index (the ingredients a step mixes); generated
    /// steps have none.
    func scheduleReminders(details: (Int) -> String?) -> Result {
        for (index, step) in plan.scheduledSteps.enumerated() {
            _ = manager.setNotification(reminderID, step.instruction,
                                        Rational.decimalPlace(step.step, 10),
                                        plan.reminderOffset(of: step), plan.date, true,
                                        details: details(index))
        }

        let generatedSteps = plan.generatedSteps
        for generated in generatedSteps {
            _ = manager.setNotification(reminderID, generated.instruction,
                                        Rational.decimalPlace(generated.step, 10),
                                        plan.reminderOffset(of: generated), plan.date, true)
        }

        let endStep = plan.endStep
        let finishDate = manager.setNotification(reminderID, endStep.instruction, "99",
                                                 plan.reminderOffset(of: endStep), plan.date, true)

        return Result(reminderCount: plan.steps.count + generatedSteps.count + 1,
                      ovenOnDate: plan.ovenOnStep.map(plan.date(of:)),
                      finishDate: finishDate,
                      ovenTemperature: plan.ovenTemperature)
    }

    /// Writes every step of the plan as a scheduled step. `servingScale` is
    /// the factor the plan was made at, so the plan's ingredient lists show
    /// the amounts that are actually weighed out. `isAutomaticRecurrence`
    /// marks steps queued by `RecurringBakePlanner` rather than by the user, so
    /// the scheduled-steps views can hold them back until shortly before they're due.
    func writeScheduledSteps(planID: UUID, servingScale: Double, isAutomaticRecurrence: Bool = false,
                             recipeID: UUID? = nil, to store: any ScheduledStepStore) {
        store.add(plan.scheduledStepData(planID: planID, servingScale: servingScale,
                                         isAutomaticRecurrence: isAutomaticRecurrence,
                                         recipeID: recipeID?.uuidString))
    }

    func writeScheduledSteps(planID: UUID, servingScale: Double, isAutomaticRecurrence: Bool = false,
                             recipeID: UUID? = nil, in context: NSManagedObjectContext) {
        writeScheduledSteps(planID: planID, servingScale: servingScale,
                            isAutomaticRecurrence: isAutomaticRecurrence, recipeID: recipeID,
                            to: CoreDataScheduledStepStore(context: context))
    }

    /// Whether the own recipe already has scheduled steps — its own, not
    /// those of another recipe that happens to have the same name.
    static func hasPlan(of recipe: Recipe, in context: NSManagedObjectContext) -> Bool {
        CoreDataScheduledStepStore(context: context).hasSteps(of: recipe)
    }

    /// Whether the own recipe has a plan that is not over yet.
    static func hasPendingPlan(of recipe: Recipe, now: Date = Date(), in context: NSManagedObjectContext) -> Bool {
        CoreDataScheduledStepStore(context: context).hasSteps(of: recipe, onOrAfter: now)
    }

    /// Whether the recipe already has scheduled steps.
    static func hasPlan(recipeName: String, from store: any ScheduledStepStore) -> Bool {
        store.hasSteps(recipeName: recipeName)
    }

    static func hasPlan(recipeName: String, in context: NSManagedObjectContext) -> Bool {
        hasPlan(recipeName: recipeName, from: CoreDataScheduledStepStore(context: context))
    }

    /// Whether the recipe has a plan that is not over yet — a step still
    /// pending or in progress. Used to keep the automatic recurrence pass
    /// from queuing a second occurrence beside one that already covers the
    /// recipe's next due date.
    static func hasPendingPlan(recipeName: String, now: Date = Date(),
                               from store: any ScheduledStepStore) -> Bool {
        store.hasSteps(recipeName: recipeName, onOrAfter: now)
    }

    static func hasPendingPlan(recipeName: String, now: Date = Date(),
                               in context: NSManagedObjectContext) -> Bool {
        hasPendingPlan(recipeName: recipeName, now: now, from: CoreDataScheduledStepStore(context: context))
    }

    /// Reminders, scheduled steps and the bake-history entry for one plan —
    /// the part of scheduling a recipe that has nothing to do with the UI
    /// that triggered it. A starter is fed, not baked: its plan writes no
    /// bake-history entry and does not mark the recipe as baked; it writes a
    /// feeding into the starter diary at the plan's start, whose result is
    /// entered there when the feeding is over. Shared by the manual "Jetzt planen" flow
    /// (`InstructionsView`) and the automatic recurrence pass
    /// (`RecurringBakePlanner`), so the two can't drift apart.
    @discardableResult
    static func putIntoEffect(_ plan: BakePlan, for recipe: Recipe, planID: UUID,
                              servingScale: Double, manager: LocalNotificationManager,
                              isAutomaticRecurrence: Bool = false,
                              in context: NSManagedObjectContext) -> Result {
        let isStarter = StarterRecipe.isStarterFeeding(recipe)
        if !isStarter {
            recipe.bakeHistoryFlag = true
        }

        let content = RecipeExportData(recipe: recipe, includingImage: false)
        let scheduler = BakePlanScheduler(plan: plan,
                                          reminderID: "\(recipe.reminderId)-\(planID.uuidString)",
                                          manager: manager)
        let result = scheduler.scheduleReminders { index in
            let instruction = content.instructions[index]
            return ScheduledStepComponent.column(for: content,
                                                 storedComponentName: instruction.componentName,
                                                 instructionText: instruction.instruction, step: instruction.step)
                .flatMap { ScheduledStepComponent.ingredientsText(for: $0, scale: servingScale) }
        }
        scheduler.writeScheduledSteps(planID: planID, servingScale: servingScale,
                                      isAutomaticRecurrence: isAutomaticRecurrence,
                                      recipeID: recipe.id, in: context)

        // The bake history gets an entry for the end of this bake; a
        // starter's diary one for the start of this feeding.
        if isStarter {
            let feeding  = StarterFeedingLog(context: context)
            feeding.id   = UUID()
            feeding.date = plan.baseDate
            recipe.addToStarterFeedingLogs(feeding)
        } else {
            let bakeHistory     = BakeHistory(context: context)
            bakeHistory.date    = result.finishDate
            bakeHistory.comment = AppSettings.generatedRecipeTexts().missingComment
            recipe.addToBakeHistories(bakeHistory)
        }
        context.performAndWait {
            try? context.save()
        }

        // The pantry: what this bread — or this feeding's flour — will use
        // is reserved under the plan's id until the plan ends or goes.
        PantryLedgerService.reserve(recipe: content, planID: planID, scale: servingScale,
                                    planEnd: result.finishDate, in: context)

        return result
    }

    /// Drops every earlier plan of a recipe, its scheduled steps and their
    /// reminders, before a replacing plan is written. The reminders are
    /// matched by identifier prefix, which the new plan's id keeps out of:
    /// cancelling runs asynchronously and would otherwise catch the reminders
    /// being created right now.
    static func removePlans(recipeName: String, reminderPrefix: String,
                            keeping planID: UUID, in context: NSManagedObjectContext) {
        removePlans(recipeName: recipeName, reminderPrefix: reminderPrefix, keeping: planID,
                    from: CoreDataScheduledStepStore(context: context))
        // The replaced plans' pantry reservations go with them.
        PantryLedgerService.release(recipeName: recipeName, in: context)
    }

    /// Drops every earlier plan of the own recipe — by the recipe, not by
    /// its name (CoreDataScheduledStepStore.stepObjects) — with the
    /// reminders and pantry reservations of those plans.
    static func removePlans(of recipe: Recipe, keeping planID: UUID, in context: NSManagedObjectContext) {
        let store = CoreDataScheduledStepStore(context: context)
        let replaced = store.steps(of: recipe)
        store.removeSteps(of: recipe)
        NotificationActions.cancelPendingNotifications(withIdentifierPrefix: "Recipe-\(recipe.reminderId)-",
                                                       excludingContaining: planID.uuidString)
        PantryLedgerService.release(planIDs: Set(replaced.compactMap(\.data.planID)), in: context)
    }

    /// The own recipe was renamed: its plans keep up with the new name
    /// (steps and pantry reservations); reminders already set go by the
    /// step and stay.
    static func recipeRenamed(_ recipe: Recipe, from oldName: String, in context: NSManagedObjectContext) {
        CoreDataScheduledStepStore(context: context).renameSteps(of: recipe, from: oldName)
    }

    /// Drops the bake-history entries and the diary feedings the recipe's
    /// plans wrote and nobody has touched (PlannedBakeEntries,
    /// PlannedFeedingEntries): called when a plan is replaced or deleted,
    /// so neither keeps a "geplant" line for a bake or feeding that will
    /// not happen. An entry with a comment, a photo, a measurement or a
    /// feeding result stays.
    static func removePlannedBakeEntries(of recipe: Recipe, in context: NSManagedObjectContext) {
        do {
            try PlannedBakeEntries.remove(ofRecipe: recipe.storeKey, from: CoreDataBakeHistoryStore(context: context))
            try PlannedFeedingEntries.remove(ofRecipe: recipe.storeKey, from: CoreDataStarterFeedingLogStore(context: context))
        } catch {
            AppLog.persistence.error("Could not remove the planned bake-history entries: \(error)")
        }
    }

    static func removePlans(recipeName: String, reminderPrefix: String,
                            keeping planID: UUID, from store: any ScheduledStepStore) {
        store.removeSteps(recipeName: recipeName)
        NotificationActions.cancelPendingNotifications(withIdentifierPrefix: "Recipe-\(reminderPrefix)-",
                                                       excludingContaining: planID.uuidString)
    }
}

// MARK: - Plan checks against the scheduled plans in Core Data

extension BakePlan {
    func issues(in context: NSManagedObjectContext) -> [BakePlanIssue] {
        issues(from: CoreDataScheduledStepStore(context: context))
    }

    /// The findings when the plan is kept beside the recipe's earlier plans
    /// ("Zusätzlich planen"), those included.
    func additionalPlanIssues(in context: NSManagedObjectContext) -> [BakePlanIssue] {
        additionalPlanIssues(from: CoreDataScheduledStepStore(context: context))
    }
}

extension BakePlanValidator {
    static func scheduledBakeWindows(
        excluding recipeName: String,
        in context: NSManagedObjectContext,
        now: Date = Date()
    ) -> [BakeWindow] {
        scheduledBakeWindows(excluding: recipeName, from: CoreDataScheduledStepStore(context: context), now: now)
    }
}

extension BakePlanAdvisor {
    static func nightFreeDates(for plan: BakePlan, in context: NSManagedObjectContext,
                               now: Date = Date()) -> [PlanDateSuggestion] {
        nightFreeDates(for: plan, from: CoreDataScheduledStepStore(context: context), now: now)
    }

    static func hasOvenConflict(_ plan: BakePlan, in context: NSManagedObjectContext,
                                now: Date = Date()) -> Bool {
        hasOvenConflict(plan, from: CoreDataScheduledStepStore(context: context), now: now)
    }

    static func ovenFreeDates(for plan: BakePlan, in context: NSManagedObjectContext,
                              now: Date = Date()) -> [PlanDateSuggestion] {
        ovenFreeDates(for: plan, from: CoreDataScheduledStepStore(context: context), now: now)
    }
}

// MARK: - Recurring plans

extension RecurringBakePlanner {
    static func planDuration(of recipe: Recipe) -> Int {
        planDuration(of: RecipeExportData(recipe: recipe, includingImage: false))
    }

    static func nextStart(for recipe: Recipe, now: Date = Date()) -> Date? {
        nextStart(lastFinish: rhythmFinish(of: recipe),
                  duration: planDuration(of: recipe),
                  intervalDays: recipe.recurrenceIntervalDays, now: now)
    }

    /// The finish the recipe's rhythm is measured from: its last bake, or
    /// for a starter the start of its last feeding (see `rhythmFinish`).
    static func rhythmFinish(of recipe: Recipe) -> Date? {
        let lastFeeding = StarterRecipe.isStarterFeeding(recipe) ? recipe.starterFeedingLogsArray.first?.date : nil
        return rhythmFinish(lastBakeFinish: recipe.bakeHistoriesArray.first?.date,
                            lastFeedingStart: lastFeeding,
                            duration: planDuration(of: recipe))
    }

    /// Queues the next occurrence of every own recipe whose rhythm is due:
    /// one with `recurrenceIntervalDays > 0`, a bake history to measure the
    /// rhythm from, and no plan that is still pending. Only ever adds a
    /// plan — never replaces one, the way the manual "Jetzt planen" flow
    /// can.
    @MainActor
    static func scheduleDueOccurrences(in context: NSManagedObjectContext,
                                       manager: LocalNotificationManager = LocalNotificationManager(),
                                       now: Date = Date()) {
        let request = Recipe.fetchRequest()
        request.predicate = NSPredicate(format: "recurrenceIntervalDays > 0")
        guard let recipes = try? context.fetch(request) else { return }

        for recipe in recipes {
            guard !recipe.instructionsArray.isEmpty,
                  let lastFinish = rhythmFinish(of: recipe),
                  !BakePlanScheduler.hasPendingPlan(of: recipe, now: now, in: context),
                  let start = nextStartDate(lastFinish: lastFinish,
                                            duration: planDuration(of: recipe),
                                            intervalDays: recipe.recurrenceIntervalDays,
                                            now: now)
            else { continue }

            // Planned from its start, so the first step keeps its time of
            // day; the finish follows from the recipe's length.
            let plan = BakePlan(recipeName: recipe.name,
                                steps: recipe.instructionsArray.map {
                                    PlanStep(instruction: $0.instruction, step: $0.step,
                                             startTime: $0.startTime, duration: $0.duration,
                                             componentName: $0.componentName,
                                             durationWindow: $0.planDurationWindow, oven: $0.oven)
                                },
                                prepTime: recipe.prepTime,
                                anchor: .startsAt,
                                date: start,
                                languageCode: AppSettings.locale.identifier,
                                isStarterFeeding: StarterRecipe.isStarterFeeding(recipe))
                .using(OvenProfiles.stored(id: recipe.ovenProfileID) ?? OvenProfiles.selected,
                       convection: recipe.usesConvection)

            // A conflict with another plan is left for the next foreground
            // pass to retry — there is nobody here to show an error to.
            let errors = plan.issues(in: context).filter { $0.severity == .error }
            guard errors.isEmpty else {
                AppLog.planning.notice("Automatic occurrence for \(recipe.name) skipped: \(errors.map(\.message))")
                continue
            }

            let scale = ServingScale.factor(servingSize: AppSettings.storedServingSize,
                                            targetWeight: nil, baseWeight: recipe.totalWeight)
            BakePlanScheduler.putIntoEffect(plan, for: recipe, planID: UUID(),
                                            servingScale: scale, manager: manager,
                                            isAutomaticRecurrence: true, in: context)
        }
    }
}

extension NextStep {
    /// Whether an automatically-queued step should already be shown. Steps
    /// the user planned by hand are always visible; only the ones
    /// `RecurringBakePlanner` queued ahead of time are held back.
    func isVisible(at now: Date = Date()) -> Bool {
        RecurringBakePlanner.isVisible(date: date, isAutomaticRecurrence: isAutomaticRecurrence, at: now)
    }
}

extension BakePlanAdvisor {
    /// The smallest change to the windowed steps that fits the plan into
    /// the day and the ovens, against the plans scheduled in `context`.
    static func windowSuggestion(for plan: BakePlan, dependencies: [Rational.ComponentDependency],
                                 in context: NSManagedObjectContext, now: Date = Date()) -> PlanWindowSuggestion? {
        windowSuggestion(for: plan, dependencies: dependencies, from: CoreDataScheduledStepStore(context: context), now: now)
    }
}
