//
//  ScheduledStepPlanningTests.swift
//  BakePlannerCoreTests
//
//  What planning makes of the steps a store holds: the oven phases of other
//  plans, and the scheduled steps a plan becomes.
//

import Foundation
import Testing
@testable import BakePlannerCore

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
}
