//
//  TotalIngredientsTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Total ingredients over all components")
struct TotalIngredientsTests {

    private func ingredient(_ name: String, _ weight: Double, unit: String = "g") -> TotalIngredientData {
        TotalIngredientData(name: name, unit: unit, weight: weight, numerator: 0, denominator: 0)
    }

    /// A whole-product row as the import writes it: no weight, 1/1.
    private func wholeProduct(_ name: String) -> TotalIngredientData {
        TotalIngredientData(name: name, unit: "", weight: 0, numerator: 1, denominator: 1)
    }

    private func column(_ name: String, _ ingredients: [TotalIngredientData]) -> ComponentColumn {
        ComponentColumn(id: name, name: name, ingredients: ingredients)
    }

    private func lines(_ components: [ComponentColumn]) -> [String] {
        TotalIngredientsList.totalIngredients(of: components).map { "\($0.weight) \($0.unit) \($0.name)" }
    }

    @Test("An ingredient named like its own component is counted once, its reference in the main dough not at all")
    func ownComponentIngredientIsRaw() {
        // The sourdough bread with potatoes: the component "Kartoffeln
        // (gekocht)" cooks 104 g potatoes, the main dough takes them over
        // under the same name. The potatoes were missing from the list.
        let total = lines([
            column("Kartoffeln (gekocht)", [ingredient("Kartoffeln", 104)]),
            column("Hauptteig", [ingredient("Kartoffeln", 104),
                                 ingredient("Weizenmehl 1050", 213),
                                 ingredient("Salz", 12)])
        ])
        #expect(total.contains("104.0 g Kartoffeln"))
        #expect(total.contains("213.0 g Weizenmehl 1050"))
    }

    @Test("A whole component used in the main dough is not counted twice, water and salt never")
    func wholeComponentWaterAndSaltAreLeftOut() {
        let total = lines([
            column("Weizensauerteig", [ingredient("Weizenmehl 1050", 55),
                                       ingredient("Wasser", 27)]),
            column("Hauptteig", [wholeProduct("Gesamter Weizensauerteig"),
                                 ingredient("Weizenmehl 1050", 213),
                                 ingredient("Wasser", 280),
                                 ingredient("Salz", 12)])
        ])
        #expect(total == ["268.0 g Weizenmehl 1050"])
    }

    @Test("The same recipe read in English: total/whole components, water and salt stay out")
    func englishTranslation() {
        let total = lines([
            column("Scald", [ingredient("Seed mixture", 125), ingredient("Water 100 C", 125)]),
            column("Potatoes (cooked)", [ingredient("Potatoes", 104)]),
            column("Wheat sourdough", [ingredient("Wheat flour 1050", 55), ingredient("Water", 27)]),
            column("Main dough", [wholeProduct("Total scald"),
                                  wholeProduct("Whole potatoes (cooked)"),
                                  wholeProduct("Total wheat sourdough"),
                                  ingredient("Wheat flour 1050", 213),
                                  ingredient("Water", 280),
                                  ingredient("Salt", 12)])
        ])
        #expect(total == ["104.0 g Potatoes", "125.0 g Seed mixture", "268.0 g Wheat flour 1050"])
    }

    @Test("The same recipe read in French: tout/toutes les components, eau and sel stay out")
    func frenchTranslation() {
        let total = lines([
            column("Échaudage", [ingredient("Mélange de semences", 125), ingredient("Eau 100 C", 125)]),
            column("Pommes de terre (cuites)", [ingredient("Pommes de terre", 104)]),
            column("Levain de blé", [ingredient("Farine de blé 1050", 55), ingredient("Eau", 27)]),
            column("Pâte principale", [wholeProduct("Tout échaudage"),
                                       wholeProduct("Toutes les pommes de terre (cuites)"),
                                       wholeProduct("Total levain de blé"),
                                       ingredient("Farine de blé 1050", 213),
                                       ingredient("Eau", 280),
                                       ingredient("Sel", 12)])
        ])
        #expect(total == ["268.0 g Farine de blé 1050", "125.0 g Mélange de semences", "104.0 g Pommes de terre"])
    }

    // MARK: Complete list ("Gesamtzutaten vollständig")

    private var sourdoughBread: [ComponentColumn] {
        [
            column("Weizensauerteig", [ingredient("Weizenmehl 1050", 100),
                                       ingredient("Wasser", 100)]),
            column("Hauptteig", [wholeProduct("Gesamter Weizensauerteig"),
                                 ingredient("Weizenmehl 1050", 300),
                                 ingredient("Roggenmehl 1150", 100),
                                 ingredient("Wasser", 250),
                                 ingredient("Salz", 10),
                                 ingredient("Pfeffer", 2)])
        ]
    }

