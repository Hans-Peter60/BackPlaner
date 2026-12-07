//
//  SQLiteCosmeticStore.swift
//  CarePlannerStorage
//
//  CarePlanner's raw materials, recipes and batches kept in SQLite — the
//  CosmeticMaterialStore, CosmeticRecipeStore, CosmeticBatchStore and
//  CosmeticStockStore of the app, on the tables of CarePlannerDatabase. Each entry is written whole
//  as a JSON document; a document in a newer format than this build knows
//  is refused when read, never overwritten by accident.
//

import BakePlannerCore
import Foundation
import SkipSQLPlus

public final class SQLiteCosmeticStore: CosmeticMaterialStore, CosmeticRecipeStore, CosmeticBatchStore, CosmeticStockStore,
    CosmeticTransactionalStore, CosmeticStirDayStore {

    /// The format of the JSON documents this build writes. Raise it only
    /// with a way to read the older documents.
    public static let documentFormat = 1

    public let file: CarePlannerDatabase
    private var database: SQLContext { file.context }

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }()
    private let decoder = JSONDecoder()

    /// The store on the database file at `path`, created when missing; in
    /// memory only for `nil`.
    public convenience init(path: String?) throws {
        self.init(file: try CarePlannerDatabase(path: path))
    }

    public init(file: CarePlannerDatabase) {
        self.file = file
    }

    public func close() throws {
        try file.close()
    }

    /// Several writes as one transaction.
    public func atomically(_ work: () throws -> Void) throws {
        try file.atomically(work)
    }

    /// Reads every row it can. One that cannot be read (damaged, or from a
    /// later build) is left in the file untouched and missing from the
    /// list, instead of emptying the whole list.
    private func readAll<T: Decodable>(_ type: T.Type, _ rows: [[SQLValue]]) -> [T] {
        rows.compactMap { try? decode(type, $0) }
    }

    // MARK: Materials

    public func materials() throws -> [CosmeticMaterial] {
        readAll(CosmeticMaterial.self, try database.selectAll(sql: "SELECT format, body FROM material"))
            .sorted { CosmeticStoreOrder.byName(($0.name, $0.id), ($1.name, $1.id)) }
    }

    public func material(id: String) throws -> CosmeticMaterial? {
        try database.selectAll(sql: "SELECT format, body FROM material WHERE id = ?", parameters: [.text(id)])
            .first.map { try decode(CosmeticMaterial.self, $0) }
    }

    public func save(_ material: CosmeticMaterial) throws {
        guard material.isComplete else { throw CosmeticStoreError.incomplete }
        try database.exec(sql: "INSERT OR REPLACE INTO material (id, name, category, format, body) VALUES (?, ?, ?, ?, ?)",
                          parameters: [.text(material.id), .text(material.name), .text(material.category.rawValue),
                                       .long(Int64(Self.documentFormat)), .text(try encode(material))])
    }

    public func deleteMaterial(id: String) throws {
        try database.exec(sql: "DELETE FROM material WHERE id = ?", parameters: [.text(id)])
    }

    // MARK: Recipes

    public func recipes() throws -> [CosmeticRecipe] {
        readAll(CosmeticRecipe.self, try database.selectAll(sql: "SELECT format, body FROM recipe"))
            .sorted { CosmeticStoreOrder.byName(($0.name, $0.id), ($1.name, $1.id)) }
    }

    public func recipe(id: String) throws -> CosmeticRecipe? {
        try database.selectAll(sql: "SELECT format, body FROM recipe WHERE id = ?", parameters: [.text(id)])
            .first.map { try decode(CosmeticRecipe.self, $0) }
    }

    public func save(_ recipe: CosmeticRecipe) throws {
        guard recipe.isComplete else { throw CosmeticStoreError.incomplete }
        try database.exec(sql: """
            INSERT OR REPLACE INTO recipe (id, name, product_type, is_intermediate, format, body) VALUES (?, ?, ?, ?, ?, ?)
            """, parameters: [.text(recipe.id), .text(recipe.name), .text(recipe.productType.rawValue),
                              .long(recipe.isIntermediate ? 1 : 0), .long(Int64(Self.documentFormat)), .text(try encode(recipe))])
    }

    public func deleteRecipe(id: String) throws {
        try database.exec(sql: "DELETE FROM recipe WHERE id = ?", parameters: [.text(id)])
    }

    // MARK: Batches

    public func batches(recipeID: String?) throws -> [CosmeticBatch] {
        let rows: [[SQLValue]]
        if let recipeID {
            rows = try database.selectAll(sql: "SELECT format, body FROM batch WHERE recipe_id = ?", parameters: [.text(recipeID)])
        } else {
            rows = try database.selectAll(sql: "SELECT format, body FROM batch")
        }
        return readAll(CosmeticBatch.self, rows).sorted(by: CosmeticStoreOrder.newestFirst)
    }

    public func batch(id: String) throws -> CosmeticBatch? {
        try database.selectAll(sql: "SELECT format, body FROM batch WHERE id = ?", parameters: [.text(id)])
            .first.map { try decode(CosmeticBatch.self, $0) }
    }

    public func save(_ batch: CosmeticBatch) throws {
        guard batch.isComplete else { throw CosmeticStoreError.incomplete }
        try database.exec(sql: """
            INSERT OR REPLACE INTO batch (id, recipe_id, made_at, best_before, format, body) VALUES (?, ?, ?, ?, ?, ?)
            """, parameters: [.text(batch.id), .text(batch.recipeID), .real(batch.madeAt.timeIntervalSinceReferenceDate),
                              .real(batch.bestBefore.timeIntervalSinceReferenceDate), .long(Int64(Self.documentFormat)),
                              .text(try encode(batch))])
    }

    public func deleteBatch(id: String) throws {
        try database.exec(sql: "DELETE FROM batch WHERE id = ?", parameters: [.text(id)])
    }

    // MARK: Stock

    public func stockItems() throws -> [CosmeticStockItem] {
        readAll(CosmeticStockItem.self, try database.selectAll(sql: "SELECT format, body FROM stock"))
            .sorted(by: CosmeticStoreOrder.stock)
    }

    public func save(_ item: CosmeticStockItem) throws {
        guard item.isComplete else { throw CosmeticStoreError.incomplete }
        try database.exec(sql: "INSERT OR REPLACE INTO stock (id, material_id, best_before, format, body) VALUES (?, ?, ?, ?, ?)",
                          parameters: [.text(item.id), .text(item.materialID),
                                       item.bestBefore.map { SQLValue.real($0.timeIntervalSinceReferenceDate) } ?? SQLValue.null,
                                       .long(Int64(Self.documentFormat)), .text(try encode(item))])
    }

    public func deleteStockItem(id: String) throws {
        try database.exec(sql: "DELETE FROM stock WHERE id = ?", parameters: [.text(id)])
    }

    // MARK: Stirring days

    public func stirDays() throws -> [CosmeticStirDay] {
        readAll(CosmeticStirDay.self, try database.selectAll(sql: "SELECT format, body FROM stirday ORDER BY created_at DESC"))
    }

    public func save(_ day: CosmeticStirDay) throws {
        try database.exec(sql: "INSERT OR REPLACE INTO stirday (id, created_at, format, body) VALUES (?, ?, ?, ?)",
                          parameters: [.text(day.id), .real(day.createdAt.timeIntervalSinceReferenceDate),
                                       .long(Int64(Self.documentFormat)), .text(try encode(day))])
    }

    public func deleteStirDay(id: String) throws {
        try database.exec(sql: "DELETE FROM stirday WHERE id = ?", parameters: [.text(id)])
    }

    // MARK: Documents

    private func encode<T: Encodable>(_ value: T) throws -> String {
        String(decoding: try encoder.encode(value), as: UTF8.self)
    }

    /// The entry in a row of (format, body).
    private func decode<T: Decodable>(_ type: T.Type, _ row: [SQLValue]) throws -> T {
        let format = Int(row[0].longValue ?? 0)
        guard format <= Self.documentFormat else {
            throw CosmeticStoreError.newerFormat(found: format, supported: Self.documentFormat)
        }
        return try decoder.decode(type, from: Data((row[1].textValue ?? "").utf8))
    }
}
