//
//  IngredientMentionsTests.swift
//  BakePlannerCoreTests
//
//  Which ingredients a step names, where a single component's ingredients
//  appear in the bake mode, and the grams shown next to other units.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Ingredients a step names, and grams next to other units")
struct IngredientMentionsTests {

    // MARK: - Naming

    @Test("A step names an ingredient by its plural, inside a compound, or by the first word before the comma")
    func mentions() {
        #expect(IngredientMentions.mentions("Ei(er)", in: "nacheinander einzeln die Eier unterrühren"))
        #expect(IngredientMentions.mentions("Käse (Greyerzer oder Bergkäse), gewürfelt", in: "dann den Käse"))
        #expect(IngredientMentions.mentions("Schinken oder Rauchfleisch, fein gewürfelt", in: "den Schinken unterrühren"))
        #expect(IngredientMentions.mentions("süße Sahne", in: "und die Sahne unterrühren"))
        #expect(IngredientMentions.mentions("Weizenmehl 550", in: "Mehl zugeben"))
        #expect(IngredientMentions.mentions("Salz", in: "mit Meersalz bestreuen"))
        #expect(IngredientMentions.mentions("Zwiebel", in: "Zwiebeln hacken"))

        // "ein", "eine" and "einzeln" are not eggs; filler words name nothing.
        #expect(!IngredientMentions.mentions("Ei(er)", in: "In eine Schüssel umfüllen, ein wenig einzeln"))
        #expect(!IngredientMentions.mentions("Schinken oder Rauchfleisch, fein gewürfelt", in: "fein hacken oder reiben"))
        #expect(!IngredientMentions.mentions("Salz", in: "salzig abschmecken"))
    }

    // MARK: - One component

    /// Gougères as imported: one component, the ingredients spread over two
    /// working steps, then shaping and the oven.
    private let gougeres = RecipeExportData(
        name: "Gougères", summary: "", prepTime: 60, totalWeight: 0, tags: [], rating: 0, recurrenceIntervalDays: 0,
        components: [RecipeExportComponent(name: "Brandteig", number: 1, ingredients: [
            RecipeExportIngredient(name: "Milch", number: 1, unit: "l", weight: 0.5, normWeight: 500, num: 0, denom: 0),
            RecipeExportIngredient(name: "Salz", number: 2, unit: "TL", weight: 2, normWeight: 10, num: 0, denom: 0),
            RecipeExportIngredient(name: "Pfeffer", number: 3, unit: "", weight: 0, normWeight: 0, num: 0, denom: 0),
            RecipeExportIngredient(name: "Butter", number: 4, unit: "g", weight: 120, normWeight: 120, num: 0, denom: 0),
            RecipeExportIngredient(name: "Mehl", number: 5, unit: "g", weight: 250, normWeight: 250, num: 0, denom: 0),
            RecipeExportIngredient(name: "Ei(er)", number: 6, unit: "", weight: 6, normWeight: 6, num: 0, denom: 0),
            RecipeExportIngredient(name: "Käse (Greyerzer oder Bergkäse), gewürfelt", number: 7, unit: "g",
                                   weight: 125, normWeight: 125, num: 0, denom: 0),
            RecipeExportIngredient(name: "süße Sahne", number: 8, unit: "EL", weight: 2, normWeight: 30, num: 0, denom: 0),
            RecipeExportIngredient(name: "Muskat", number: 9, unit: "", weight: 0, normWeight: 0, num: 0, denom: 0)
        ])],
        instructions: [
            RecipeExportInstruction(instruction: "Milch, Salz, Pfeffer und Butter zum Kochen bringen, vom Herd nehmen, "
                                    + "Mehl zugeben und zu einem Kloß abbrennen.",
                                    step: 1, duration: 10, startTime: 0, bakeFlag: false),
            RecipeExportInstruction(instruction: "In eine Schüssel umfüllen und nacheinander einzeln die Eier, "
                                    + "dann den Käse und die Sahne unterrühren.",
                                    step: 2, duration: 10, startTime: 10, bakeFlag: false),
            RecipeExportInstruction(instruction: "Blech mit Backpapier auslegen und mit 2 Teelöffeln kleine Häufchen setzen.",
                                    step: 3, duration: 10, startTime: 20, bakeFlag: false),
            RecipeExportInstruction(instruction: "Bei 160 °C Umluft 25 Minuten backen.",
                                    step: 4, duration: 25, startTime: 30, bakeFlag: true)
        ])

