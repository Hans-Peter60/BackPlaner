//
//  ReminderReliabilityTests.swift
//  BakePlannerCoreTests
//

import Testing
@testable import BakePlannerCore

@Suite("Whether Android's reminders come on time")
struct ReminderReliabilityTests {

    @Test("Exact alarms allowed and no battery restriction: on time")
    func onTime() {
        #expect(ReminderReliability.of(exactAllowed: true, backgroundRestricted: false) == .onTime)
    }

    @Test("Without exact alarms a reminder may come late")
    func mayBeLate() {
        #expect(ReminderReliability.of(exactAllowed: false, backgroundRestricted: false) == .mayBeLate)
    }

    @Test("A restricted app is held back, whether or not exact alarms are allowed")
    func heldBack() {
        #expect(ReminderReliability.of(exactAllowed: true, backgroundRestricted: true) == .heldBack)
        #expect(ReminderReliability.of(exactAllowed: false, backgroundRestricted: true) == .heldBack)
    }

    @Test("The hint shows only when something is wrong and a reminder is still to come")
    func hint() {
        #expect(ReminderReliability.mayBeLate.showsHint(hasUpcomingReminders: true))
        #expect(ReminderReliability.heldBack.showsHint(hasUpcomingReminders: true))
        #expect(!ReminderReliability.mayBeLate.showsHint(hasUpcomingReminders: false))
        #expect(!ReminderReliability.onTime.showsHint(hasUpcomingReminders: true))
    }
}
