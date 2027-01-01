//
//  RecipeEditorDraftTests.swift
//  BakePlannerCoreTests
//
//  The Android recipe editor's draft: creating a recipe, taking over an
//  existing one, and every change the editor offers — adding, changing and
//  removing the recipe's details, components, ingredients and steps —
//  including changes addressed to a row that is already gone, which is
//  what a redrawn field does right after its row was removed.
//

import Foundation
import Testing
@testable import BakePlannerCore

/// A recipe with three components and four steps, one of them a sub-step
/// and one the bake with oven settings.
private func sampleRecipe() -> RecipeExportData {
    RecipeExportData(
        name: "Landbrot", summary: "Kräftig", urlLink: "https://example.org/landbrot", prepTime: 0, totalWeight: 0,
        tags: ["Roggen", "Sauerteig"], rating: 4, recurrenceIntervalDays: 0, image: Data([1, 2, 3]),
        components: [
            RecipeExportComponent(name: "Sauerteig", number: 1, ingredients: [
                RecipeExportIngredient(name: "Roggenmehl 1150", number: 1, unit: "g", weight: 100, normWeight: 0, num: 0, denom: 0),
                RecipeExportIngredient(name: "Wasser", number: 2, unit: "g", weight: 100, normWeight: 0, num: 0, denom: 0),
                RecipeExportIngredient(name: "Anstellgut", number: 3, unit: "g", weight: 10, normWeight: 0, num: 0, denom: 0),
            ]),
            RecipeExportComponent(name: "Brühstück", number: 2, ingredients: [
                RecipeExportIngredient(name: "Altbrot", number: 1, unit: "g", weight: 50, normWeight: 0, num: 0, denom: 0),
            ]),
            RecipeExportComponent(name: "Hauptteig", number: 3, ingredients: [
                RecipeExportIngredient(name: "Sauerteig", number: 1, unit: nil, weight: 0, normWeight: 0, num: 1, denom: 1),
                RecipeExportIngredient(name: "Weizenmehl 1050", number: 2, unit: "g", weight: 400, normWeight: 0, num: 0, denom: 0),
                RecipeExportIngredient(name: "Salz", number: 3, unit: "g", weight: 12, normWeight: 0, num: 0, denom: 0),
            ]),
        ],
        instructions: [
            RecipeExportInstruction(instruction: "Kneten", step: 1, duration: 10, startTime: 0, bakeFlag: false),
            RecipeExportInstruction(instruction: "Gehen lassen", step: 2, duration: 90, startTime: 0, bakeFlag: false,
                                    minDuration: 60, maxDuration: 120),
            RecipeExportInstruction(instruction: "Formen", step: 2.1, duration: 5, startTime: 0, bakeFlag: false,
                                    componentName: "Hauptteig"),
            RecipeExportInstruction(instruction: "Backen", step: 3, duration: 50, startTime: 0, bakeFlag: true,
                                    oven: OvenSettings(temperature: 250, fallingTo: 210, steam: true)),
        ])
}

private func ingredientNames(_ draft: RecipeEditorDraft) -> [[String]] {
    draft.components.map { $0.ingredients.map(\.name) }
}

@Suite("Recipe editor: creating and taking over a recipe")
struct RecipeEditorDraftCreationTests {

    @Test("A new recipe starts with one empty component holding one empty ingredient and no steps")
    func newRecipe() {
        let draft = RecipeEditorDraft(nil)
        #expect(draft.name.isEmpty)
        #expect(draft.summary.isEmpty)
        #expect(draft.rating == 0)
        #expect(draft.tags.isEmpty)
        #expect(draft.image == nil)
        #expect(draft.recurrenceIntervalDays == 0)
        #expect(draft.isStarter == false)
        #expect(draft.components.count == 1)
        #expect(draft.components[0].name.isEmpty)
        #expect(draft.components[0].ingredients.count == 1)
        #expect(draft.steps.isEmpty)
    }

    @Test("A new recipe can be saved once it has a name, and only then")
    func newRecipeNeedsName() {
        var draft = RecipeEditorDraft(nil)
        #expect(!draft.canSave)
        draft.name = "   "
        #expect(!draft.canSave)
        draft.name = "Brötchen"
        #expect(draft.canSave)
    }

