//
//  LeaveningSwapTests.swift
//  BakePlannerCoreTests
//
//  Sourdough in place of yeast and the other way round: the model tying
//  amount and time together, the draft the baker edits, and the recipe
//  the swap writes — flour and water kept, steps given the new time.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Swapping sourdough and yeast")
struct LeaveningSwapTests {

    private let yields = DoughComposition.StarterYields(sourdough: 200, lievitoMadre: 150)

    private func line(_ name: String, _ grams: Double) -> RecipeExportIngredient {
        RecipeExportIngredient(name: name, number: 0, unit: "g", weight: grams, normWeight: grams, num: 0, denom: 0)
    }

    private func step(_ number: Double, _ text: String, _ minutes: Int, bake: Bool = false) -> RecipeExportInstruction {
        RecipeExportInstruction(instruction: text, step: number, duration: minutes, startTime: 0, bakeFlag: bake)
    }

    private func recipe(_ components: [RecipeExportComponent], _ steps: [RecipeExportInstruction]) -> RecipeExportData {
        RecipeExportData(name: "Brot", summary: "", prepTime: 0, totalWeight: 0, tags: [], rating: 0,
                         recurrenceIntervalDays: 0, components: components, instructions: steps).recalculated()
    }

    private let proofSteps = [(1.0, "Teig kneten", 10), (2.0, "Stockgare 3 Stunden", 180),
                              (3.0, "Formen", 10), (4.0, "Stückgare 90 Minuten", 90)]

    /// A wheat dough with 100 g starter (TA 200) in the main dough.
    private var inlineStarter: RecipeExportData {
        recipe([RecipeExportComponent(name: "Hauptteig", number: 1, ingredients: [
            line("Weizenmehl 550", 500), line("Wasser", 300), line("Anstellgut", 100), line("Salz", 10),
        ])], proofSteps.map { step($0.0, $0.1, $0.2) })
    }

    /// A rye-wheat bread with a sourdough component the main dough takes.
    private var sourdoughComponent: RecipeExportData {
        recipe([
            RecipeExportComponent(name: "Sauerteig", number: 1, ingredients: [
                line("Roggenmehl 1150", 200), line("Wasser", 200), line("Anstellgut", 20),
            ]),
            RecipeExportComponent(name: "Hauptteig", number: 2, ingredients: [
                line("Sauerteig", 420), line("Weizenmehl 550", 300), line("Wasser", 150), line("Salz", 10),
            ]),
        ], [
            step(1, "Sauerteig ansetzen und 16 Stunden reifen lassen", 960),
            step(2, "Hauptteig kneten", 15),
            step(3, "Stockgare 60 Minuten", 60),
            step(4, "Formen", 10),
            step(5, "Stückgare 60 Minuten", 60),
            step(6, "Backen", 50, bake: true),
        ])
    }

    /// A wheat dough with 2 % fresh yeast.
    private var yeastDough: RecipeExportData {
        recipe([RecipeExportComponent(name: "Hauptteig", number: 1, ingredients: [
            line("Weizenmehl 550", 500), line("Wasser", 350), line("Frischhefe", 10), line("Salz", 10),
        ])], [step(1, "Hefe in Wasser auflösen und kneten", 15), step(2, "Stockgare 60 Minuten", 60),
              step(3, "Formen", 10), step(4, "Stückgare 45 Minuten", 45)])
    }

    private func grams(_ recipe: RecipeExportData, _ component: Int, _ name: String) -> Double? {
        recipe.components[component].ingredients.first { $0.name == name }?.weight
    }

    // MARK: - The model

    @Test("Twice the leavening shortens the proof by about 40 %, and share and rate are inverses")
    func model() {
        let one = LeaveningSwap.rate(.yeast, share: 1)
        let two = LeaveningSwap.rate(.yeast, share: 2)
        #expect(abs(one / two - 0.574) < 0.01)
        #expect(abs(1 / one - 180) < 1e-9)
        #expect(abs(1 / LeaveningSwap.rate(.sourdough, share: 20) - 300) < 1e-9)
        #expect(abs(LeaveningSwap.share(.sourdough, rate: LeaveningSwap.rate(.sourdough, share: 37)) - 37) < 1e-9)
        #expect(LeaveningSwap.rate(.yeast, share: 0) == 0)
    }

