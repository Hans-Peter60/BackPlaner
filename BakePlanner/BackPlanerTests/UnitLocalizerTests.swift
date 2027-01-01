//
//  UnitLocalizerTests.swift
//  BackPlanerTests
//

import BakePlannerCore
import Foundation
import Testing
@testable import BackPlaner

// Recognising and normalising units is tested in the package
// (UnitLocalizerTests in BakePlannerCoreTests); showing them needs the
// app's lproj folders.
@Suite("Units in the app's language")
@MainActor
struct UnitLocalizerTests {

    private func bundle(_ language: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }

    // MARK: Display

    @Test("German shows the stored unit unchanged")
    func germanIsUnchanged() throws {
        let german = try bundle("de")
        #expect(UnitLocalizer.display("TL", amount: 3, language: "de", bundle: german) == "TL")
        #expect(UnitLocalizer.display("Tasse", amount: 2, language: "de", bundle: german) == "Tasse")
        #expect(UnitLocalizer.display("TL", style: .name, language: "de", bundle: german) == "Teelöffel")
    }

    @Test("English and French show their own abbreviations, with plurals")
    func translatesAbbreviations() throws {
        let english = try bundle("en")
        let french = try bundle("fr")

        #expect(UnitLocalizer.display("TL", amount: 2, language: "en", bundle: english) == "tsp")
        #expect(UnitLocalizer.display("Tas", amount: 1, language: "en", bundle: english) == "cup")
        #expect(UnitLocalizer.display("Tas", amount: 2, language: "en", bundle: english) == "cups")
        #expect(UnitLocalizer.display("Pr", amount: 1.5, language: "fr", bundle: french) == "pincée")
        #expect(UnitLocalizer.display("Pr", amount: 2, language: "fr", bundle: french) == "pincées")
        #expect(UnitLocalizer.display("EL", amount: 3, language: "fr", bundle: french) == "c. à s.")
        // Older recipes that store the German name are translated as well.
        #expect(UnitLocalizer.display("Gramm", amount: 500, language: "en", bundle: english) == "g")
    }

    @Test("Spelled-out names for reading aloud and for the picker")
    func translatesNames() throws {
        let english = try bundle("en")
        #expect(UnitLocalizer.display("TL", amount: 2, style: .name, language: "en", bundle: english) == "teaspoons")

        let teaspoon = try #require(GlobalVariables.bundledUnitSets.first { $0.abbreviation == "TL" })
        #expect(UnitLocalizer.menuTitle(for: teaspoon, language: "en", bundle: english) == "tsp - teaspoon")
    }

    @Test("Custom and free-text units are shown as written")
    func keepsUnknownUnitsOnScreen() throws {
        let english = try bundle("en")
        #expect(UnitLocalizer.display("Würfel", amount: 2, language: "en", bundle: english) == "Würfel")
    }
}