    @Test("A new recipe typed in full is saved with every value")
    func newRecipeTypedIn() throws {
        var draft = RecipeEditorDraft(nil)
        draft.name = "  Brötchen  "
        draft.summary = "Knusprig"
        draft.rating = 5
        draft.tags = "Weizen, , Frühstück ,"
        let componentID = draft.components[0].id
        draft.updateComponent(componentID) { $0.name = " Teig " }
        let flourID = try #require(draft.components[0].ingredients.first?.id)
        draft.updateIngredient(flourID, in: componentID) {
            $0.amount = "500"
            $0.unit = " g "
            $0.name = " Weizenmehl 550 "
        }
        let addedWaterID = draft.addIngredient(to: componentID)
        let waterID = try #require(addedWaterID)
        draft.updateIngredient(waterID, in: componentID) {
            $0.amount = "312,5"
            $0.unit = "g"
            $0.name = "Wasser"
        }
        let addedEggID = draft.addIngredient(to: componentID)
        let eggID = try #require(addedEggID)
        draft.updateIngredient(eggID, in: componentID) {
            $0.amount = "1 1/2"
            $0.unit = ""
            $0.name = "Ei"
        }
        let kneadID = draft.addStep()
        draft.updateStep(kneadID) { $0.text = " Kneten "; $0.minutes = "10" }
        let restID = draft.addStep()
        draft.updateStep(restID) { $0.text = "Ruhen"; $0.minutes = "1:30"; $0.minimumText = "60"; $0.maximumText = "120" }
        let bakeID = draft.addStep()
        draft.updateStep(bakeID) {
            $0.text = "Backen"
            $0.minutes = "20"
            $0.ovenTemperatureText = "230"
            $0.steamChoice = 2
        }
        #expect(draft.canSave)

        let content = draft.content(keeping: nil)
        #expect(content.name == "Brötchen")
        #expect(content.summary == "Knusprig")
        #expect(content.rating == 5)
        #expect(content.tags == ["Weizen", "Frühstück"])
        #expect(content.urlLink == nil)
        #expect(content.components.count == 1)
        #expect(content.components[0].name == "Teig")
        #expect(content.components[0].number == 1)
        let ingredients = content.components[0].ingredients
        #expect(ingredients.map(\.name) == ["Weizenmehl 550", "Wasser", "Ei"])
        #expect(ingredients.map(\.number) == [1, 2, 3])
        #expect(ingredients.map(\.unit) == ["g", "g", nil])
        #expect(ingredients.map(\.weight) == [500, 312.5, 0])
        #expect(ingredients[2].num == 3 && ingredients[2].denom == 2)
        #expect(content.instructions.map(\.instruction) == ["Kneten", "Ruhen", "Backen"])
        #expect(content.instructions.map(\.step) == [1, 2, 3])
        #expect(content.instructions.map(\.duration) == [10, 90, 20])
        #expect(content.instructions[1].durationWindow == 60...120)
        #expect(content.instructions[2].oven == OvenSettings(temperature: 230, steam: false))
        // Start times and preparation time are worked out on saving.
        #expect(content.instructions.map(\.startTime) == [0, 10, 100])
        #expect(content.prepTime == 120)
    }