    // MARK: - What the recipe has

    @Test("A starter line and a sourdough component count as sourdough, dry yeast three times")
    func analysis() {
        let inline = LeaveningSwap.analyze(inlineStarter, yields: yields)
        #expect(inline.flour == 550)
        #expect(inline.sourdoughGrams == 100)
        #expect(inline.proofMinutes == 270)
        #expect(inline.directions == [.toYeast])

        let component = LeaveningSwap.analyze(sourdoughComponent, yields: yields)
        #expect(component.sourdoughGrams == 420)
        #expect(component.flour == 510)
        #expect(component.proofMinutes == 120)

        var hybrid = yeastDough
        hybrid.components[0].ingredients.append(line("Trockenhefe", 2))
        hybrid.components[0].ingredients.append(line("Anstellgut", 50))
        let both = LeaveningSwap.analyze(hybrid, yields: yields)
        #expect(both.freshYeastGrams == 16)
        #expect(both.directions == [.toYeast, .toSourdough])
    }

    // MARK: - The draft

    @Test("The suggestion keeps the recipe's time; changing the amount changes the time and back")
    func draft() throws {
        let analysis = LeaveningSwap.analyze(inlineStarter, yields: yields)
        var draft = try #require(LeaveningSwap.Draft(analysis, direction: .toYeast))
        #expect(draft.minutes == 270)
        #expect(draft.grams == 2.6)

        // Twice the yeast: the time drops to about 57 %.
        draft.setGrams(5.3)
        #expect((150...160).contains(draft.minutes))
        draft.setMinutes(draft.minutes)
        #expect(abs(draft.grams - 5.3) <= 0.2)

        // Dry yeast: a third of the amount, the same time.
        let time = draft.minutes
        draft.setYeastKind(.dry)
        #expect(draft.minutes == time)
        #expect(abs(draft.grams - 5.3 / 3) <= 0.1)
    }

    @Test("A time out of reach stops the amount at its bound and shows the time that bound gives")
    func bounds() throws {
        let analysis = LeaveningSwap.analyze(inlineStarter, yields: yields)
        var draft = try #require(LeaveningSwap.Draft(analysis, direction: .toYeast))
        draft.setMinutes(30)
        #expect(draft.grams == LeaveningSwap.roundedGrams(draft.gramsRange.upperBound, direction: .toYeast))
        #expect(draft.minutes > 30)
        draft.setGrams(0)
        #expect(draft.grams == LeaveningSwap.roundedGrams(draft.gramsRange.lowerBound, direction: .toYeast))
        #expect(draft.minutes <= LeaveningSwap.minutesRange.upperBound)
    }

    @Test("Without the leavening to swap there is no draft")
    func noDraft() {
        let analysis = LeaveningSwap.analyze(yeastDough, yields: yields)
        #expect(LeaveningSwap.Draft(analysis, direction: .toYeast) == nil)
        #expect(LeaveningSwap.Draft(analysis, direction: .toSourdough) != nil)
    }

    // MARK: - Applying

    @Test("Yeast for a starter line: its flour and water go into the dough")
    func inlineToYeast() throws {
        let analysis = LeaveningSwap.analyze(inlineStarter, yields: yields)
        let draft = try #require(LeaveningSwap.Draft(analysis, direction: .toYeast))
        let applied = try #require(LeaveningSwap.apply(draft, to: inlineStarter, yields: yields))
        let dough = applied.recipe
        #expect(dough.components.count == 1)
        #expect(grams(dough, 0, "Weizenmehl 550") == 550)
        #expect(grams(dough, 0, "Wasser") == 350)
        #expect(grams(dough, 0, "Frischhefe") == 2.6)
        #expect(grams(dough, 0, "Anstellgut") == nil)
        #expect(dough.instructions.map(\.duration) == [10, 180, 10, 90])
        #expect(applied.variantNote == "Hefe statt Sauerteig")
        #expect(applied.hints.isEmpty)
        #expect(dough.name.hasPrefix("Brot – Hefe ("))
    }

