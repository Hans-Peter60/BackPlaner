//
//  FlourMealTests.swift
//  BakePlannerCoreTests
//
//  Meal (Schrot) in the flour substitution: medium and coarse meal of
//  wheat, spelt, rye, emmer and einkorn — offered, recognised on a recipe
//  line, written back as an ingredient, with water and soaking advice.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Flour substitution: meal, medium and coarse")
struct FlourMealTests {

    typealias Flour = FlourSubstitution.Flour
    typealias Grain = FlourSubstitution.Grain
    typealias Milling = FlourSubstitution.Milling

    private func flour(_ grain: Grain, _ milling: Milling) -> Flour {
        FlourSubstitution.flours(of: grain).first { $0.milling == milling }!
    }

    private static let mealGrains: [Grain] = [.wheat, .spelt, .rye, .emmer, .einkorn]

    // MARK: Catalogue

    @Test("Wheat, spelt, rye, emmer and einkorn come as medium and coarse meal; durum does not",
          arguments: Grain.allCases)
    func offered(grain: Grain) {
        let millings = FlourSubstitution.flours(of: grain).map(\.milling)
        let expected = Self.mealGrains.contains(grain)
        #expect(millings.contains(.mediumMeal) == expected)
        #expect(millings.contains(.coarseMeal) == expected)
        #expect((grain.mealWord != nil) == expected)
    }

    @Test("Meal is listed after the grain's flours, medium before coarse", arguments: mealGrains)
    func listedLast(grain: Grain) {
        let millings = FlourSubstitution.flours(of: grain).map(\.milling)
        #expect(Array(millings.suffix(2)) == [.mediumMeal, .coarseMeal])
    }

