//
//  BakeModeChimeTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Which step the bake mode chimes for")
struct BakeModeChimeTests {

    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
    private let plan = UUID()

    private func step(_ instruction: String, number: Double, minutes: Int) -> ScheduledStepData {
        ScheduledStepData(id: UUID(), planID: plan, recipeName: "Brot", instruction: instruction, step: number,
                          startTime: 0, duration: 0, date: now.addingTimeInterval(TimeInterval(minutes * 60)),
                          isAutomaticRecurrence: false, servingScale: 1)
    }

    @Test("The next start ahead chimes; a step already due does not")
    func nextAhead() {
        let overdue = step("Teig kneten", number: 1, minutes: -5)
        let fold = step("Dehnen und falten", number: 2, minutes: 30)
        let shape = step("Formen", number: 3, minutes: 90)
        let next = BakeModeChime.next(in: [shape, overdue, fold], after: now, alreadyChimed: [], alarmScope: .off)
        #expect(next?.id == fold.id)
    }

    @Test("A step that chimed already is passed over")
    func alreadyChimed() throws {
        let fold = step("Dehnen und falten", number: 2, minutes: 30)
        let shape = step("Formen", number: 3, minutes: 90)
        let next = BakeModeChime.next(in: [fold, shape], after: now,
                                      alreadyChimed: [try #require(fold.id)], alarmScope: .off)
        #expect(next?.id == shape.id)
    }

    @Test("A step that rings as an alarm gets no chime beside it")
    func alarmStepsSkipped() {
        let preheat = step("Backofen anstellen (250 °C)", number: 2.9, minutes: 30)
        let bake = step("Bei 250 °C 45 Minuten backen", number: 3, minutes: 60)
        let cool = step("Auskühlen lassen", number: 4, minutes: 105)
        let end = step("Backende", number: 99, minutes: 120)
        let steps = [preheat, bake, cool, end]
        #expect(BakeModeChime.next(in: steps, after: now, alreadyChimed: [], alarmScope: .oven)?.id == cool.id)
        #expect(BakeModeChime.next(in: steps, after: now, alreadyChimed: [], alarmScope: .all) == nil)
        #expect(BakeModeChime.next(in: steps, after: now, alreadyChimed: [], alarmScope: .off)?.id == preheat.id)
    }

    @Test("Steps starting together chime once")
    func together() {
        let first = step("Vorteig ansetzen", number: 1, minutes: 30)
        let second = step("Brühstück ansetzen", number: 1.1, minutes: 30)
        let later = step("Hauptteig kneten", number: 2, minutes: 600)
        let steps = [first, second, later]
        #expect(BakeModeChime.next(in: steps, after: now, alreadyChimed: [], alarmScope: .off)?.date == first.date)
        // Asked again once the chime has sounded: the two are behind.
        #expect(BakeModeChime.next(in: steps, after: first.date, alreadyChimed: [], alarmScope: .off)?.id == later.id)
    }

    @Test("Nothing ahead, nothing to chime")
    func nothing() {
        #expect(BakeModeChime.next(in: [step("Formen", number: 3, minutes: -1)], after: now,
                                   alreadyChimed: [], alarmScope: .off) == nil)
    }
}