    @Test("Yeast for a sourdough component: the component goes into the main dough, its ripening step goes")
    func componentToYeast() throws {
        let analysis = LeaveningSwap.analyze(sourdoughComponent, yields: yields)
        var draft = try #require(LeaveningSwap.Draft(analysis, direction: .toYeast))
        draft.setMinutes(90)
        let applied = try #require(LeaveningSwap.apply(draft, to: sourdoughComponent, yields: yields))
        let dough = applied.recipe
        #expect(dough.components.map(\.name) == ["Hauptteig"])
        #expect(dough.components[0].number == 1)
        #expect(grams(dough, 0, "Roggenmehl 1150") == 200)
        // The starter's flour joins the main flour, its water the water.
        #expect(grams(dough, 0, "Weizenmehl 550") == 310)
        #expect(grams(dough, 0, "Wasser") == 360)
        #expect(grams(dough, 0, "Sauerteig") == nil)
        #expect(dough.instructions.map(\.step) == [1, 2, 3, 4, 5])
        #expect(applied.removedSteps == 1)
        // Bulk and final proof share the 90 minutes as they shared 120.
        #expect(dough.instructions.map(\.duration) == [15, 45, 10, 45, 50])
        #expect(applied.hints.contains(.ryeNeedsAcid))
    }

    @Test("Sourdough for yeast: the starter brings flour and water, the dough gives them up")
    func yeastToSourdough() throws {
        let analysis = LeaveningSwap.analyze(yeastDough, yields: yields)
        let draft = try #require(LeaveningSwap.Draft(analysis, direction: .toSourdough))
        #expect(draft.minutes == 105)
        let applied = try #require(LeaveningSwap.apply(draft, to: yeastDough, starterYield: 200, yields: yields))
        let dough = applied.recipe
        let starter = try #require(grams(dough, 0, "Anstellgut TA 200"))
        #expect(starter == draft.grams)
        #expect(grams(dough, 0, "Frischhefe") == nil)
        let flour = try #require(grams(dough, 0, "Weizenmehl 550"))
        let water = try #require(grams(dough, 0, "Wasser"))
        // All flour and water of the dough stay as they were, to the gram.
        #expect(abs(flour + starter / 2 - 500) <= 1)
        #expect(abs(water + starter / 2 - 350) <= 1)
        #expect(applied.variantNote == "Sauerteig statt Hefe")
        #expect(applied.hints.contains(.starterMustBeRipe))
        #expect(applied.hints.contains(.stepTexts))
    }

    @Test("A dough with too little water for the starter's water says how much is missing")
    func waterShortfall() throws {
        var dry = yeastDough
        dry.components[0].ingredients[1].weight = 50
        dry.components[0].ingredients[1].normWeight = 50
        let analysis = LeaveningSwap.analyze(dry, yields: yields)
        var draft = try #require(LeaveningSwap.Draft(analysis, direction: .toSourdough))
        draft.setGrams(200)
        let applied = try #require(LeaveningSwap.apply(draft, to: dry, starterYield: 200, yields: yields))
        #expect(applied.waterShortfall == 50)
        #expect(applied.hints.contains(.waterShortfall))
        #expect(grams(applied.recipe, 0, "Wasser") == nil)
    }

    @Test("The recipe's leavening and the new amount read as the sheet shows them")
    func texts() throws {
        let analysis = LeaveningSwap.analyze(sourdoughComponent, yields: yields)
        #expect(LeaveningSwap.recipeLines(analysis) == ["Sauerteig: 420 g (82 % vom Mehl)", "Stock- und Stückgare: 2 h"])
        #expect(LeaveningSwap.percentText(0.48) == "0,5 %")
        #expect(LeaveningSwap.gramsText(2.6, direction: .toYeast) == "2,6 g")
        let draft = try #require(LeaveningSwap.Draft(LeaveningSwap.analyze(yeastDough, yields: yields), direction: .toSourdough))
        #expect(LeaveningSwap.leaveningName(draft, starterYield: 200) == "Anstellgut TA 200")
        #expect(LeaveningSwap.Hint.allCases.allSatisfy { !$0.text().isEmpty })
    }
}
