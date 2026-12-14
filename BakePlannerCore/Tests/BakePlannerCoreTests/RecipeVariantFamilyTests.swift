//
//  RecipeVariantFamilyTests.swift
//  BakePlannerCoreTests
//
//  A recipe and its variants as a family: the indented list, making a
//  variant the main version, and the table that lays the family side by
//  side.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Recipe variants as a family")
struct RecipeVariantFamilyTests {

    // MARK: - The list

    @Test("Each recipe is followed by its variants, theirs a step further in")
    func listOrder() {
        // By name, as the list sorts.
        let ids = ["brioche", "dinkel", "landbrot", "landbrot-v1", "landbrot-v2", "landbrot-v2-v1", "zopf"]
        let origins = ["landbrot-v1": "landbrot", "landbrot-v2": "landbrot", "landbrot-v2-v1": "landbrot-v2",
                       "dinkel": "landbrot"]
        let entries = RecipeVariantFamily.listOrder(ids: ids, originOf: origins)
        #expect(entries.map(\.id) == ["brioche", "landbrot", "dinkel", "landbrot-v1", "landbrot-v2", "landbrot-v2-v1", "zopf"])
        #expect(entries.map(\.depth) == [0, 0, 1, 1, 1, 2, 0])
    }

    @Test("A variant whose origin is not listed stands on its own")
    func orphan() {
        let entries = RecipeVariantFamily.listOrder(ids: ["a", "b-v1"], originOf: ["b-v1": "b"])
        #expect(entries == [.init(id: "a", depth: 0), .init(id: "b-v1", depth: 0)])
    }

    @Test("A loop of origins still lists every recipe once")
    func loop() {
        let entries = RecipeVariantFamily.listOrder(ids: ["a", "b", "c"], originOf: ["a": "b", "b": "a", "c": "c"])
        #expect(entries.map(\.id).sorted() == ["a", "b", "c"])
        #expect(Set(entries.map(\.id)).count == 3)
    }

    @Test("The family of a variant reaches up to its root and down to every variant")
    func family() {
        let ids = ["brot", "brot-v1", "brot-v1-v1", "brot-v2", "fremd"]
        let origins = ["brot-v1": "brot", "brot-v1-v1": "brot-v1", "brot-v2": "brot"]
        let family = RecipeVariantFamily.family(of: "brot-v1-v1", ids: ids, originOf: origins)
        #expect(family.map(\.id) == ["brot", "brot-v1", "brot-v1-v1", "brot-v2"])
        #expect(RecipeVariantFamily.root(of: "brot-v1-v1", originOf: origins) == "brot")
    }

    // MARK: - Making a variant the main version

    private let members = [
        RecipeVariantFamily.Member(id: "o", originID: nil, name: "Landbrot", note: nil),
        RecipeVariantFamily.Member(id: "v1", originID: "o", name: "Landbrot V1", note: "Dinkel statt Weizen"),
        RecipeVariantFamily.Member(id: "v2", originID: "o", name: "Landbrot V2", note: "mehr Salz"),
        RecipeVariantFamily.Member(id: "v2a", originID: "v2", name: "Landbrot V3", note: "noch mehr Salz"),
    ]

    @Test("The variant takes the main version's place and name; the former main version becomes its variant")
    func promotion() throws {
        let changes = try #require(RecipeVariantFamily.promotion(of: "v2", among: members, formerMainNote: "Bisherige Hauptfassung"))
        let byID = Dictionary(uniqueKeysWithValues: changes.map { ($0.id, $0) })
        #expect(byID["v2"] == .init(id: "v2", originID: nil, name: "Landbrot", note: nil))
        #expect(byID["o"] == .init(id: "o", originID: "v2", name: "Landbrot V2", note: "Bisherige Hauptfassung"))
        // The other variant moves under the new main version …
        #expect(byID["v1"] == .init(id: "v1", originID: "v2", name: "Landbrot V1", note: "Dinkel statt Weizen"))
        // … the variant's own variant stays where it is.
        #expect(byID["v2a"] == nil)
    }

    @Test("A variant of a variant takes its origin's place one level down")
    func promotionDeeper() throws {
        let changes = try #require(RecipeVariantFamily.promotion(of: "v2a", among: members, formerMainNote: "Bisherige Hauptfassung"))
        let byID = Dictionary(uniqueKeysWithValues: changes.map { ($0.id, $0) })
        #expect(byID["v2a"] == .init(id: "v2a", originID: "o", name: "Landbrot V2", note: "mehr Salz"))
        #expect(byID["v2"] == .init(id: "v2", originID: "v2a", name: "Landbrot V3", note: "Bisherige Hauptfassung"))
        #expect(changes.count == 2)
    }