    @Test("An existing recipe comes into the editor with every value")
    func takesOverRecipe() {
        let draft = RecipeEditorDraft(sampleRecipe())
        #expect(draft.name == "Landbrot")
        #expect(draft.summary == "Kräftig")
        #expect(draft.rating == 4)
        #expect(draft.tags == "Roggen, Sauerteig")
        #expect(draft.image == Data([1, 2, 3]))
        #expect(draft.components.map(\.name) == ["Sauerteig", "Brühstück", "Hauptteig"])
        #expect(ingredientNames(draft) == [["Roggenmehl 1150", "Wasser", "Anstellgut"], ["Altbrot"],
                                           ["Sauerteig", "Weizenmehl 1050", "Salz"]])
        #expect(draft.components[0].ingredients.map(\.amount) == ["100", "100", "10"])
        #expect(draft.components[0].ingredients.map(\.unit) == ["g", "g", "g"])
        #expect(draft.components[2].ingredients[0].amount == "1/1")
        #expect(draft.components[2].ingredients[0].unit == "")
        #expect(draft.steps.map(\.numberText) == ["1", "2", "2.1", "3"])
        #expect(draft.steps.map(\.text) == ["Kneten", "Gehen lassen", "Formen", "Backen"])
        #expect(draft.steps.map(\.minutes) == ["10", "90", "5", "50"])
        #expect(draft.steps[1].minimumText == "60" && draft.steps[1].maximumText == "120")
        #expect(draft.steps[2].componentName == "Hauptteig")
        #expect(draft.steps[3].bakeFlag)
        #expect(draft.steps[3].ovenTemperatureText == "250")
        #expect(draft.steps[3].ovenFallingText == "210")
        #expect(draft.steps[3].steamChoice == 1)
        #expect(draft.canSave)
    }

    @Test("Saving an untouched recipe gives back the same recipe")
    func untouchedRoundTrip() {
        let original = sampleRecipe()
        let saved = RecipeEditorDraft(original).content(keeping: original)
        let expected = original.recalculated()
        #expect(saved.name == expected.name)
        #expect(saved.summary == expected.summary)
        #expect(saved.urlLink == expected.urlLink)
        #expect(saved.tags == expected.tags)
        #expect(saved.rating == expected.rating)
        #expect(saved.image == expected.image)
        #expect(saved.components == expected.components)
        #expect(saved.instructions == expected.instructions)
        #expect(saved.totalWeight == expected.totalWeight)
        #expect(saved.prepTime == expected.prepTime)
        // "1/1" of a whole component stays exactly that.
        #expect(saved.components[2].ingredients[0].num == 1)
        #expect(saved.components[2].ingredients[0].denom == 1)
    }

    @Test("A step without stored oven settings takes them from its wording")
    func ovenFromWording() {
        var recipe = sampleRecipe()
        recipe.instructions = [
            RecipeExportInstruction(instruction: "Bei 240 °C mit Dampf 45 Minuten backen", step: 1, duration: 45,
                                    startTime: 0, bakeFlag: true),
        ]
        let step = RecipeEditorDraft(recipe).steps[0]
        #expect(step.ovenTemperatureText == "240")
        #expect(step.isOvenStep)
    }
}

@Suite("Recipe editor: changing the recipe's details")
struct RecipeEditorDraftDetailsTests {

    @Test("Name, description, rating, tags and rhythm are saved as changed")
    func details() {
        let original = sampleRecipe()
        var draft = RecipeEditorDraft(original)
        draft.name = " Roggenbrot "
        draft.summary = "Mild"
        draft.rating = 2
        draft.tags = "Roggen,Brot,  "
        draft.recurrenceIntervalDays = 7
        let content = draft.content(keeping: original)
        #expect(content.name == "Roggenbrot")
        #expect(content.summary == "Mild")
        #expect(content.rating == 2)
        #expect(content.tags == ["Roggen", "Brot"])
        #expect(content.recurrenceIntervalDays == 7)
        // What the editor does not show stays.
        #expect(content.urlLink == original.urlLink)
    }

    @Test("Emptying the name blocks saving")
    func emptyName() {
        var draft = RecipeEditorDraft(sampleRecipe())
        draft.name = ""
        #expect(!draft.canSave)
    }

    @Test("All tags removed leaves none")
    func noTags() {
        var draft = RecipeEditorDraft(sampleRecipe())
        draft.tags = " , "
        #expect(draft.content(keeping: nil).tags.isEmpty)
    }

    @Test("The picture is replaced or removed")
    func picture() {
        var draft = RecipeEditorDraft(sampleRecipe())
        draft.image = Data([9])
        #expect(draft.content(keeping: nil).image == Data([9]))
        draft.image = nil
        #expect(draft.content(keeping: nil).image == nil)
    }
}

@Suite("Recipe editor: components")
struct RecipeEditorDraftComponentTests {

