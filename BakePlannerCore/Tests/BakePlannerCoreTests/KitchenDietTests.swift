//
//  KitchenDietTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: vegan, vegetarian or neither, from the ingredient names")
struct KitchenDietTests {

    @Test("Meat and fish in three languages", arguments: [
        "Hähnchenbrustfilets", "Rinderhack", "Speckwürfel", "Lachsfilets", "Garnelen", "Gelatine", "Hühnerbrühe",
        "Chicken thighs", "Ground beef", "Smoked salmon", "Anchovies", "Beef stock",
        "Blancs de poulet", "Lardons", "Filet de saumon", "Jambon cru", "Bouillon"
    ])
    func meat(_ name: String) {
        #expect(KitchenDiet.classify(name) == .omnivore)
    }

    @Test("Milk, eggs, cheese and honey are vegetarian", arguments: [
        "Butter", "Griechischer Joghurt", "Parmesan", "Ei", "Eier", "Eigelb", "Schlagsahne", "Honig", "Crème fraîche",
        "Milk", "Eggs", "Heavy cream", "Cheddar cheese", "Beurre doux", "Œufs", "Fromage râpé", "Lait entier"
    ])
    func vegetarian(_ name: String) {
        #expect(KitchenDiet.classify(name) == .vegetarian)
    }

    @Test("Plant-based look-alikes stay vegan", arguments: [
        "Kokosmilch", "Hafermilch", "Erdnussbutter", "Gemüsebrühe", "Fleischtomate", "Butternut-Kürbis", "Weizen",
        "Eierschwammerl", "Muschelnudeln", "Vegane Butter", "Räuchertofu", "Blumenkohlsteak", "Feldsalat (Rapunzel)",
        "Coconut milk", "Vegetable stock", "Peanut butter", "Eggplant", "Lamb's lettuce",
        "Lait de coco", "Bouillon de légumes", "Cèpes", "Olivenöl", "Spaghetti", "Salz"
    ])
    func vegan(_ name: String) {
        #expect(KitchenDiet.classify(name) == .vegan)
    }

    @Test("The strictest ingredient rules; no ingredients say nothing")
    func dishes() {
        let sample = KitchenSampleDishes.self
        #expect(KitchenDiet.diet(of: sample.haehnchen.ingredients) == .omnivore)
        #expect(KitchenDiet.diet(of: sample.lachs.ingredients) == .omnivore)
        #expect(KitchenDiet.diet(of: sample.spaghetti.ingredients) == .vegetarian)
        #expect(KitchenDiet.diet(of: sample.spaghetti.ingredients.filter { $0.component == "Salat" }) == .vegan)
        #expect(KitchenDiet.diet(of: []) == nil)
    }

    @Test("Vegan satisfies vegetarian, not the other way round")
    func satisfies() {
        #expect(KitchenDiet.vegan.satisfies(.vegetarian))
        #expect(!KitchenDiet.vegetarian.satisfies(.vegan))
        #expect(!KitchenDiet.omnivore.satisfies(.vegetarian))
        #expect(KitchenDiet.omnivore.satisfies(.omnivore))
    }
}
