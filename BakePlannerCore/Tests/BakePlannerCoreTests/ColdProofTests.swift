//
//  ColdProofTests.swift
//  BakePlannerCoreTests
//
//  A cold proof moved to another fridge temperature: the Ratkowsky speed,
//  the three ways of converting, the cooling phase, and the fridge steps
//  read from a recipe.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Cold proof at another fridge temperature")
struct ColdProofTests {

    @Test("At room temperature the model agrees with the Q10 rule within ten percent")
    func agreesWithQ10() {
        let ratio = ColdProof.rate(at: 22) / ColdProof.rate(at: 12)
        #expect(abs(ratio - ProofTiming.defaultQ10) / ProofTiming.defaultQ10 < 0.1)
        #expect(ColdProof.rate(at: -6) == 0)
        #expect(ColdProof.rate(at: -10) == 0)
    }

    /// Fridge, yeast share in percent, time with the same yeast in minutes.
    static let table: [(Double, Int, Int)] = [(4, 64, 1845), (6, 44, 1275), (8, 33, 945)]

    @Test("48 hours at 2 °C, the table of the proposal", arguments: table)
    func proposalTable(fridge: Double, yeastPercent: Int, minutes: Int) throws {
        let recipe = ColdProof.Recipe(minutes: 48 * 60, temperature: 2, yeastGrams: 2)
        let sameTime = try #require(ColdProof.convert(recipe, fridge: fridge, keep: .time))
        #expect(Int((sameTime.yeastFactor * 100).rounded()) == yeastPercent)
        #expect(sameTime.minutes == 48 * 60)
        #expect(sameTime.yeastGrams == ColdProof.roundedGrams(2 * sameTime.yeastFactor))
        let sameYeast = try #require(ColdProof.convert(recipe, fridge: fridge, keep: .yeast))
        #expect(sameYeast.minutes == minutes)
        #expect(sameYeast.yeastFactor == 1 && sameYeast.yeastGrams == 2)
    }

    @Test("There and back again gives the recipe")
    func symmetry() throws {
        let there = try #require(ColdProof.convert(.init(minutes: 1440, temperature: 3), fridge: 7, keep: .time))
        let back = try #require(ColdProof.convert(.init(minutes: 1440, temperature: 7), fridge: 3, keep: .time))
        #expect(abs(there.yeastFactor * back.yeastFactor - 1) < 1e-9)
    }

    @Test("An own time takes the yeast that goes with it")
    func ownTime() throws {
        let recipe = ColdProof.Recipe(minutes: 48 * 60, temperature: 2, yeastGrams: 3)
        // Half the time at the same temperature: twice the yeast.
        let half = try #require(ColdProof.convert(recipe, fridge: 2, keep: .ownTime, ownMinutes: 24 * 60))
        #expect(abs(half.yeastFactor - 2) < 1e-9)
        #expect(half.yeastGrams == 6)
        #expect(half.minutes == 24 * 60)
    }

    @Test("Cooling down softens the difference between two fridges")
    func cooling() throws {
        let recipe = ColdProof.Recipe(minutes: 24 * 60, temperature: 2)
        let still = try #require(ColdProof.convert(recipe, fridge: 6, keep: .time))
        let balls = try #require(ColdProof.convert(recipe, fridge: 6, keep: .time, doughTemperature: 22, size: .balls))
        let tub = try #require(ColdProof.convert(recipe, fridge: 6, keep: .time, doughTemperature: 22, size: .tub))
        #expect(still.yeastFactor < balls.yeastFactor)
        #expect(balls.yeastFactor < tub.yeastFactor)
        #expect(tub.yeastFactor < 1)
        // The inverse finds the time back.
        let fermented = ColdProof.fermentation(minutes: 600, fridge: 4, doughTemperature: 20, size: .tub)
        let minutes = try #require(ColdProof.minutes(toFerment: fermented, fridge: 4, doughTemperature: 20, size: .tub))
        #expect(abs(minutes - 600) < 1)
    }

    @Test("Small amounts of yeast are rounded finely and flagged")
    func smallYeast() throws {
        let result = try #require(ColdProof.convert(.init(minutes: 2880, temperature: 2, yeastGrams: 0.8), fridge: 8, keep: .time))
        #expect(result.yeastGrams == 0.26)
        #expect(result.isSmallYeast)
        #expect(ColdProof.roundedGrams(3.46) == 3.5)
        #expect(ColdProof.roundedMinutes(47) == 45)
        #expect(ColdProof.roundedMinutes(1283) == 1290)
    }

    @Test("A fridge at the model's floor cannot ferment, and an empty recipe converts to nothing")
    func impossible() {
        #expect(ColdProof.convert(.init(minutes: 600, temperature: 2), fridge: -6, keep: .yeast) == nil)
        #expect(ColdProof.convert(.init(minutes: 0, temperature: 2), fridge: 5, keep: .time) == nil)
    }

    static let statedTexts: [(String, Double)] = [
        ("Die Teiglinge 48 Stunden bei 2 °C im Kühlschrank reifen lassen.", 2),
        ("Über Nacht im Kühlschrank bei 4-6 °C gehen lassen.", 5),
        ("Retard in the fridge at 38 °F for 24 hours.", 3.3),
        ("Laisser 24 h au frigo à 3 °C.", 3),
    ]

    @Test("Fridge temperatures are read from the step, in °C, °F and as ranges", arguments: statedTexts)
    func reads(_ text: String, _ expected: Double) {
        #expect(ColdProof.statedTemperature(in: text) == expected)
    }

    @Test("A dough temperature or a warm step is no fridge temperature")
    func ignores() {
        #expect(ColdProof.statedTemperature(in: "Kneten (Teigtemperatur 8 °C) und kühl stellen") == nil)
        #expect(ColdProof.statedTemperature(in: "Bei 24 °C gehen lassen") == nil)
        #expect(ColdProof.statedTemperature(in: "Im Kühlschrank 24 Stunden gehen lassen") == nil)
    }

    @Test("Only fridge steps that name a temperature are converted")
    func steps() {
        let steps = ColdProof.steps(
            instructions: ["Teig kneten.", "2 Stunden bei 24 °C gehen lassen.",
                           "Teiglinge 48 Stunden bei 2 °C im Kühlschrank.", "Über Nacht kühl stellen."],
            durations: [10, 120, 2880, 600])
        #expect(steps == [ColdProof.Step(index: 2, minutes: 2880, temperature: 2)])
    }

    @Test("The line in 'Gare heute' names the time and the yeast share")
    func text() throws {
        let step = ColdProof.Step(index: 2, minutes: 2880, temperature: 2)
        let line = try #require(ColdProof.stepText(step, fridge: 6))
        #expect(line.contains("21h 15m") || line.contains("21 h 15"))
        #expect(line.contains("44 %"))
        #expect(ColdProof.recipeText(step).contains("2 °C"))
    }
}