    @Test("A new component comes at the end with one empty ingredient")
    func add() throws {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.addComponent()
        #expect(draft.components.count == 4)
        #expect(draft.components.last?.id == id)
        let component = try #require(draft.component(id))
        #expect(component.name.isEmpty)
        #expect(component.ingredients.count == 1)
        draft.updateComponent(id) { $0.name = "Kochstück" }
        let content = draft.content(keeping: nil)
        #expect(content.components.map(\.name) == ["Sauerteig", "Brühstück", "Hauptteig", "Kochstück"])
        #expect(content.components.map(\.number) == [1, 2, 3, 4])
    }

    @Test("A component is renamed; spaces around the name are dropped on saving")
    func rename() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.components[1].id
        draft.updateComponent(id) { $0.name = "  Quellstück " }
        #expect(draft.component(id)?.name == "  Quellstück ")
        #expect(draft.content(keeping: nil).components[1].name == "Quellstück")
    }

    @Test("Removing the first, middle or last component keeps the others in order and renumbers them",
          arguments: [0, 1, 2])
    func remove(at position: Int) {
        var draft = RecipeEditorDraft(sampleRecipe())
        var expected = draft.components.map(\.name)
        expected.remove(at: position)
        draft.removeComponent(draft.components[position].id)
        #expect(draft.components.map(\.name) == expected)
        let content = draft.content(keeping: nil)
        #expect(content.components.map(\.name) == expected)
        #expect(content.components.map(\.number) == [1, 2])
        // The removed component's weight no longer counts.
        let remaining = content.components.flatMap(\.ingredients).map(\.normWeight).reduce(0, +)
        #expect(content.totalWeight == remaining)
    }

    @Test("All components can be removed one after another, and one added again")
    func removeAll() {
        var draft = RecipeEditorDraft(sampleRecipe())
        for id in draft.components.map(\.id) {
            draft.removeComponent(id)
        }
        #expect(draft.components.isEmpty)
        #expect(draft.content(keeping: nil).components.isEmpty)
        #expect(draft.canSave)
        draft.addComponent()
        #expect(draft.components.count == 1)
    }

    @Test("Removing an unknown or already removed component changes nothing")
    func removeUnknown() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.components[0].id
        draft.removeComponent(UUID())
        #expect(draft.components.count == 3)
        draft.removeComponent(id)
        draft.removeComponent(id)
        #expect(draft.components.map(\.name) == ["Brühstück", "Hauptteig"])
    }

    // What crashed on Android: a field of the removed component is drawn
    // once more and reads and writes through its old address.
    @Test("Reading and changing a removed component and its ingredients does nothing")
    func staleAccessAfterRemoval() throws {
        var draft = RecipeEditorDraft(sampleRecipe())
        let last = try #require(draft.components.last)
        let ingredientID = try #require(last.ingredients.first?.id)
        draft.removeComponent(last.id)
        let before = draft.content(keeping: nil)

        #expect(draft.component(last.id) == nil)
        #expect(draft.ingredient(ingredientID, in: last.id) == nil)
        draft.updateComponent(last.id) { $0.name = "Geist" }
        draft.updateIngredient(ingredientID, in: last.id) { $0.name = "Geist" }
        draft.removeIngredient(ingredientID, from: last.id)
        #expect(draft.addIngredient(to: last.id) == nil)

        #expect(draft.content(keeping: nil) == before)
    }

    @Test("Removing a component leaves the steps alone")
    func stepsStay() {
        var draft = RecipeEditorDraft(sampleRecipe())
        draft.removeComponent(draft.components[2].id)
        #expect(draft.steps.count == 4)
        #expect(draft.content(keeping: nil).instructions.count == 4)
    }
}

@Suite("Recipe editor: ingredients")
struct RecipeEditorDraftIngredientTests {

