//
//  SQLiteScheduledStepStoreTests.swift
//  BakePlannerStorageTests
//
//  The scheduled step store contract, checked against SQLite: the same
//  checks the in-memory store passes in BakePlannerCore and the Core Data
//  store in the iOS app. Runs on the Mac (swift test) and on Android
//  (skip android test).
//

import BakePlannerCore
import BakePlannerStorage
import Foundation
import Testing

@Suite("Scheduled step store contract: SQLite")
struct SQLiteScheduledStepStoreTests {

    @Test("Every check of the contract", arguments: ScheduledStepStoreContract.checks.map(\.name))
    func contract(_ name: String) throws {
        let check = try #require(ScheduledStepStoreContract.checks.first { $0.name == name })
        let recipes = try SQLiteRecipeStore(path: nil)
        defer { try? recipes.close() }
        try check.run(SQLiteScheduledStepStore(file: recipes.file))
    }

    @Test("Steps stay in the database file when it is closed and opened again")
    func persistence() throws {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("steps-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }

        let step = ScheduledStepData(id: UUID(), planID: UUID(), recipeName: "Roggensauer",
                                     instruction: "Bei 26 °C 12 Stunden reifen lassen", step: 2, startTime: 5,
                                     duration: 720, date: Date(timeIntervalSinceReferenceDate: 815_000_000.5),
                                     isAutomaticRecurrence: true, servingScale: 1.5)
        let first = try SQLiteRecipeStore(path: path)
        SQLiteScheduledStepStore(file: first.file).add([step])
        try first.close()

        let second = try SQLiteRecipeStore(path: path)
        defer { try? second.close() }
        #expect(SQLiteScheduledStepStore(file: second.file).allSteps().map(\.data) == [step])
    }

    // MARK: Plans of own recipes

    private static func recipe(named name: String, in store: SQLiteRecipeStore) throws -> StoredRecipe {
        var content = RecipeStoreContract.bread()
        content.name = name
        return try store.add(content, firestoreId: nil, adjustedOn: nil, bakeHistoryFlag: false)
    }

    private static func step(_ recipeName: String, recipeID: String?, planID: UUID = UUID(), number: Double = 1) -> ScheduledStepData {
        ScheduledStepData(id: UUID(), planID: planID, recipeName: recipeName, instruction: "Schritt \(number)",
                          step: number, startTime: 0, duration: 10,
                          date: Date(timeIntervalSinceReferenceDate: 815_000_000 + number * 60),
                          isAutomaticRecurrence: false, servingScale: 1, recipeID: recipeID)
    }

    @Test("A step keeps the recipe it was planned from")
    func recipeIDRoundTrip() throws {
        let recipes = try SQLiteRecipeStore(path: nil)
        defer { try? recipes.close() }
        let brot = try Self.recipe(named: "Brot", in: recipes)
        let store = SQLiteScheduledStepStore(file: recipes.file)
        let planned = Self.step("Brot", recipeID: brot.id)
        let shared = Self.step("Öffentliches Brot", recipeID: nil, number: 2)
        store.add([planned, shared])
        #expect(store.allSteps().map(\.data) == [planned, shared])
    }

    @Test("Two recipes of the same name keep their plans apart")
    func sameName() throws {
        let recipes = try SQLiteRecipeStore(path: nil)
        defer { try? recipes.close() }
        let first = try Self.recipe(named: "Brot", in: recipes)
        let second = try Self.recipe(named: "Brot", in: recipes)
        let store = SQLiteScheduledStepStore(file: recipes.file)
        let other = Self.step("Brot", recipeID: second.id, number: 2)
        store.add([Self.step("Brot", recipeID: first.id), other])

        #expect(store.hasSteps(recipeID: first.id, name: "Brot"))
        #expect(store.steps(recipeID: second.id, name: "Brot").map(\.data) == [other])
        store.removeSteps(recipeID: first.id, name: "Brot")
        #expect(store.allSteps().map(\.data) == [other])
        #expect(!store.hasSteps(recipeID: first.id, name: "Brot"))
    }

    @Test("Steps without a recipe, or of a recipe gone, go by name")
    func byName() throws {
        let recipes = try SQLiteRecipeStore(path: nil)
        defer { try? recipes.close() }
        let gone = try Self.recipe(named: "Zopf", in: recipes)
        let zopf = try Self.recipe(named: "Zopf", in: recipes)
        try recipes.delete(id: gone.id)
        let store = SQLiteScheduledStepStore(file: recipes.file)
        store.add([Self.step("Zopf", recipeID: nil), Self.step("Zopf", recipeID: gone.id, number: 2),
                   Self.step("Kuchen", recipeID: nil, number: 3)])
        #expect(store.steps(recipeID: zopf.id, name: "Zopf").map(\.data.step) == [1, 2])
        #expect(!store.hasSteps(recipeID: zopf.id, name: "Brot"))
    }

    @Test("Renaming a recipe takes its plan and reservations along, not another's")
    func rename() throws {
        let recipes = try SQLiteRecipeStore(path: nil)
        defer { try? recipes.close() }
        let renamed = try Self.recipe(named: "Brot", in: recipes)
        let twin = try Self.recipe(named: "Brot", in: recipes)
        let store = SQLiteScheduledStepStore(file: recipes.file)
        let reservations = SQLitePantryReservationStore(file: recipes.file)
        let plan = UUID()
        let twinPlan = UUID()
        store.add([Self.step("Brot", recipeID: renamed.id, planID: plan),
                   Self.step("Brot", recipeID: twin.id, planID: twinPlan, number: 2)])
        _ = try reservations.add(planID: plan, recipeName: "Brot", itemID: "mehl", amount: 500, unit: .gram,
                                 planEnd: Date(timeIntervalSinceReferenceDate: 815_100_000))
        _ = try reservations.add(planID: twinPlan, recipeName: "Brot", itemID: "mehl", amount: 300, unit: .gram,
                                 planEnd: Date(timeIntervalSinceReferenceDate: 815_100_000))

        store.renameSteps(recipeID: renamed.id, from: "Brot", to: "Dinkelbrot")

        #expect(store.allSteps().map(\.data.recipeName) == ["Dinkelbrot", "Brot"])
        #expect(store.hasSteps(recipeID: renamed.id, name: "Dinkelbrot"))
        #expect(store.steps(recipeID: twin.id, name: "Brot").count == 1)
        let names = try reservations.reservations().map { "\($0.planID == plan ? "plan" : "twin"):\($0.recipeName)" }
        #expect(Set(names) == ["plan:Dinkelbrot", "twin:Brot"])
    }

    @Test("A step that went by name carries the recipe's id after a rename")
    func renameAdopts() throws {
        let recipes = try SQLiteRecipeStore(path: nil)
        defer { try? recipes.close() }
        let zopf = try Self.recipe(named: "Zopf", in: recipes)
        let store = SQLiteScheduledStepStore(file: recipes.file)
        store.add([Self.step("Zopf", recipeID: nil)])
        store.renameSteps(recipeID: zopf.id, from: "Zopf", to: "Hefezopf")
        #expect(store.allSteps().map(\.data.recipeID) == [zopf.id])
        #expect(store.allSteps().map(\.data.recipeName) == ["Hefezopf"])
    }
}