    @Test("A variant renamed on its own keeps its name, and so does the former main version")
    func promotionKeepsOwnNames() throws {
        let renamed = [
            RecipeVariantFamily.Member(id: "o", originID: nil, name: "Landbrot", note: nil),
            RecipeVariantFamily.Member(id: "v", originID: "o", name: "Dinkel-Landbrot", note: nil),
        ]
        let changes = try #require(RecipeVariantFamily.promotion(of: "v", among: renamed, formerMainNote: "Bisherige Hauptfassung"))
        #expect(changes.first { $0.id == "v" }?.name == "Dinkel-Landbrot")
        #expect(changes.first { $0.id == "o" }?.name == "Landbrot")
    }

    @Test("A recipe of its own cannot be made the main version")
    func noPromotionForOriginals() {
        #expect(RecipeVariantFamily.promotion(of: "o", among: members, formerMainNote: "x") == nil)
        #expect(RecipeVariantFamily.promotion(of: "unknown", among: members, formerMainNote: "x") == nil)
    }

    private func bread(_ name: String, salt: Double = 12) -> RecipeExportData {
        RecipeExportData(name: name, summary: "", prepTime: 0, totalWeight: 1000, tags: [], rating: 0,
                         recurrenceIntervalDays: 0,
                         components: [RecipeExportComponent(name: "Hauptteig", number: 1, ingredients: [
                             RecipeExportIngredient(name: "Weizenmehl 550", number: 1, unit: "g", weight: 600, normWeight: 600, num: 0, denom: 0),
                             RecipeExportIngredient(name: "Salz", number: 2, unit: "g", weight: salt, normWeight: salt, num: 0, denom: 0),
                         ])],
                         instructions: [])
    }

    @Test("In a store, the whole family changes at once and stays consistent")
    func inStore() throws {
        let store = InMemoryRecipeStore()
        let main = try store.add(bread("Landbrot"), firestoreId: nil, adjustedOn: nil, bakeHistoryFlag: false)
        let v1 = try store.addVariant(bread("Landbrot V1"), of: main.id, note: "Dinkel")
        let v2 = try store.addVariant(bread("Landbrot V2", salt: 14), of: main.id, note: "mehr Salz")

        try store.makeMainVersion(v2.id, formerMainNote: "Bisherige Hauptfassung")

        let promoted = try #require(try store.recipe(id: v2.id))
        let former = try #require(try store.recipe(id: main.id))
        #expect(promoted.originID == nil && promoted.content.name == "Landbrot" && promoted.variantNote == nil)
        #expect(promoted.content.components[0].ingredients[1].weight == 14)
        #expect(former.originID == v2.id && former.content.name == "Landbrot V2" && former.variantNote == "Bisherige Hauptfassung")
        #expect(try store.recipe(id: v1.id)?.originID == v2.id)
        #expect(try store.variants(of: v2.id).map(\.id).sorted() == [main.id, v1.id].sorted())

        // Promoting a recipe of its own changes nothing.
        try store.makeMainVersion(v2.id, formerMainNote: "x")
        #expect(try store.recipe(id: v2.id)?.originID == nil)
    }

    // MARK: - The table

    @Test("The table has a column per recipe and marks the rows that differ")
    func comparison() throws {
        var variant = bread("Landbrot V1", salt: 14)
        variant.components[0].ingredients.append(
            RecipeExportIngredient(name: "Frischhefe", number: 3, unit: "g", weight: 6, normWeight: 6, num: 0, denom: 0))
        let table = RecipeVariantComparison.make([
            .init(content: bread("Landbrot"), completedBakes: [BakeHistoryFacts(rating: 4), BakeHistoryFacts(rating: 5)],
                  lastBakeDate: DateComponents(calendar: Calendar(identifier: .gregorian), timeZone: TimeZone(identifier: "Europe/Berlin"),
                                               year: 2026, month: 11, day: 5, hour: 12).date),
            .init(content: variant, completedBakes: []),
        ])
        #expect(table.columns == ["Landbrot", "Landbrot V1"])

        let ingredients = try #require(table.sections.first { $0.title == "Hauptteig" })
        #expect(ingredients.rows.map(\.label) == ["Weizenmehl 550", "Salz", "Frischhefe"])
        #expect(ingredients.rows.map(\.cells) == [["600 g", "600 g"], ["12 g", "14 g"], ["–", "6 g"]])
        #expect(ingredients.differingRows.map(\.label) == ["Salz", "Frischhefe"])

        let dough = try #require(table.sections.first { $0.id == "overview" })
        #expect(dough.rows.first { $0.id == "salt" }?.cells == ["2 %", "2,3 %"])
        #expect(dough.rows.first { $0.id == "yeast" }?.cells == ["–", "1 %"])
        #expect(dough.rows.first { $0.id == "weight" }?.differs == false)

        let history = try #require(table.sections.first { $0.id == "history" })
        #expect(history.rows.first { $0.id == "bakes" }?.cells == ["2-mal", "–"])
        #expect(history.rows.first { $0.id == "rating" }?.cells == ["★★★★★", "–"])
        // The newest bake's date and its facts, even when it noted nothing else.
        let last = try #require(history.rows.first { $0.id == "last" })
        #expect(last.cells[0].hasPrefix("05.11.") && last.cells[0].contains("★★★★"))
        #expect(last.cells[1] == "–")
    }
}