    @Test("A new ingredient comes at the end of its component only")
    func add() throws {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[1].id
        let addedId = draft.addIngredient(to: componentID)
        let id = try #require(addedId)
        draft.updateIngredient(id, in: componentID) { $0.amount = "200"; $0.unit = "g"; $0.name = "Wasser" }
        #expect(ingredientNames(draft) == [["Roggenmehl 1150", "Wasser", "Anstellgut"], ["Altbrot", "Wasser"],
                                           ["Sauerteig", "Weizenmehl 1050", "Salz"]])
        let saved = draft.content(keeping: nil).components[1].ingredients
        #expect(saved.map(\.number) == [1, 2])
        #expect(saved[1].weight == 200)
    }

    @Test("A new ingredient left empty is saved as an empty line and does not block saving")
    func addEmpty() throws {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[0].id
        let added = draft.addIngredient(to: componentID)
        try #require(added != nil)
        #expect(draft.canSave)
        let saved = draft.content(keeping: nil).components[0].ingredients
        #expect(saved.count == 4)
        #expect(saved[3].name.isEmpty && saved[3].weight == 0 && saved[3].unit == nil)
    }

    @Test("Amount, unit and name are changed; the other ingredients stay")
    func change() throws {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[2].id
        let id = draft.components[2].ingredients[1].id
        draft.updateIngredient(id, in: componentID) {
            $0.amount = "450,5"
            $0.unit = "kg"
            $0.name = " Dinkelmehl 630 "
        }
        let saved = draft.content(keeping: nil).components[2].ingredients
        #expect(saved.map(\.name) == ["Sauerteig", "Dinkelmehl 630", "Salz"])
        #expect(saved[1].weight == 450.5)
        #expect(saved[1].unit == "kg")
        #expect(saved[2].weight == 12)
    }

    @Test("Amounts as a baker types them",
          arguments: [("250", 250.0, 0, 0), ("1,5", 1.5, 0, 0), ("1.5", 1.5, 0, 0),
                      ("1/4", 0.0, 1, 4), ("2 1/2", 0.0, 5, 2), ("", 0.0, 0, 0)])
    func amounts(text: String, weight: Double, numerator: Int, denominator: Int) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[0].id
        let id = draft.components[0].ingredients[0].id
        draft.updateIngredient(id, in: componentID) { $0.amount = text }
        #expect(draft.canSave)
        let saved = draft.content(keeping: nil).components[0].ingredients[0]
        #expect(saved.weight == weight)
        #expect(saved.num == numerator)
        #expect(saved.denom == denominator)
    }

    @Test("An amount that is no number blocks saving until it is corrected",
          arguments: ["abc", "1/0", "-5", "inf", "1 2 3/4", "99999999"])
    func invalidAmount(text: String) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[0].id
        let id = draft.components[0].ingredients[0].id
        draft.updateIngredient(id, in: componentID) { $0.amount = text }
        #expect(draft.ingredient(id, in: componentID)?.isValid == false)
        #expect(!draft.canSave)
        draft.updateIngredient(id, in: componentID) { $0.amount = "100" }
        #expect(draft.canSave)
    }

    @Test("An emptied unit is saved as none")
    func emptyUnit() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[0].id
        let id = draft.components[0].ingredients[0].id
        draft.updateIngredient(id, in: componentID) { $0.unit = "  " }
        #expect(draft.content(keeping: nil).components[0].ingredients[0].unit == nil)
    }

    @Test("Removing the first, middle or last ingredient keeps the others in order and renumbers them",
          arguments: [0, 1, 2])
    func remove(at position: Int) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let component = draft.components[0]
        var expected = component.ingredients.map(\.name)
        expected.remove(at: position)
        draft.removeIngredient(component.ingredients[position].id, from: component.id)
        #expect(draft.components[0].ingredients.map(\.name) == expected)
        let saved = draft.content(keeping: nil).components[0].ingredients
        #expect(saved.map(\.name) == expected)
        #expect(saved.map(\.number) == [1, 2])
        // The other components are untouched.
        #expect(ingredientNames(draft)[1] == ["Altbrot"])
        #expect(ingredientNames(draft)[2] == ["Sauerteig", "Weizenmehl 1050", "Salz"])
    }

    @Test("A component's only ingredient can be removed, and the component stays")
    func removeOnly() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let component = draft.components[1]
        draft.removeIngredient(component.ingredients[0].id, from: component.id)
        #expect(draft.components.count == 3)
        #expect(draft.components[1].ingredients.isEmpty)
        let saved = draft.content(keeping: nil)
        #expect(saved.components[1].name == "Brühstück")
        #expect(saved.components[1].ingredients.isEmpty)
    }

    @Test("Every ingredient of a component removed one after another, first to last and last to first",
          arguments: [false, true])
    func removeAllOfComponent(backwards: Bool) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let component = draft.components[2]
        let ids = component.ingredients.map(\.id)
        for id in backwards ? ids.reversed() : ids {
            draft.removeIngredient(id, from: component.id)
        }
        #expect(draft.components[2].ingredients.isEmpty)
        #expect(ingredientNames(draft)[0].count == 3)
    }

    @Test("Removing an invalid ingredient makes the recipe savable again")
    func removeInvalid() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[0].id
        let id = draft.components[0].ingredients[1].id
        draft.updateIngredient(id, in: componentID) { $0.amount = "x" }
        #expect(!draft.canSave)
        draft.removeIngredient(id, from: componentID)
        #expect(draft.canSave)
    }

    @Test("An ingredient is only removed from its own component")
    func removeFromOtherComponent() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let ingredientID = draft.components[0].ingredients[0].id
        draft.removeIngredient(ingredientID, from: draft.components[1].id)
        draft.removeIngredient(UUID(), from: draft.components[0].id)
        #expect(ingredientNames(draft)[0] == ["Roggenmehl 1150", "Wasser", "Anstellgut"])
        #expect(ingredientNames(draft)[1] == ["Altbrot"])
    }

    // What a redrawn field of a just removed ingredient row does.
    @Test("Reading and changing a removed ingredient does nothing")
    func staleAccessAfterRemoval() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[0].id
        let id = draft.components[0].ingredients[2].id
        draft.removeIngredient(id, from: componentID)
        let before = draft.content(keeping: nil)
        #expect(draft.ingredient(id, in: componentID) == nil)
        draft.updateIngredient(id, in: componentID) { $0.amount = "x"; $0.name = "Geist" }
        draft.removeIngredient(id, from: componentID)
        #expect(draft.content(keeping: nil) == before)
        #expect(draft.canSave)
    }

    @Test("A changed amount of \"1/1\" is read anew; changed back it is the whole component again")
    func storedAmount() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let componentID = draft.components[2].id
        let id = draft.components[2].ingredients[0].id
        draft.updateIngredient(id, in: componentID) { $0.amount = "200" }
        #expect(draft.content(keeping: nil).components[2].ingredients[0].weight == 200)
        draft.updateIngredient(id, in: componentID) { $0.amount = "1/1" }
        let saved = draft.content(keeping: nil).components[2].ingredients[0]
        #expect(saved.num == 1 && saved.denom == 1 && saved.weight == 0)
    }
}