    private func names(at step: Double) -> [String]? {
        ScheduledStepComponent.column(for: gougeres, step: step, instructionText: "")?.ingredients.map(\.name)
    }

    @Test("Each step of a single-component recipe shows the ingredients it names; unnamed ones stay at the first")
    func singleComponentByMention() {
        // Muskat is in no step and stays with the mixing.
        #expect(names(at: 1) == ["Milch", "Salz", "Pfeffer", "Butter", "Mehl", "Muskat"])
        #expect(names(at: 2) == ["Ei(er)", "Käse (Greyerzer oder Bergkäse), gewürfelt", "süße Sahne"])
        #expect(names(at: 3) == nil)
        #expect(names(at: 4) == nil)
        #expect(ScheduledStepComponent.column(for: gougeres, step: 2, instructionText: "")?.name == "Brandteig")
    }

    @Test("When the first working step names no ingredient, the whole list stays there")
    func singleComponentWithoutMention() {
        var bread = gougeres
        bread.instructions[0].instruction = "Alle Zutaten verkneten"
        bread.instructions[1].instruction = "Teig mit Mehl bestäuben und gehen lassen"
        #expect(names(in: bread, at: 1)?.count == bread.components[0].ingredients.count)
        #expect(names(in: bread, at: 2) == nil)
    }

    private func names(in recipe: RecipeExportData, at step: Double) -> [String]? {
        ScheduledStepComponent.column(for: recipe, step: step, instructionText: "")?.ingredients.map(\.name)
    }

    // MARK: - Grams

    /// The app's units; the package's tests have no app bundle to read them from.
    private let units = DataService.unitSets(from: Data(BundledUnitSetsData.json.utf8))

    private func grams(_ unit: String, _ name: String, weight: Double = 0, num: Int = 0, denom: Int = 0,
                       scale: Double = 1) -> String? {
        Rational.gramsHint(unit: unit, name: name, weight: weight, num: num, denom: denom, scale: scale, unitSets: units)
    }

    @Test("Units other than g, kg and ml show their grams; metric weights, ml, pieces and unknown units do not")
    func gramsHint() {
        #expect(grams("TL", "Salz", weight: 2, num: 0, denom: 0, scale: 1) == "≈ 10 g")
        // Volumes of flour weigh less than water.
        #expect(grams("l", "Weizenmehl", weight: 0.5, num: 0, denom: 0, scale: 1) == "≈ 330 g")
        // Scaled with the plan, fractions too.
        #expect(grams("EL", "Zucker", weight: 0, num: 1, denom: 2, scale: 2) == "≈ 15 g")

        #expect(grams("g", "Mehl", weight: 500, num: 0, denom: 0, scale: 1) == nil)
        #expect(grams("kg", "Mehl", weight: 1, num: 0, denom: 0, scale: 1) == nil)
        #expect(grams("ml", "Wasser", weight: 300, num: 0, denom: 0, scale: 1) == nil)
        #expect(grams("", "Eier", weight: 6, num: 0, denom: 0, scale: 1) == nil)
        #expect(grams("St", "Brötchen", weight: 4, num: 0, denom: 0, scale: 1) == nil)
        #expect(grams("Würfel", "Hefe", weight: 0, num: 1, denom: 2, scale: 1) == nil)
    }

    @Test("The line puts the grams in brackets after the unit")
    func portionWithGrams() {
        // The unit itself follows the app's language ("TL", "tsp", "c. à c.").
        let salt = Rational.portionWithGrams(unit: "TL", name: "Salz", weight: 2, num: 0, denom: 0, scale: 1, unitSets: units)
        #expect(salt.hasPrefix("2 ") && salt.hasSuffix(" (≈ 10 g) "))
        #expect(Rational.portionWithGrams(unit: "g", name: "Mehl", weight: 500, num: 0, denom: 0, scale: 1,
                                          unitSets: units) == "500 g ")
        #expect(Rational.portionWithGrams(unit: "", name: "Pfeffer", weight: 0, num: 0, denom: 0, scale: 1,
                                          unitSets: units) == "")
    }
}
