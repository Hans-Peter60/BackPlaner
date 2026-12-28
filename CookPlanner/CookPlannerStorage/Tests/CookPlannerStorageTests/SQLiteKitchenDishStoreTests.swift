//
//  SQLiteKitchenDishStoreTests.swift
//  CookPlannerStorageTests
//
//  The dish store contract, checked against SQLite: the same checks the
//  in-memory store passes in BakePlannerCore. Runs on the Mac (swift test).
//

import BakePlannerCore
import CookPlannerStorage
import SkipSQLPlus
import Foundation
import Testing

@Suite("Dish store contract: SQLite")
struct SQLiteKitchenDishStoreTests {

    @Test("Every check of the contract", arguments: KitchenDishStoreContract.checks.map(\.name))
    func contract(_ name: String) throws {
        let check = try #require(KitchenDishStoreContract.checks.first { $0.name == name })
        let store = try SQLiteKitchenDishStore(path: nil)
        defer { try? store.close() }
        try check.run(store)
    }

    @Test("Dishes stay in the database file when it is closed and opened again, steps and dependencies in order")
    func persistence() throws {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("dishes-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }

        let first = try SQLiteKitchenDishStore(path: path)
        for dish in KitchenSampleDishes.all { try first.save(dish) }
        let own = KitchenDishStoreContract.sampleDish()
        try first.save(own)
        try first.close()

        let second = try SQLiteKitchenDishStore(path: path)
        defer { try? second.close() }
        #expect(try second.dishes().count == KitchenSampleDishes.all.count + 1)
        for dish in KitchenSampleDishes.all + [own] {
            #expect(try second.dish(id: dish.id) == dish, "\(dish.name)")
        }
    }

    @Test("A failed save leaves the previous dish untouched")
    func atomicSave() throws {
        let store = try SQLiteKitchenDishStore(path: nil)
        defer { try? store.close() }
        let dish = KitchenDishStoreContract.sampleDish()
        try store.save(dish)
        var broken = dish
        broken.name = ""
        #expect(throws: KitchenDishStoreError.incomplete) { try store.save(broken) }
        #expect(try store.dish(id: dish.id) == dish)
    }

    @Test("A database file of a newer schema is refused with its own error, not opened")
    func newerSchema() throws {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("dishes-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }
        let store = try SQLiteKitchenDishStore(path: path)
        try store.save(KitchenDishStoreContract.sampleDish())
        try store.close()

        let raw = try SQLContext(path: path, flags: [.readWrite], configuration: .plus)
        raw.userVersion = Int64(CookPlannerDatabase.schemaVersion + 5)
        try raw.close()

        #expect(throws: CookPlannerDatabaseError.newerSchema(found: CookPlannerDatabase.schemaVersion + 5,
                                                             supported: CookPlannerDatabase.schemaVersion)) {
            try SQLiteKitchenDishStore(path: path)
        }
        // The file is untouched: the version is still the newer one.
        let check = try SQLContext(path: path, flags: [.readOnly], configuration: .plus)
        #expect(check.userVersion == Int64(CookPlannerDatabase.schemaVersion + 5))
        try check.close()
    }

    @Test("A database of schema 2 gains the menu column and keeps its dishes")
    func upgradeToMenus() throws {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("dishes-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }
        var dish = KitchenDishStoreContract.sampleDish()
        dish.tasks = dish.tasks.map { task in
            KitchenTask(id: task.id, name: task.name, component: task.component, hands: task.handsMinutes,
                        unattended: task.unattendedMinutes, station: task.station, after: task.after,
                        maxWait: task.maxWait, window: task.unattendedWindow, ovenTemperature: task.ovenTemperature,
                        ingredientIDs: task.ingredientIDs)
        }
        let store = try SQLiteKitchenDishStore(path: path)
        try store.save(dish)
        try store.close()

        // Back to how schema 2 left the file: no menu column, no fresh column.
        let raw = try SQLContext(path: path, flags: [.readWrite], configuration: .plus)
        try raw.exec(sql: "ALTER TABLE dish DROP COLUMN menu")
        try raw.exec(sql: "ALTER TABLE step DROP COLUMN fresh")
        raw.userVersion = 2
        try raw.close()

        let upgraded = try SQLiteKitchenDishStore(path: path)
        defer { try? upgraded.close() }
        #expect(try upgraded.dish(id: dish.id) == dish)
        var menu = dish
        menu.menu = KitchenMenuRecipe(courses: [.init(dishID: "a", parts: [], kind: "starter", label: "", gapAfterMinutes: 10)])
        try upgraded.save(menu)
        #expect(try upgraded.dish(id: dish.id)?.menu == menu.menu)
    }

    @Test("A database of schema 3 gains the steps' fresh column and keeps its dishes")
    func upgradeToFreshSteps() throws {
        let path = FileManager.default.temporaryDirectory
            .appendingPathComponent("dishes-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }
        let marked = KitchenDishStoreContract.sampleDish()
        let store = try SQLiteKitchenDishStore(path: path)
        try store.save(marked)
        try store.close()

        let raw = try SQLContext(path: path, flags: [.readWrite], configuration: .plus)
        try raw.exec(sql: "ALTER TABLE step DROP COLUMN fresh")
        raw.userVersion = 3
        try raw.close()

        let upgraded = try SQLiteKitchenDishStore(path: path)
        defer { try? upgraded.close() }
        let read = try #require(try upgraded.dish(id: marked.id))
        #expect(read.tasks.allSatisfy { $0.fresh == nil })
        #expect(read.tasks.map(\.id) == marked.tasks.map(\.id))
        try upgraded.save(marked)
        #expect(try upgraded.dish(id: marked.id) == marked)
    }
}