@Suite("Recipe editor: steps")
struct RecipeEditorDraftStepTests {

    @Test("A new step gets the next whole number, also after a sub-step")
    func addStep() {
        var draft = RecipeEditorDraft(nil)
        draft.addStep()
        #expect(draft.steps.map(\.numberText) == ["1"])
        draft.addStep()
        #expect(draft.steps.map(\.numberText) == ["1", "2"])
        draft.addSubStep()
        draft.addStep()
        #expect(draft.steps.map(\.numberText) == ["1", "2", "2.1", "3"])
    }

    @Test("A sub-step follows the highest step; without steps there is none")
    func addSubStep() {
        var draft = RecipeEditorDraft(nil)
        #expect(draft.addSubStep() == nil)
        #expect(draft.steps.isEmpty)
        draft = RecipeEditorDraft(sampleRecipe())
        draft.addSubStep()
        #expect(draft.steps.last?.numberText == "3.1")
        draft.addSubStep()
        #expect(draft.steps.last?.numberText == "3.2")
    }

    @Test("A new step left empty blocks nothing and is saved without text")
    func emptyStep() {
        var draft = RecipeEditorDraft(sampleRecipe())
        draft.addStep()
        #expect(draft.canSave)
        let saved = draft.content(keeping: nil).instructions
        #expect(saved.count == 5)
        #expect(saved.last?.instruction == "" && saved.last?.duration == 0 && saved.last?.step == 4)
    }

