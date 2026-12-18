//
//  KitchenNutritionTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner's nutrition estimate")
struct KitchenNutritionTests {

    private func ingredient(_ name: String, _ amount: Double?, _ unit: String = "", note: String = "") -> KitchenIngredient {
        KitchenIngredient(id: name + unit, name: name, amount: amount, unit: unit, component: "", note: note)
    }

    private func matched(_ name: String) -> String? { KitchenNutrition.food(matching: name)?.id }

    @Test("Every line of the table is read, ids are unique, names exist in all three languages")
    func tableIsComplete() {
        let lines = KitchenFoodTable.table.split(separator: "\n").count
        #expect(KitchenFoodTable.foods.count == lines)
        #expect(Set(KitchenFoodTable.foods.map(\.id)).count == lines)
        for food in KitchenFoodTable.foods {
            #expect(!food.germanNames.isEmpty && !food.englishNames.isEmpty && !food.frenchNames.isEmpty, "\(food.id)")
            // Energy from the macronutrients stays near the stated kcal
            // (fibre, alcohol and rounding aside).
            let fromMacros = food.per100g.protein * 4 + food.per100g.fat * 9 + food.per100g.carbohydrates * 4
            if !["spirits", "wine", "fortified_wine", "beer"].contains(food.id) {
                #expect(abs(fromMacros - food.per100g.kcal) <= max(25, food.per100g.kcal * 0.2), "\(food.id): \(fromMacros) vs \(food.per100g.kcal)")
            }
        }
    }

    @Test("Names match whole, by a run of their words, by the end of a compound and without plural endings")
    func matching() {
        #expect(matched("Zwiebel") == "onion")
        #expect(matched("Zwiebeln") == "onion")
        #expect(matched("Rote Zwiebel") == "onion")
        #expect(matched("Hähnchenbrust mit Haut") == "chicken_breast")
        #expect(matched("Olivenöl extra vergine") == "oil")
        #expect(matched("Rapsöl") == "oil")
        #expect(matched("Kürbiskernöl") == "oil")
        #expect(matched("Wildlachs") == "salmon")
        #expect(matched("Crème fraîche") == "creme_fraiche")
        #expect(matched("crème liquide") == "cream")
        #expect(matched("Weizenmehl Type 550") == "flour")
        #expect(matched("Butter (zimmerwarm)") == "butter")
        #expect(matched("Kokosmilch") == "coconut_milk")
        #expect(matched("Milch") == "milk")
        #expect(matched("onions") == "onion")
        #expect(matched("tomatoes") == "tomato")
        #expect(matched("huile d'olive") == "oil")
        #expect(matched("gousses d'ail") == "garlic")
        #expect(matched("Œufs") == "egg")
        #expect(matched("Rinderhackfleisch") == "ground_beef")
        #expect(matched("Gemüsebrühe") == "broth")
        #expect(matched("Kichererbsen") == "chickpeas")
        #expect(matched("Petersilie und Schnittlauch") == "herbs")
        #expect(matched("Stückige Tomaten") == "canned_tomato")
        #expect(matched("Spaghetti") == "pasta")
    }

    @Test("What the table does not know stays unknown rather than guessed from two letters")
    func noWildGuesses() {
        #expect(matched("Brei") == nil)
        #expect(matched("Xanthan") == nil)
        #expect(matched("") == nil)
    }

