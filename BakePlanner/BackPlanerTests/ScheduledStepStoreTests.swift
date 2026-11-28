//
//  ScheduledStepStoreTests.swift
//  BackPlanerTests
//
//  The scheduled steps behind the planning logic: what the Core Data store
//  answers (the contract and a few checks of its own), and what planning
//  makes of the steps a store holds (InMemoryScheduledStepStore lives in
//  BakePlannerCore).
//

import BakePlannerCore
import CoreData
import Foundation
import Testing
@testable import BackPlaner

private let base = Date(timeIntervalSince1970: 1_800_000_000)

private func minute(_ offset: Int) -> Date {
    base.addingTimeInterval(TimeInterval(offset * 60))
}

private func scheduled(_ recipe: String, _ step: Double, _ instruction: String, at date: Date,
                       plan: UUID? = nil) -> ScheduledStepData {
    ScheduledStepData(id: UUID(), planID: plan, recipeName: recipe, instruction: instruction,
                      step: step, startTime: 0, duration: 0, date: date,
                      isAutomaticRecurrence: false, servingScale: 1)
}

/// Knead, bake, finish — a plan whose oven phase runs from the bake to the finish.
private func bake(_ recipe: String, startingAt start: Int) -> [ScheduledStepData] {
    [
        scheduled(recipe, 1, "Teig kneten", at: minute(start)),
        scheduled(recipe, 2, "Im Ofen backen", at: minute(start + 60)),
        scheduled(recipe, 99, "Backvorgang ist beendet", at: minute(start + 120)),
    ]
}

@Suite("Planning against the scheduled steps of a store")
struct ScheduledStepPlanningTests {

    @Test("The oven phases leave out the recipe being replaced and bakes already over")
    func scheduledBakeWindows() throws {
        let store = InMemoryScheduledStepStore(
            bake("Brot", startingAt: 0) + bake("Kuchen", startingAt: 30) + bake("Torte", startingAt: -300)
        )

        let windows = BakePlanValidator.scheduledBakeWindows(excluding: "Brot", from: store, now: base)

        #expect(windows.map(\.recipeName) == ["Kuchen"])
        let window = try #require(windows.first)
        #expect(window.start == minute(90))
        #expect(window.end == minute(150))
    }

    @Test("A plan becomes one scheduled step per step, with the plan's data on each")
    func scheduledStepData() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let plan = BakePlan(recipeName: "Brot",
                            steps: [
                                PlanStep(instruction: "Teig kneten", step: 1, startTime: 0, duration: 10),
                                PlanStep(instruction: "Teig gehen lassen", step: 2, startTime: 10, duration: 60),
                                PlanStep(instruction: "Bei 250 °C backen", step: 3, startTime: 70, duration: 40),
                            ],
                            prepTime: 110, anchor: .startsAt, date: base, languageCode: "de",
                            preheatTime: 15, calendar: calendar)
        let planID = UUID()

        let data = plan.scheduledStepData(planID: planID, servingScale: 1.5, isAutomaticRecurrence: true)

        #expect(data.map(\.step) == plan.allSteps.map(\.step))
        #expect(data.map(\.instruction) == plan.allSteps.map(\.instruction))
        #expect(data.map(\.startTime) == plan.allSteps.map(\.startTime))
        #expect(data.map(\.duration) == plan.allSteps.map(\.duration))
        #expect(data.map(\.date) == plan.allSteps.map(plan.date(of:)))
        #expect(data.allSatisfy {
            $0.planID == planID && $0.recipeName == "Brot" && $0.servingScale == 1.5 && $0.isAutomaticRecurrence
        })
        #expect(Set(data.compactMap(\.id)).count == data.count)
    }

    @Test("Removing a recipe's plans leaves the other recipes' steps alone")
    func removePlansKeepsOtherRecipes() {
        let store = InMemoryScheduledStepStore(bake("Brot", startingAt: 0) + bake("Kuchen", startingAt: 30))

        BakePlanScheduler.removePlans(recipeName: "Brot", reminderPrefix: "test-store",
                                      keeping: UUID(), from: store)

        #expect(!BakePlanScheduler.hasPlan(recipeName: "Brot", from: store))
        #expect(BakePlanScheduler.hasPlan(recipeName: "Kuchen", from: store))
        #expect(store.stored.count == 3)
    }

    @Test("A plan counts as pending while a step lies at or after now")
    func pendingPlan() {
        let store = InMemoryScheduledStepStore(bake("Brot", startingAt: 0))

        #expect(BakePlanScheduler.hasPendingPlan(recipeName: "Brot", now: minute(120), from: store))
        #expect(!BakePlanScheduler.hasPendingPlan(recipeName: "Brot", now: minute(121), from: store))
        #expect(!BakePlanScheduler.hasPendingPlan(recipeName: "Kuchen", now: base, from: store))
    }
}

// On the main actor: the store works on the view context, which is a
// main-queue context.
@Suite("Scheduled steps kept in Core Data")
@MainActor
struct CoreDataScheduledStepStoreTests {

    private func makeStore() -> CoreDataScheduledStepStore {
        CoreDataScheduledStepStore(context: PersistenceController(inMemory: true).container.viewContext)
    }

    @Test("Every check of the contract", arguments: ScheduledStepStoreContract.checks.map(\.name))
    func contract(_ name: String) throws {
        let check = try #require(ScheduledStepStoreContract.checks.first { $0.name == name })
        try check.run(makeStore())
    }