    @Test("Text, duration, number and component are changed; the others stay")
    func change() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[0].id
        draft.updateStep(id) {
            $0.text = " Mischen und kneten "
            $0.minutes = "1,5 h"
            $0.numberText = "0,5"
        }
        let saved = draft.content(keeping: nil).instructions
        #expect(saved[0].instruction == "Mischen und kneten")
        #expect(saved[0].duration == 90)
        #expect(saved[0].step == 0.5)
        #expect(saved.dropFirst().map(\.instruction) == ["Gehen lassen", "Formen", "Backen"])
    }

    @Test("Steps are saved in the order of their numbers, whatever order they were typed in")
    func sortedByNumber() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[0].id
        draft.updateStep(id) { $0.numberText = "2.5" }
        let saved = draft.content(keeping: nil).instructions
        #expect(saved.map(\.instruction) == ["Gehen lassen", "Formen", "Kneten", "Backen"])
    }

    @Test("A window is set, changed and removed")
    func window() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[0].id
        draft.updateStep(id) { $0.minimumText = "5"; $0.maximumText = "20" }
        #expect(draft.content(keeping: nil).instructions[0].durationWindow == 5...20)
        let rest = draft.steps[1].id
        draft.updateStep(rest) { $0.minimumText = ""; $0.maximumText = "" }
        #expect(draft.canSave)
        #expect(draft.content(keeping: nil).instructions[1].durationWindow == nil)
    }

    @Test("A window with only one bound or bounds in the wrong order blocks saving",
          arguments: [("30", ""), ("", "30"), ("60", "30"), ("x", "30")])
    func invalidWindow(minimum: String, maximum: String) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[0].id
        draft.updateStep(id) { $0.minimumText = minimum; $0.maximumText = maximum }
        #expect(draft.step(id)?.hasValidWindow == false)
        #expect(!draft.canSave)
    }

    @Test("A step number or duration that is none blocks saving",
          arguments: [("x", "10"), ("1e30", "10"), ("-1", "10"), ("1", "zehn")])
    func invalidNumberOrDuration(number: String, minutes: String) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[0].id
        draft.updateStep(id) { $0.numberText = number; $0.minutes = minutes }
        #expect(draft.step(id)?.isValid == false)
        #expect(!draft.canSave)
    }

    @Test("Oven settings are set, changed and removed")
    func oven() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[3].id
        draft.updateStep(id) { $0.ovenTemperatureText = "240"; $0.ovenFallingText = ""; $0.steamChoice = 2 }
        #expect(draft.content(keeping: nil).instructions[3].oven == OvenSettings(temperature: 240, steam: false))
        draft.updateStep(id) { $0.ovenTemperatureText = ""; $0.steamChoice = 0 }
        #expect(draft.content(keeping: nil).instructions[3].oven == nil)
    }

    @Test("An oven temperature that is no plausible number blocks saving", arguments: ["heiß", "0", "2000"])
    func invalidOven(text: String) {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[3].id
        draft.updateStep(id) { $0.ovenTemperatureText = text }
        #expect(draft.step(id)?.hasValidOven == false)
        #expect(!draft.canSave)
    }

    @Test("The oven fields show for the bake, the window for other steps")
    func fieldsShown() {
        let draft = RecipeEditorDraft(sampleRecipe())
        #expect(draft.steps[3].isOvenStep)
        #expect(!draft.steps[3].showsWindow)
        #expect(!draft.steps[0].isOvenStep)
        #expect(draft.steps[0].showsWindow)
    }

    @Test("Removing the first, middle or last step keeps the others and works the times out again",
          arguments: [0, 1, 2, 3])
    func remove(at position: Int) {
        var draft = RecipeEditorDraft(sampleRecipe())
        var expected = draft.steps.map(\.text)
        expected.remove(at: position)
        draft.removeStep(draft.steps[position].id)
        #expect(draft.steps.map(\.text) == expected)
        let saved = draft.content(keeping: nil)
        #expect(saved.instructions.map(\.instruction) == expected)
        // The preparation lasts until the last step ends (a sub-step runs
        // during its step, so this is not the sum of all durations).
        #expect(saved.prepTime == saved.instructions.map { $0.startTime + $0.duration }.max())
        #expect(saved.prepTime < sampleRecipe().recalculated().prepTime || position == 2)
    }

    @Test("Every step removed leaves a recipe without steps that can be saved")
    func removeAll() {
        var draft = RecipeEditorDraft(sampleRecipe())
        for id in draft.steps.map(\.id) {
            draft.removeStep(id)
        }
        #expect(draft.steps.isEmpty)
        #expect(draft.canSave)
        let saved = draft.content(keeping: nil)
        #expect(saved.instructions.isEmpty)
        #expect(saved.prepTime == 0)
    }

    @Test("Removing an invalid step makes the recipe savable again")
    func removeInvalid() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[1].id
        draft.updateStep(id) { $0.minutes = "lange" }
        #expect(!draft.canSave)
        draft.removeStep(id)
        #expect(draft.canSave)
    }

    // What a redrawn field of a just removed step row does.
    @Test("Reading and changing a removed or unknown step does nothing")
    func staleAccessAfterRemoval() {
        var draft = RecipeEditorDraft(sampleRecipe())
        let id = draft.steps[2].id
        draft.removeStep(id)
        let before = draft.content(keeping: nil)
        #expect(draft.step(id) == nil)
        draft.updateStep(id) { $0.minutes = "x" }
        draft.removeStep(id)
        draft.removeStep(UUID())
        #expect(draft.content(keeping: nil) == before)
        #expect(draft.canSave)
    }

    @Test("Step numbers are shown rounded to a tenth",
          arguments: [(1.0, "1"), (3.1, "3.1"), (4.1999999, "4.2"), (12.0, "12"), (0.5, "0.5")])
    func numberText(step: Double, text: String) {
        #expect(RecipeEditorDraft.Step.numberText(for: step) == text)
    }

    @Test("A comma in the step number counts as a decimal point")
    func commaNumber() {
        var step = RecipeEditorDraft.Step(step: 1)
        step.numberText = "2,1"
        #expect(step.step == 2.1)
    }
}