    @Test("Units turn into grams: weight, volume by density, pieces by the food's weight")
    func units() throws {
        let oil = try #require(KitchenFoodTable.food(id: "oil"))
        let onion = try #require(KitchenFoodTable.food(id: "onion"))
        let garlic = try #require(KitchenFoodTable.food(id: "garlic"))
        let herbs = try #require(KitchenFoodTable.food(id: "herbs"))
        #expect(KitchenNutrition.grams(amount: 250, unit: "g", food: onion) == 250)
        #expect(KitchenNutrition.grams(amount: 1.5, unit: "kg", food: onion) == 1500)
        #expect(abs((KitchenNutrition.grams(amount: 2, unit: "EL", food: oil) ?? 0) - 27.6) < 0.01)
        #expect(abs((KitchenNutrition.grams(amount: 1, unit: "TL", food: oil) ?? 0) - 4.6) < 0.01)
        #expect(abs((KitchenNutrition.grams(amount: 100, unit: "ml", food: oil) ?? 0) - 92) < 0.01)
        #expect(KitchenNutrition.grams(amount: 2, unit: "", food: onion) == 180)
        #expect(KitchenNutrition.grams(amount: 2, unit: "Stück", food: onion) == 180)
        #expect(KitchenNutrition.grams(amount: 3, unit: "Zehen", food: garlic) == 12)
        #expect(KitchenNutrition.grams(amount: 1, unit: "Bund", food: herbs) == 30)
        #expect(KitchenNutrition.grams(amount: 1, unit: "tbsp", food: oil) == KitchenNutrition.grams(amount: 1, unit: "EL", food: oil))
        #expect(KitchenNutrition.grams(amount: 1, unit: "c. à s.", food: oil) == KitchenNutrition.grams(amount: 1, unit: "EL", food: oil))
        #expect(KitchenNutrition.grams(amount: 1, unit: "EL gehäuft", food: oil) == KitchenNutrition.grams(amount: 1, unit: "EL", food: oil))
        // A unit nobody can weigh for this food.
        #expect(KitchenNutrition.grams(amount: 1, unit: "Packung", food: onion) == nil)
        #expect(KitchenNutrition.grams(amount: 1, unit: "Schwupps", food: onion) == nil)
    }

    @Test("A big onion weighs more than a small one")
    func sizes() {
        let big = KitchenNutrition.line(for: ingredient("Große Zwiebel", 1))
        let normal = KitchenNutrition.line(for: ingredient("Zwiebel", 1))
        let small = KitchenNutrition.line(for: ingredient("Zwiebel", 1, "kleine"))
        #expect((big.grams ?? 0) > (normal.grams ?? 0))
        #expect((small.grams ?? 0) < (normal.grams ?? 0))
        // Grams are grams, whatever the name says.
        #expect(KitchenNutrition.line(for: ingredient("Kleine Kartoffeln", 600, "g")).grams == 600)
    }

    @Test("Lines say why they are not counted")
    func statuses() {
        #expect(KitchenNutrition.line(for: ingredient("Salz", nil)).status == .noAmount)
        #expect(KitchenNutrition.line(for: ingredient("Öl", nil, note: "zum Braten")).status == .noAmount)
        #expect(KitchenNutrition.line(for: ingredient("Xanthan", 2, "g")).status == .unknownFood)
        #expect(KitchenNutrition.line(for: ingredient("Zwiebel", 1, "Packung")).status == .unknownUnit)
        // Salt in a unit without grams is still nothing.
        #expect(KitchenNutrition.line(for: ingredient("Salz", 1, "Schwupps")).status == .counted)
        let oil = KitchenNutrition.line(for: ingredient("Olivenöl", 2, "EL"))
        #expect(oil.status == .counted)
        #expect(abs(oil.values.kcal - 244) < 1)
        #expect(abs(oil.values.fat - 27.6) < 0.01)
    }

    @Test("Oil for deep-frying counts with what the food takes up, about a tenth")
    func fryingOil() {
        let frying = KitchenNutrition.line(for: ingredient("Öl", 1, "l", note: "zum Frittieren"))
        let dressing = KitchenNutrition.line(for: ingredient("Öl", 1, "l"))
        #expect(frying.isFryingFat)
        #expect(!dressing.isFryingFat)
        #expect(abs(frying.values.kcal - dressing.values.kcal * KitchenNutrition.fryingShare) < 0.01)
        #expect(KitchenNutrition.line(for: ingredient("Frittieröl", 500, "ml")).isFryingFat)
        #expect(KitchenNutrition.line(for: ingredient("huile pour la friture", 1, "l")).isFryingFat)
    }