    @Test("Stored steps come back with every field")
    func roundTrip() throws {
        let store = makeStore()
        var step = scheduled("Brot", 2.5, "Im Ofen backen", at: minute(60), plan: UUID())
        step.startTime = 60
        step.duration = 40
        step.isAutomaticRecurrence = true
        step.servingScale = 1.37
        store.add([step, scheduled("Kuchen", 1, "Teig rühren", at: minute(0))])

        let found = store.steps(excludingRecipe: "Kuchen")

        #expect(found == [step])
    }

    @Test("Asking for a recipe's steps, with and without a date")
    func hasSteps() {
        let store = makeStore()
        store.add([scheduled("Brot", 1, "Teig kneten", at: minute(0))])

        #expect(store.hasSteps(recipeName: "Brot"))
        #expect(!store.hasSteps(recipeName: "Kuchen"))
        #expect(store.hasSteps(recipeName: "Brot", onOrAfter: minute(0)))
        #expect(!store.hasSteps(recipeName: "Brot", onOrAfter: minute(1)))
    }

    @Test("Removing a recipe's steps leaves the others")
    func removeSteps() {
        let store = makeStore()
        store.add(bake("Brot", startingAt: 0) + bake("Kuchen", startingAt: 30))

        store.removeSteps(recipeName: "Brot")

        #expect(!store.hasSteps(recipeName: "Brot"))
        #expect(store.steps(excludingRecipe: "Brot").count == 3)
    }

    // MARK: Plans of own recipes

    private func recipe(named name: String, in context: NSManagedObjectContext) -> Recipe {
        let recipe = Recipe(context: context)
        recipe.id = UUID()
        recipe.name = name
        recipe.summary = ""
        recipe.tags = []
        recipe.image = Data()
        try? context.save()
        return recipe
    }

    private func step(_ recipe: Recipe?, named name: String, number: Double = 1, plan: UUID = UUID()) -> ScheduledStepData {
        ScheduledStepData(id: UUID(), planID: plan, recipeName: name, instruction: "Schritt \(number)",
                          step: number, startTime: 0, duration: 10, date: minute(Int(number) * 60),
                          isAutomaticRecurrence: false, servingScale: 1, recipeID: recipe?.id?.uuidString)
    }

    @Test("A step keeps the recipe it was planned from")
    func recipeIDRoundTrip() {
        let context = PersistenceController(inMemory: true).container.viewContext
        let store = CoreDataScheduledStepStore(context: context)
        let brot = recipe(named: "Brot", in: context)
        let planned = step(brot, named: "Brot")
        let shared = step(nil, named: "Öffentliches Brot", number: 2)
        store.add([planned, shared])
        #expect(store.allSteps().map(\.data) == [planned, shared])
    }

    @Test("Two recipes of the same name keep their plans apart")
    func sameName() {
        let context = PersistenceController(inMemory: true).container.viewContext
        let store = CoreDataScheduledStepStore(context: context)
        let first = recipe(named: "Brot", in: context)
        let second = recipe(named: "Brot", in: context)
        let other = step(second, named: "Brot", number: 2)
        store.add([step(first, named: "Brot"), other])

        #expect(store.hasSteps(of: first))
        #expect(store.steps(of: second).map(\.data) == [other])
        store.removeSteps(of: first)
        #expect(store.allSteps().map(\.data) == [other])
        #expect(!store.hasSteps(of: first))
        #expect(store.hasSteps(of: second, onOrAfter: minute(120)))
        #expect(!store.hasSteps(of: second, onOrAfter: minute(121)))
    }

    @Test("Steps without a recipe id, or of a recipe gone, go by name")
    func byName() {
        let context = PersistenceController(inMemory: true).container.viewContext
        let store = CoreDataScheduledStepStore(context: context)
        let gone = recipe(named: "Zopf", in: context)
        let zopf = recipe(named: "Zopf", in: context)
        let goneStep = step(gone, named: "Zopf", number: 2)
        context.delete(gone)
        try? context.save()
        store.add([step(nil, named: "Zopf"), goneStep, step(nil, named: "Kuchen", number: 3)])
        #expect(store.steps(of: zopf).map(\.data.step) == [1, 2])
    }

    @Test("Renaming a recipe takes its plan and reservations along, not another's")
    func rename() throws {
        let context = PersistenceController(inMemory: true).container.viewContext
        let store = CoreDataScheduledStepStore(context: context)
        let reservations = CoreDataPantryReservationStore(context: context)
        let renamed = recipe(named: "Brot", in: context)
        let twin = recipe(named: "Brot", in: context)
        let plan = UUID()
        let twinPlan = UUID()
        store.add([step(renamed, named: "Brot", plan: plan), step(twin, named: "Brot", number: 2, plan: twinPlan),
                   step(nil, named: "Brot", number: 3, plan: plan)])
        // Items are known by their UUID on the iPhone.
        let flour = UUID().uuidString
        _ = try reservations.add(planID: plan, recipeName: "Brot", itemID: flour, amount: 500, unit: .gram, planEnd: minute(600))
        _ = try reservations.add(planID: twinPlan, recipeName: "Brot", itemID: flour, amount: 300, unit: .gram, planEnd: minute(600))

        renamed.name = "Dinkelbrot"
        try context.save()
        store.renameSteps(of: renamed, from: "Brot")

        #expect(store.allSteps().map(\.data.recipeName) == ["Dinkelbrot", "Brot", "Dinkelbrot"])
        #expect(store.steps(of: renamed).count == 2)
        #expect(store.steps(of: renamed).allSatisfy { $0.data.recipeID == renamed.id?.uuidString })
        #expect(store.steps(of: twin).count == 1)
        let names = try reservations.reservations().map { "\($0.planID == plan ? "plan" : "twin"):\($0.recipeName)" }
        #expect(Set(names) == ["plan:Dinkelbrot", "twin:Brot"])
    }
}
