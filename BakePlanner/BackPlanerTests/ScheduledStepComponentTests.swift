//
//  ScheduledStepComponentTests.swift
//  BackPlanerTests
//

import BakePlannerCore
import Testing
@testable import BackPlaner

@Suite("Component of a planned step")
struct ScheduledStepComponentTests {

    // Finding the component and its ingredient text is tested in the
    // package (ScheduledStepComponentTests in BakePlannerCoreTests).

    @Test("The reminder body keeps the bare instruction when there are no details")
    func reminderBodyWithoutDetails() {
        #expect(NotificationActions.reminderBody(instruction: "Teig falten", details: nil) == "Teig falten")
        #expect(NotificationActions.reminderBody(instruction: "Teig falten", details: "") == "Teig falten")
    }

    @Test("The reminder body puts the details under the instruction")
    func reminderBodyWithDetails() {
        #expect(NotificationActions.reminderBody(instruction: "Vorteig A herstellen", details: "Zutaten:\n• 200 g Mehl")
                == "Vorteig A herstellen\n\nZutaten:\n• 200 g Mehl")
    }
}