    @Test("Every catalogue flour has its own id, meal included")
    func uniqueIDs() {
        let ids = FlourSubstitution.catalog.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test("Meal is wholegrain: the whole kernel, only cracked", arguments: mealGrains)
    func wholeGrain(grain: Grain) {
        #expect(flour(grain, .mediumMeal).isWholeGrain)
        #expect(flour(grain, .coarseMeal).isWholeGrain)
    }

    // MARK: Names

    @Test("The ingredient line names grain and grade", arguments: [
        (Grain.wheat,   Milling.mediumMeal, "Weizenschrot, mittel"),
        (Grain.wheat,   Milling.coarseMeal, "Weizenschrot, grob"),
        (Grain.spelt,   Milling.mediumMeal, "Dinkelschrot, mittel"),
        (Grain.rye,     Milling.coarseMeal, "Roggenschrot, grob"),
        (Grain.emmer,   Milling.mediumMeal, "Emmerschrot, mittel"),
        (Grain.einkorn, Milling.coarseMeal, "Einkornschrot, grob"),
    ])
    func ingredientName(grain: Grain, milling: Milling, name: String) {
        #expect(flour(grain, milling).ingredientName == name)
        #expect(flour(grain, milling).title == name)
    }

    @Test("A meal line written into a recipe counts as flour and is read back as the same meal",
          arguments: mealGrains)
    func roundTrip(grain: Grain) throws {
        for milling in [Milling.mediumMeal, .coarseMeal] {
            let name = flour(grain, milling).ingredientName
            #expect(DoughComposition.isFlour(name), "\(name)")
            let found = try #require(FlourSubstitution.recognize(name))
            #expect(found.grain == grain)
            #expect(found.milling == milling)
        }
    }

    // MARK: Recognition

    @Test("Meal is read off the ingredient line, coarse when it says so, else medium", arguments: [
        ("Roggenschrot",                 Grain.rye,     Milling.mediumMeal),
        ("Roggenschrot grob",            Grain.rye,     Milling.coarseMeal),
        ("grobes Roggenschrot",          Grain.rye,     Milling.coarseMeal),
        ("Roggenschrot, mittel",         Grain.rye,     Milling.mediumMeal),
        ("Roggenschrot fein",            Grain.rye,     Milling.mediumMeal),
        ("Roggenvollkornschrot",         Grain.rye,     Milling.mediumMeal),
        ("Roggenmehlschrot",             Grain.rye,     Milling.mediumMeal),
        ("Weizenschrot",                 Grain.wheat,   Milling.mediumMeal),
        ("Weizenvollkornschrot grob",    Grain.wheat,   Milling.coarseMeal),
        ("Dinkelschrot",                 Grain.spelt,   Milling.mediumMeal),
        ("Dinkelschrot grob",            Grain.spelt,   Milling.coarseMeal),
        ("Emmerschrot",                  Grain.emmer,   Milling.mediumMeal),
        ("Einkornschrot grob",           Grain.einkorn, Milling.coarseMeal),
        ("Rye meal, coarse",             Grain.rye,     Milling.coarseMeal),
        ("Spelt meal",                   Grain.spelt,   Milling.mediumMeal),
        ("Seigle concassé, gros",        Grain.rye,     Milling.coarseMeal),
        ("Petit épeautre concassé",      Grain.einkorn, Milling.mediumMeal),
        ("Épeautre concassé",            Grain.spelt,   Milling.mediumMeal),
    ])
    func recognizesMeal(line: String, grain: Grain, milling: Milling) throws {
        let found = try #require(FlourSubstitution.recognize(line))
        #expect(found.grain == grain)
        #expect(found.milling == milling)
    }

    @Test("Wholemeal flour stays wholegrain flour, not meal", arguments: [
        "Wholemeal flour", "Whole meal rye flour", "Weizenvollkornmehl", "Roggenvollkornmehl",
    ])
    func wholemealIsFlour(line: String) throws {
        let found = try #require(FlourSubstitution.recognize(line))
        #expect(found.milling == .wholeGrain)
    }

    @Test("Durum meal has no meal in the catalogue and lands on durum wholegrain")
    func durumMeal() throws {
        let found = try #require(FlourSubstitution.recognize("Hartweizenschrot"))
        #expect(found.grain == .durum)
        #expect(found.milling == .wholeGrain)
    }

    @Test("A type number never lands on meal", arguments: ["Roggenmehl 1740", "Weizenmehl 1600", "Dinkelmehl 1050"])
    func typeNotMeal(line: String) throws {
        let found = try #require(FlourSubstitution.recognize(line))
        #expect(!found.milling.isMeal)
    }

    @Test("Seeds and crushed nuts are no meal", arguments: [
        "Leinsamenschrot", "Leinschrot", "Sojaschrot", "Noisettes concassées", "Cracked pepper",
    ])
    func notFlour(line: String) {
        #expect(FlourSubstitution.recognize(line) == nil)
    }

    // MARK: Water and hints

    @Test("Meal binds what the grain's wholegrain flour binds", arguments: mealGrains)
    func water(grain: Grain) {
        let wholeGrain = flour(grain, .wholeGrain)
        #expect(flour(grain, .mediumMeal).extraWater == wholeGrain.extraWater)
        #expect(flour(grain, .coarseMeal).extraWater == wholeGrain.extraWater)
        #expect(FlourSubstitution.waterDelta(grams: 500, from: wholeGrain, to: flour(grain, .coarseMeal)) == 0)
    }

    @Test("Roggenschrot instead of Roggenmehl 1150 takes 8 % more water")
    func ryeWater() {
        let delta = FlourSubstitution.waterDelta(grams: 500, from: flour(.rye, .type(1150)), to: flour(.rye, .mediumMeal))
        #expect(abs(delta - 40) < 0.001)
    }

    @Test("Coarse meal asks for an overnight soak or a scald instead of the wholegrain advice")
    func coarseHint() {
        let hints = FlourSubstitution.hints(from: flour(.rye, .type(1150)), to: flour(.rye, .coarseMeal), ryeShareAfter: 0.4)
        #expect(hints.contains(.coarseMealSoak))
        #expect(!hints.contains(.wholeGrainSoak))
        #expect(hints.contains(.addWaterGradually))
    }

    @Test("Medium meal brings the wholegrain soaking advice")
    func mediumHint() {
        let hints = FlourSubstitution.hints(from: flour(.wheat, .type(550)), to: flour(.wheat, .mediumMeal), ryeShareAfter: 0)
        #expect(hints.contains(.wholeGrainSoak))
        #expect(!hints.contains(.coarseMealSoak))
    }

    @Test("Medium to coarse meal still asks for the longer soak; coarse to coarse asks for nothing")
    func betweenMeals() {
        // Emmer: no rule of its own within the grain (spelt and rye add theirs).
        let medium = flour(.emmer, .mediumMeal)
        let coarse = flour(.emmer, .coarseMeal)
        #expect(FlourSubstitution.hints(from: medium, to: coarse, ryeShareAfter: nil) == [.coarseMealSoak])
        #expect(FlourSubstitution.hints(from: coarse, to: coarse, ryeShareAfter: nil).isEmpty)
        // Coarse back to medium: both wholegrain, nothing new to say.
        #expect(FlourSubstitution.hints(from: coarse, to: medium, ryeShareAfter: nil).isEmpty)
    }

    // MARK: Applying to a recipe

    @Test("Swapping Roggenmehl 1150 for coarse rye meal renames the line and adds the water")
    func apply() throws {
        let recipe = RecipeExportData(
            name: "Roggenbrot", summary: "", urlLink: nil, prepTime: 0, totalWeight: 920,
            tags: [], rating: 0, recurrenceIntervalDays: 0, image: nil,
            components: [
                RecipeExportComponent(name: "Hauptteig", number: 0, ingredients: [
                    RecipeExportIngredient(name: "Roggenmehl 1150", number: 0, unit: "g", weight: 500, normWeight: 500, num: 0, denom: 0),
                    RecipeExportIngredient(name: "Wasser", number: 1, unit: "g", weight: 410, normWeight: 410, num: 0, denom: 0),
                    RecipeExportIngredient(name: "Salz", number: 2, unit: "g", weight: 10, normWeight: 10, num: 0, denom: 0),
                ])
            ],
            instructions: [])
        let applied = try #require(FlourSubstitution.apply(to: recipe, componentIndex: 0, ingredientIndex: 0,
                                                           target: flour(.rye, .coarseMeal)))
        #expect(applied.recipe.components[0].ingredients[0].name == "Roggenschrot, grob")
        #expect(applied.waterDelta == 40)
        #expect(applied.recipe.components[0].ingredients[1].weight == 450)
        #expect(applied.recipe.totalWeight == 960)
    }

    @Test("A recipe with rye meal counts as mostly wholegrain")
    func facets() {
        let recipe = RecipeExportData(
            name: "Schrotbrot", summary: "", urlLink: nil, prepTime: 0, totalWeight: 0,
            tags: [], rating: 0, recurrenceIntervalDays: 0, image: nil,
            components: [
                RecipeExportComponent(name: "Quellstück", number: 0, ingredients: [
                    RecipeExportIngredient(name: "Roggenschrot grob", number: 0, unit: "g", weight: 300, normWeight: 300, num: 0, denom: 0),
                ]),
                RecipeExportComponent(name: "Hauptteig", number: 1, ingredients: [
                    RecipeExportIngredient(name: "Roggenmehl 1150", number: 0, unit: "g", weight: 200, normWeight: 200, num: 0, denom: 0),
                ]),
            ],
            instructions: [])
        #expect(RecipeFacets.compute(recipe).wholeGrainShare == 0.6)
    }
}
