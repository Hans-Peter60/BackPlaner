//
//  SQLiteCosmeticStoreTests.swift
//  CarePlannerStorageTests
//
//  The CarePlanner store contract, checked against SQLite: the same checks
//  the in-memory store passes in BakePlannerCore. Runs on the Mac (swift test).
//

import BakePlannerCore
@testable import CarePlannerStorage
import SkipSQLPlus
import Foundation
import Testing

@Suite("CarePlanner store contract: SQLite")
struct SQLiteCosmeticStoreTests {

    @Test("Every check of the contract", arguments: CosmeticStoreContract.checks.map(\.name))
    func contract(_ name: String) throws {
        let check = try #require(CosmeticStoreContract.checks.first { $0.name == name })
        let store = try SQLiteCosmeticStore(path: nil)
        defer { try? store.close() }
        try check.run(store)
    }

    @Test("Entries stay in the database file when it is closed and opened again")
    func persistence() throws {
        let path = FileManager.default.temporaryDirectory.appendingPathComponent("care-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }

        let first = try SQLiteCosmeticStore(path: path)
        try first.save(CosmeticStoreContract.sampleMaterial())
        try first.save(CosmeticStoreContract.sampleFatPhase())
        try first.save(CosmeticStoreContract.sampleRecipe())
        try first.save(CosmeticStoreContract.sampleBatch())
        try first.close()

        let second = try SQLiteCosmeticStore(path: path)
        defer { try? second.close() }
        #expect(try second.materials() == [CosmeticStoreContract.sampleMaterial()])
        #expect(try second.recipe(id: CosmeticStoreContract.sampleRecipe().id) == CosmeticStoreContract.sampleRecipe())
        #expect(try second.recipes().count == 2)
        #expect(try second.batches(recipeID: "creme") == [CosmeticStoreContract.sampleBatch()])
    }

    @Test("A file of a newer schema is refused, not opened half-understood")
    func newerSchema() throws {
        let path = FileManager.default.temporaryDirectory.appendingPathComponent("care-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }
        let raw = try SQLContext(path: path, flags: [.create, .readWrite], configuration: .plus)
        try raw.exec(sql: "PRAGMA user_version = \(CarePlannerDatabase.schemaVersion + 1)")
        try raw.close()
        #expect(throws: CarePlannerDatabaseError.newerSchema(found: CarePlannerDatabase.schemaVersion + 1,
                                                             supported: CarePlannerDatabase.schemaVersion)) {
            _ = try SQLiteCosmeticStore(path: path)
        }
    }

    @Test("A document of a newer format is refused when read, and the others still read")
    func newerFormat() throws {
        let path = FileManager.default.temporaryDirectory.appendingPathComponent("care-\(UUID().uuidString).sqlite").path
        defer { try? FileManager.default.removeItem(atPath: path) }
        let store = try SQLiteCosmeticStore(path: path)
        try store.save(CosmeticStoreContract.sampleRecipe())
        try store.save(CosmeticStoreContract.sampleFatPhase())
        try store.close()

        let raw = try SQLContext(path: path, flags: [.readWrite], configuration: .plus)
        try raw.exec(sql: "UPDATE recipe SET format = ? WHERE id = ?",
                     parameters: [.long(Int64(SQLiteCosmeticStore.documentFormat + 1)), .text("creme")])
        try raw.close()

        let reopened = try SQLiteCosmeticStore(path: path)
        defer { try? reopened.close() }
        #expect(throws: CosmeticStoreError.newerFormat(found: SQLiteCosmeticStore.documentFormat + 1,
                                                       supported: SQLiteCosmeticStore.documentFormat)) {
            _ = try reopened.recipe(id: "creme")
        }
        #expect(try reopened.recipe(id: "fett") == CosmeticStoreContract.sampleFatPhase())
    }
}

@Suite("CarePlanner store: robust against bad rows and failed writes")
struct SQLiteCosmeticStoreRobustnessTests {

    struct Stop: Error {}

    @Test("A row from a later build is skipped; the others still read")
    func laterRow() throws {
        let store = try SQLiteCosmeticStore(path: nil)
        defer { try? store.close() }
        try store.save(CosmeticStoreContract.sampleMaterial())
        try store.file.context.exec(sql: "INSERT INTO material (id, name, category, format, body) VALUES ('later', 'X', 'oil', 99, '{}')")
        #expect(try store.materials() == [CosmeticStoreContract.sampleMaterial()])
    }

    @Test("Writes in a transaction that fails are all undone")
    func rollback() throws {
        let store = try SQLiteCosmeticStore(path: nil)
        defer { try? store.close() }
        #expect(throws: Stop.self) {
            try store.atomically {
                try store.save(CosmeticStoreContract.sampleMaterial())
                throw Stop()
            }
        }
        #expect(try store.materials().isEmpty)
    }
}

@Suite("CarePlanner store: stirring days")
struct SQLiteStirDayTests {

    @Test("A stirring day is kept, replaced and removed; the schema went to 3")
    func stirDays() throws {
        let store = try SQLiteCosmeticStore(path: nil)
        defer { try? store.close() }
        #expect(CarePlannerDatabase.schemaVersion == 3)
        var day = CosmeticStirDay(id: "d", createdAt: Date(timeIntervalSinceReferenceDate: 1000),
                                  entries: [.init(id: "e", recipeID: "cream", factor: 2)])
        try store.save(day)
        day.entries.append(.init(id: "f", recipeID: "fat", factor: 0.5, isAutomatic: true))
        try store.save(day)
        #expect(try store.stirDays() == [day])
        try store.deleteStirDay(id: "d")
        #expect(try store.stirDays().isEmpty)
    }
}