    @Test("The cook's assignment wins over the match, and may leave an ingredient out")
    func assignments() {
        let shallotKey = KitchenNutrition.key("Perlzwiebeln")
        let unknown = KitchenNutrition.line(for: ingredient("Xanthan", 2, "g"))
        #expect(unknown.status == .unknownFood)
        let assigned = KitchenNutrition.line(for: ingredient("Xanthan", 2, "g"), assignments: [unknown.key: "starch"])
        #expect(assigned.status == .counted)
        #expect(assigned.isAssigned)
        #expect(assigned.food?.id == "starch")
        let fryingOil = KitchenNutrition.line(for: ingredient("Öl", 1, "l"), assignments: [KitchenNutrition.key("Öl"): KitchenNutrition.notCountedID])
        #expect(fryingOil.status == .notCounted)
        #expect(fryingOil.values == .zero)
        // Keys ignore case, accents and temperatures.
        #expect(KitchenNutrition.key("Perlzwiebeln") == shallotKey)
        #expect(KitchenNutrition.key("Butter (zimmerwarm)") == KitchenNutrition.key("butter"))
        #expect(KitchenNutrition.key("Crème Fraîche") == "creme fraiche")
        let text = KitchenNutritionAssignments.encode([unknown.key: "starch"])
        #expect(KitchenNutritionAssignments.decode(text) == [unknown.key: "starch"])
        #expect(KitchenNutritionAssignments.decode("kaputt") == [:])
        #expect(KitchenNutritionAssignments.decode(nil) == [:])
    }

    @Test("Every measured ingredient of the sample dishes is counted, with plausible totals")
    func sampleDishes() {
        for dish in KitchenSampleDishes.all {
            let estimate = KitchenNutrition.estimate(dish)
            #expect(estimate.unresolved.isEmpty, "\(dish.name): \(estimate.unresolved.map(\.ingredient.name))")
            #expect(estimate.countedCount == estimate.measuredCount)
            #expect(estimate.hasValue)
        }
        // Spaghetti with tomato sauce, parmesan and salad, for two or three:
        // 250 g pasta ≈ 890 kcal, 5 tbsp olive oil ≈ 610, 40 g parmesan ≈ 160 …
        let spaghetti = KitchenNutrition.estimate(KitchenSampleDishes.all[0])
        #expect(spaghetti.total.kcal > 1700 && spaghetti.total.kcal < 2000, "\(spaghetti.total.kcal)")
        #expect(spaghetti.withoutAmount.count == 3)
        #expect(spaghetti.withoutAmountNames == ["Salz", "Schwarzer Pfeffer"])
    }

    @Test("Per portion from the recipe's servings; scaling the dish scales the total")
    func portions() {
        var dish = KitchenSampleDishes.all[0]
        dish.servings = 2
        let estimate = KitchenNutrition.estimate(dish)
        let perServing = estimate.perServing
        #expect(perServing.map { abs($0.kcal - estimate.total.kcal / 2) < 0.001 } == true)
        let doubled = KitchenNutrition.estimate(dish.scaled(by: 2))
        #expect(abs(doubled.total.kcal / estimate.total.kcal - 2) < 0.1)
        dish.servings = nil
        #expect(KitchenNutrition.estimate(dish).perServing == nil)
    }

    @Test("Shown values are rounded as an estimate deserves")
    func rounding() {
        #expect(NutritionValues(kcal: 643, protein: 0, fat: 0, carbohydrates: 0).roundedKcal == 640)
        #expect(NutritionValues(kcal: 87, protein: 0, fat: 0, carbohydrates: 0).roundedKcal == 85)
        #expect(NutritionValues.roundedGrams(23.4) == 23)
        #expect(NutritionValues.roundedGrams(3.3) == 3.5)
    }

    @Test("The food search finds by any of its names and sorts by the shown one")
    func search() {
        #expect(KitchenFoodTable.search("schalot", languageCode: "de").first?.id == "shallot")
        #expect(KitchenFoodTable.search("Schal", languageCode: "de").first?.id == "shallot")
        let oil = KitchenFoodTable.search("öl", languageCode: "de")
        #expect(oil.first?.id == "oil")
        #expect(!oil.contains { $0.id == "broccoli" })
        #expect(KitchenFoodTable.search("échalote", languageCode: "fr").first?.id == "shallot")
        #expect(KitchenFoodTable.search("", languageCode: "de").count == KitchenFoodTable.foods.count)
        #expect(KitchenFoodTable.food(id: "shallot")?.name(languageCode: "en") == "shallot")
    }
}
