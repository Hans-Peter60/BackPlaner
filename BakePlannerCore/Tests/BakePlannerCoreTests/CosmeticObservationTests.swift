import Foundation
import Testing
@testable import BakePlannerCore

struct CosmeticObservationTests {

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private func day(_ month: Int, _ day: Int, hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
    }

    private func batch(madeAt: Date, bestBefore: Date, observations: [CosmeticBatchObservation] = []) -> CosmeticBatch {
        var batch = CosmeticBatch(id: "b", recipeID: "r", recipeName: "Creme", madeAt: madeAt, bestBefore: bestBefore)
        batch.observations = observations
        return batch
    }

    @Test func looksAfterOneFourAndTwelveWeeksUpToBestBefore() {
        let checks = CosmeticObservationPlan.checks(for: batch(madeAt: day(1, 1), bestBefore: day(6, 1)), calendar: calendar)
        #expect(checks.map(\.week) == [1, 4, 12])
        #expect(checks[0].date == day(1, 8, hour: 9))
        #expect(checks[1].date == day(1, 29, hour: 9))
        // A batch that keeps six weeks gets no twelve-week look.
        #expect(CosmeticObservationPlan.checks(for: batch(madeAt: day(1, 1), bestBefore: day(2, 12)), calendar: calendar).map(\.week) == [1, 4])
    }

    @Test func anObservationCoversItsLookAndTheNextOneIsDue() throws {
        let seen = CosmeticBatchObservation(observedAt: day(1, 7), unchanged: true)
        let made = batch(madeAt: day(1, 1), bestBefore: day(6, 1), observations: [seen])
        let checks = CosmeticObservationPlan.checks(for: made, calendar: calendar)
        #expect(checks.map(\.done) == [true, false, false])
        let next = try #require(CosmeticObservationPlan.next(for: made, calendar: calendar))
        #expect(next.week == 4)
        #expect(CosmeticObservationPlan.reminderDate(for: made, now: day(1, 10), calendar: calendar) == day(1, 29, hour: 9))
        // Past due: still the next look, but the reminder goes to the one after.
        #expect(CosmeticObservationPlan.next(for: made, calendar: calendar)?.week == 4)
        #expect(CosmeticObservationPlan.reminderDate(for: made, now: day(2, 10), calendar: calendar) == day(3, 26, hour: 9))
    }

    @Test func aLateLookStandsForTheMissedOnes() throws {
        // Week 1 missed, looked at in week 5: weeks 1 and 4 are done, 12 is next.
        let late = batch(madeAt: day(1, 1), bestBefore: day(6, 1),
                         observations: [CosmeticBatchObservation(observedAt: day(2, 5), unchanged: true)])
        #expect(CosmeticObservationPlan.checks(for: late, calendar: calendar).map(\.done) == [true, true, false])
        #expect(CosmeticObservationPlan.next(for: late, calendar: calendar)?.week == 12)
    }

    @Test func aUsedUpBatchIsNotLookedAt() {
        var made = batch(madeAt: day(1, 1), bestBefore: day(6, 1))
        made.usedUpAt = day(1, 5)
        #expect(CosmeticObservationPlan.next(for: made, calendar: calendar) == nil)
    }

    @Test func observationsSurviveCodingAndOlderBatchesRead() throws {
        let seen = CosmeticBatchObservation(id: "o", observedAt: day(1, 8), unchanged: false, note: "riecht etwas ranzig")
        let made = batch(madeAt: day(1, 1), bestBefore: day(6, 1), observations: [seen])
        let decoded = try JSONDecoder().decode(CosmeticBatch.self, from: JSONEncoder().encode(made))
        #expect(decoded.observations == [seen])
        let older = try JSONDecoder().decode(CosmeticBatch.self, from: JSONEncoder().encode(batch(madeAt: day(1, 1), bestBefore: day(6, 1))))
        #expect(older.storedObservations == nil)
        #expect(older.observations.isEmpty)
    }

    @Test func aComparisonNamesWhatDiffered() throws {
        let recipe = CosmeticRecipe(id: "r", name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Basis", positions: [.material("water", .init(70, .gram), position: "w"),
                                                     .material("oil", .init(20, .gram), position: "o")]),
        ])
        var first = CosmeticBatch(id: "1", recipeID: "r", recipeName: "Creme", madeAt: day(1, 1), bestBefore: day(3, 1))
        var second = CosmeticBatch(id: "2", recipeID: "r", recipeName: "Creme", madeAt: day(2, 1), factor: 2, bestBefore: day(4, 1))
        second.actuals = ["o": CosmeticQuantity(45, .gram)]
        first.measuredPH = 5.5
        let other = CosmeticBatch(id: "3", recipeID: "x", recipeName: "Gel", madeAt: day(2, 2), bestBefore: day(4, 1))
        let comparison = try #require(CosmeticBatchComparison.of(recipeID: "r", batches: [second, other, first], recipe: recipe))
        #expect(comparison.batches.map(\.id) == ["1", "2"])
        #expect(comparison.factorsDiffer)
        #expect(!comparison.selectionsDiffer)
        #expect(comparison.changedPositionIDs == ["o"])
        #expect(CosmeticBatchComparison.of(recipeID: "x", batches: [other], recipe: nil) == nil)
    }

    @Test func aMissedLookDoesNotSilenceTheLaterOnes() throws {
        // Made on 1 Jan, nothing noted; on 20 Jan the week-1 look is past
        // and still due, but the reminder goes to week 4.
        let missed = batch(madeAt: day(1, 1), bestBefore: day(6, 1))
        #expect(CosmeticObservationPlan.next(for: missed, calendar: calendar)?.week == 1)
        let reminder = try #require(CosmeticObservationPlan.reminderDate(for: missed, now: day(1, 20), calendar: calendar))
        #expect(calendar.dateComponents([.month, .day], from: reminder) == DateComponents(month: 1, day: 29))
    }
}

struct CosmeticSelectionNamesTests {
    @Test func theChoicesAreNamedInRecipeWords() {
        let materials = ["jojoba": CosmeticMaterial(id: "jojoba", name: "Jojobaöl", category: .oil),
                         "avocado": CosmeticMaterial(id: "avocado", name: "Avocadoöl", category: .oil)]
        let recipe = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Basis", positions: [
                CosmeticPosition(id: "oil", .material(id: "jojoba"), .init(10, .gram),
                                 alternatives: [[CosmeticPosition(.material(id: "avocado"), .init(10, .gram))]]),
            ]),
            CosmeticBlock(id: "morning", name: "Morgen", role: .fragrance, kind: .choice(group: "Duft"), positions: []),
            CosmeticBlock(id: "evening", name: "Abend", role: .fragrance, kind: .choice(group: "Duft"), positions: []),
            CosmeticBlock(id: "rich", name: "Rückfettung", kind: .optional, positions: []),
        ], preservations: [CosmeticPreservation(id: "eux", name: "Euxyl", shelfLifeDays: 90)])
        #expect(CosmeticSelection().chosenNames(in: recipe, materials: materials) == ["Morgen"])
        let chosen = CosmeticSelection(choices: ["Duft": "evening"], included: ["rich"], alternatives: ["oil": 1], preservationID: "eux")
        #expect(chosen.chosenNames(in: recipe, materials: materials) == ["Avocadoöl", "Abend", "Rückfettung", "Euxyl"])
    }

}
