//
//  PantryIntakeTests.swift
//  BakePlannerCoreTests
//
//  What a bought shopping-list line puts into the pantry.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Pantry: what a bought line puts in")
struct PantryIntakeTests {

    @Test("What a shopping-list line puts in: kilograms and pieces as written, the rest in grams")
    func intake() {
        #expect(Pantry.intake(unit: "kg", weight: 2.5, normWeight: 2_500, num: 0, denom: 0) == (2.5, .kilogram))
        #expect(Pantry.intake(unit: "St", weight: 0, normWeight: 0, num: 1, denom: 2) == (1, .piece))
        #expect(Pantry.intake(unit: "St", weight: 6, normWeight: 6, num: 0, denom: 0) == (6, .piece))
        #expect(Pantry.intake(unit: "EL", weight: 2, normWeight: 30, num: 0, denom: 0) == (30, .gram))
        #expect(Pantry.intake(unit: "g", weight: 450, normWeight: 450, num: 0, denom: 0) == (450, .gram))
    }
}
