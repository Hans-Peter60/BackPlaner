import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Example dishes in English and French")
struct KitchenSampleDishTranslationsTests {

    /// Every German text of the examples, units apart from the ones that
    /// are the same in all languages.
    static var germanTexts: Set<String> {
        var texts = Set<String>()
        for dish in KitchenSampleDishes.all {
            texts.insert(dish.name)
            for task in dish.tasks {
                texts.insert(task.name)
                texts.insert(task.component)
            }
            for ingredient in dish.ingredients {
                texts.insert(ingredient.name)
                texts.insert(ingredient.component)
                if !ingredient.note.isEmpty { texts.insert(ingredient.note) }
                if !KitchenSampleDishes.unitsAlike.contains(ingredient.unit) { texts.insert(ingredient.unit) }
            }
        }
        return texts
    }

    @Test("Every text of the examples has an English and a French translation")
    func everyTextTranslated() {
        let missing = Self.germanTexts.filter { KitchenSampleDishes.translations[$0] == nil }
        #expect(missing.isEmpty, "Missing: \(missing.sorted())")
    }

    @Test("The table holds no text the examples do not use")
    func noStaleEntries() {
        let stale = Set(KitchenSampleDishes.translations.keys).subtracting(Self.germanTexts)
        #expect(stale.isEmpty, "Unused: \(stale.sorted())")
    }

    @Test("English and French keep ids, minutes and plan of the German examples", arguments: ["en", "fr"])
    func samePlan(language: String) throws {
        let german = KitchenSampleDishes.all
        let translated = KitchenSampleDishes.all(languageCode: language)
        #expect(translated.map(\.id) == german.map(\.id))
        for (dish, original) in zip(translated, german) {
            #expect(dish.name != original.name)
            #expect(dish.tasks.map(\.id) == original.tasks.map(\.id))
            #expect(dish.tasks.map(\.minutes) == original.tasks.map(\.minutes))
            #expect(dish.tasks.map(\.after) == original.tasks.map(\.after))
            #expect(dish.tasks.map(\.ingredientIDs) == original.tasks.map(\.ingredientIDs))
            #expect(dish.ingredients.map(\.amount) == original.ingredients.map(\.amount))
            #expect(dish.components.count == original.components.count)
            let plan = try KitchenScheduler.schedule(dish.tasks)
            let originalPlan = try KitchenScheduler.schedule(original.tasks)
            #expect(plan.makespan == originalPlan.makespan)
        }
    }

    @Test("English reads as English")
    func englishSample() {
        let dish = KitchenSampleDishes.all(languageCode: "en")[0]
        #expect(dish.name.hasPrefix("Guinea fowl breast"))
        let huhn = dish.ingredients.first { $0.id == "a-huhn" }
        #expect(huhn?.line(locale: Locale(identifier: "en_US")) == "2 Guinea fowl breasts (skin on, wing bone attached)")
        let oil = dish.ingredients.first { $0.id == "a-oel1" }
        #expect(oil?.amountText(locale: Locale(identifier: "en_US")) == "1 tbsp")
    }

    @Test("The language comes from a locale identifier")
    func languageFromIdentifier() {
        #expect(KitchenSampleDishes.languageCode(of: "en_US") == "en")
        #expect(KitchenSampleDishes.languageCode(of: "fr-CA") == "fr")
        #expect(KitchenSampleDishes.languageCode(of: "de") == "de")
    }

    @Test("Another language keeps the German examples")
    func otherLanguage() {
        #expect(KitchenSampleDishes.all(languageCode: "it") == KitchenSampleDishes.all)
        #expect(KitchenSampleDishes.all(languageCode: nil) == KitchenSampleDishes.all)
    }
}
