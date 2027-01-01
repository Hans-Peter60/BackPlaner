//
//  UnitLocalizerTests.swift
//  BakePlannerCoreTests
//
//  Units recognised and normalised from imports, with the unit table the
//  package brings along; showing them in a language stays in the app's
//  tests (it needs the app's lproj folders).
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Units in the app's language and from imports")
struct UnitLocalizerTests {

    private func ingredient(_ amount: Double, _ unit: String) -> IngredientFB {
        let ingredient = IngredientFB()
        ingredient.weight = amount
        ingredient.unit = unit
        return ingredient
    }

    // MARK: Recognition

    @Test("Spellings from all three languages map to the bundled abbreviation",
          arguments: [
            ("tsp", "TL"), ("Teaspoons", "TL"), ("c. à c.", "TL"), ("cuillère à café", "TL"), ("TL", "TL"),
            ("tbsp", "EL"), ("C. à s.", "EL"), ("Esslöffel", "EL"),
            ("cups", "Tas"), ("tasse", "Tas"),
            ("pinch", "Pr"), ("pincées", "Pr"), ("Prise", "Pr"),
            ("grams", "g"), ("gr.", "g"), ("Gramm", "g"),
            ("pcs", "St"), ("Stk.", "St"), ("pièces", "St"),
            ("eggs", "ei"), ("litres", "l"), ("sachet", "Pck"),
          ])
    func recognisesSpellings(spelling: String, abbreviation: String) {
        #expect(UnitLocalizer.canonicalAbbreviation(for: spelling) == abbreviation)
    }

    @Test("An import gets the bundled unit, so its weight can be worked out")
    func normalisesImportedUnits() {
        let salt = ingredient(2, "tsp")
        UnitLocalizer.normalize(salt)
        #expect(salt.unit == "TL")

        let weightBefore = CalcIngredientWeight().calcIngredientWeight(weight: 2, unit: "tsp", name: "Salz", num: 0, denom: 0)
        #expect(weightBefore == 10, "2 tsp should count as 2 × 5 ml, not as 2 g")
    }

    @Test("Unknown and empty units are not guessed")
    func leavesUnknownUnits() {
        #expect(UnitLocalizer.canonicalAbbreviation(for: "Würfel") == nil)
        #expect(UnitLocalizer.canonicalAbbreviation(for: "") == nil)
        #expect(UnitLocalizer.canonicalAbbreviation(for: "cc") == nil)
    }

    // MARK: Imports

    @Test("Pounds and ounces become grams, fractions included")
    func convertsImperialWeights() {
        let flour = ingredient(1, "lb")
        UnitLocalizer.normalize(flour)
        #expect(flour.unit == "g")
        #expect(flour.weight == 454)

        let butter = IngredientFB()
        butter.unit = "oz"
        butter.num = 1
        butter.denom = 2
        UnitLocalizer.normalize(butter)
        #expect(butter.unit == "g")
        #expect(butter.weight == 14)
        #expect(butter.num == 0 && butter.denom == 0)
    }

    @Test("Units the app does not know stay as they came")
    func keepsUnknownImportedUnits() {
        let yeast = ingredient(1, "Würfel")
        UnitLocalizer.normalize(yeast)
        #expect(yeast.unit == "Würfel")
    }
}