@Suite("Recipe editor: a whole editing session")
struct RecipeEditorDraftSessionTests {

    @Test("Removing, adding and changing in turn ends in exactly the recipe the user sees")
    func mixedSession() throws {
        var draft = RecipeEditorDraft(sampleRecipe())
        // Drop the Brühstück, then an ingredient of the main dough.
        draft.removeComponent(draft.components[1].id)
        let main = draft.components[1]
        draft.removeIngredient(main.ingredients[1].id, from: main.id)
        // A new component with two ingredients, the first removed again.
        let soaker = draft.addComponent()
        draft.updateComponent(soaker) { $0.name = "Saatenquellstück" }
        let first = try #require(draft.component(soaker)?.ingredients.first?.id)
        let addedSeeds = draft.addIngredient(to: soaker)
        let seeds = try #require(addedSeeds)
        draft.updateIngredient(seeds, in: soaker) { $0.amount = "80"; $0.unit = "g"; $0.name = "Saaten" }
        draft.removeIngredient(first, from: soaker)
        // One step removed, one added.
        draft.removeStep(draft.steps[2].id)
        let cool = draft.addStep()
        draft.updateStep(cool) { $0.text = "Auskühlen"; $0.minutes = "60" }

        #expect(draft.canSave)
        let saved = draft.content(keeping: nil)
        #expect(saved.components.map(\.name) == ["Sauerteig", "Hauptteig", "Saatenquellstück"])
        #expect(saved.components.map(\.number) == [1, 2, 3])
        #expect(saved.components[1].ingredients.map(\.name) == ["Sauerteig", "Salz"])
        #expect(saved.components[1].ingredients.map(\.number) == [1, 2])
        #expect(saved.components[2].ingredients.map(\.name) == ["Saaten"])
        #expect(saved.components[2].ingredients[0].weight == 80)
        #expect(saved.instructions.map(\.instruction) == ["Kneten", "Gehen lassen", "Backen", "Auskühlen"])
        #expect(saved.instructions.map(\.step) == [1, 2, 3, 4])
    }

    @Test("Ids stay unique across components, ingredients and steps")
    func uniqueIDs() {
        var draft = RecipeEditorDraft(sampleRecipe())
        draft.addComponent()
        draft.addStep()
        let ids = draft.components.map(\.id) + draft.components.flatMap(\.ingredients).map(\.id) + draft.steps.map(\.id)
        #expect(Set(ids).count == ids.count)
    }
}