    @Test("The complete list keeps water and salt and still counts a whole component only once")
    func completeKeepsWaterAndSalt() {
        let total = TotalIngredientsList.totalIngredients(of: sourdoughBread, complete: true)
            .map { "\($0.weight) \($0.unit) \($0.name)" }
        #expect(total == ["2.0 g Pfeffer", "100.0 g Roggenmehl 1150", "10.0 g Salz",
                          "350.0 g Wasser", "400.0 g Weizenmehl 1050"])
    }

    @Test("The total ingredients are grouped like the shopping list, flour first")
    func groupedByShelf() {
        let complete = TotalIngredientsList.shelves(of: sourdoughBread, scale: 1, complete: true)
        #expect(complete.map(\.category) == [.flourAndGrain, .spicesAndHerbs, .other])
        #expect(complete[0].items.count == 2)
        #expect(complete[0].items[0].contains("Roggenmehl 1150"))
        #expect(complete[1].items.map { $0.contains("Pfeffer") || $0.contains("Salz") } == [true, true])
        #expect(complete[2].items.count == 1 && complete[2].items[0].contains("Wasser"))

        let plain = TotalIngredientsList.shelves(of: sourdoughBread, scale: 1)
        #expect(plain.map(\.category) == [.flourAndGrain, .spicesAndHerbs])
    }

    @Test("Without the setting the list is unchanged")
    func defaultLeavesWaterAndSaltOut() {
        let total = lines(sourdoughBread)
        #expect(total == ["2.0 g Pfeffer", "100.0 g Roggenmehl 1150", "400.0 g Weizenmehl 1050"])
        #expect(TotalIngredientsList.aggregatedLines(of: sourdoughBread, scale: 1).allSatisfy { !$0.contains("%") })
    }

    @Test("The complete lines show each weighed ingredient's share of the whole recipe's flour")
    func completeLinesCarryBakersPercentages() {
        let totals = TotalIngredientsList.totalIngredients(of: sourdoughBread, complete: true)
        #expect(TotalIngredientsList.flourWeight(of: totals) == 500)

        let lines = TotalIngredientsList.aggregatedLines(of: sourdoughBread, scale: 1, complete: true)
        #expect(lines.count == 5)
        #expect(lines[0].hasSuffix("Roggenmehl 1150 ·\u{00A0}20\u{00A0}%"))
        #expect(lines[1].hasSuffix("Weizenmehl 1050 ·\u{00A0}80\u{00A0}%"))
        #expect(lines[3].hasSuffix("Salz ·\u{00A0}2\u{00A0}%"))
        #expect(lines[4].hasSuffix("Wasser ·\u{00A0}70\u{00A0}%"))
    }

    @Test("The percentages do not change with the amount shown")
    func completePercentagesIgnoreScale() {
        let lines = TotalIngredientsList.aggregatedLines(of: sourdoughBread, scale: 2, complete: true)
        #expect(lines[4].hasSuffix("Wasser ·\u{00A0}70\u{00A0}%"))
    }

    @Test("A recipe without flour gets the complete list without percentages")
    func completeWithoutFlour() {
        let lines = TotalIngredientsList.aggregatedLines(
            of: [column("Füllung", [ingredient("Quark", 250), ingredient("Wasser", 50), ingredient("Salz", 2)])],
            scale: 1, complete: true)
        #expect(lines.count == 3)
        #expect(lines.allSatisfy { !$0.contains("%") })
    }

    @Test("The printed page follows the setting")
    func printDataCompleteTotals() {
        let recipe = RecipeExportData(
            name: "Brot", summary: "", prepTime: 0, totalWeight: 850, tags: [], rating: 0,
            recurrenceIntervalDays: 0,
            components: [RecipeExportComponent(name: "Teig", number: 1, ingredients: [
                RecipeExportIngredient(name: "Weizenmehl 550", number: 1, unit: "g", weight: 500, normWeight: 500, num: 0, denom: 0),
                RecipeExportIngredient(name: "Wasser", number: 2, unit: "g", weight: 350, normWeight: 350, num: 0, denom: 0)
            ])],
            instructions: [])
        let plain = RecipePrintData(data: recipe, scale: 1)
        #expect(plain.totalLines.count == 1)
        #expect(!plain.totalLinesHavePercentages)
        let page = RecipePrintData(data: recipe, scale: 1, completeTotals: true)
        #expect(page.totalLinesHavePercentages)
        let complete = page.totalLines
        #expect(complete.count == 2)
        #expect(complete[1].hasSuffix("Wasser ·\u{00A0}70\u{00A0}%"))
    }
}
