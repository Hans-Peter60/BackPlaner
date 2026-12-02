//
//  InMemoryCosmeticStore.swift
//  BakePlannerCore
//
//  CarePlanner's materials, recipes and batches without a database, for
//  tests and previews.
//

import Foundation

public final class InMemoryCosmeticStore: CosmeticMaterialStore, CosmeticRecipeStore, CosmeticBatchStore, CosmeticStockStore,
    CosmeticTransactionalStore {

    /// Runs `work`; when it throws, everything is as before.
    public func atomically(_ work: () throws -> Void) throws {
        let before = (materialsByID, recipesByID, batchesByID, stockByID)
        do {
            try work()
        } catch {
            (materialsByID, recipesByID, batchesByID, stockByID) = before
            throw error
        }
    }

    private var materialsByID = [String: CosmeticMaterial]()
    private var recipesByID = [String: CosmeticRecipe]()
    private var batchesByID = [String: CosmeticBatch]()
    private var stockByID = [String: CosmeticStockItem]()

    public init(materials: [CosmeticMaterial] = [], recipes: [CosmeticRecipe] = [], batches: [CosmeticBatch] = []) {
        for material in materials { materialsByID[material.id] = material }
        for recipe in recipes { recipesByID[recipe.id] = recipe }
        for batch in batches { batchesByID[batch.id] = batch }
    }

    // MARK: Materials

    public func materials() throws -> [CosmeticMaterial] {
        materialsByID.values.sorted { CosmeticStoreOrder.byName(($0.name, $0.id), ($1.name, $1.id)) }
    }

    public func material(id: String) throws -> CosmeticMaterial? { materialsByID[id] }

    public func save(_ material: CosmeticMaterial) throws {
        guard material.isComplete else { throw CosmeticStoreError.incomplete }
        materialsByID[material.id] = material
    }

    public func deleteMaterial(id: String) throws { materialsByID[id] = nil }

    // MARK: Recipes

    public func recipes() throws -> [CosmeticRecipe] {
        recipesByID.values.sorted { CosmeticStoreOrder.byName(($0.name, $0.id), ($1.name, $1.id)) }
    }

    public func recipe(id: String) throws -> CosmeticRecipe? { recipesByID[id] }

    public func save(_ recipe: CosmeticRecipe) throws {
        guard recipe.isComplete else { throw CosmeticStoreError.incomplete }
        recipesByID[recipe.id] = recipe
    }

    public func deleteRecipe(id: String) throws { recipesByID[id] = nil }

    // MARK: Batches

    public func batches(recipeID: String?) throws -> [CosmeticBatch] {
        batchesByID.values.filter { recipeID == nil || $0.recipeID == recipeID }.sorted(by: CosmeticStoreOrder.newestFirst)
    }

    public func batch(id: String) throws -> CosmeticBatch? { batchesByID[id] }

    public func save(_ batch: CosmeticBatch) throws {
        guard batch.isComplete else { throw CosmeticStoreError.incomplete }
        batchesByID[batch.id] = batch
    }

    public func deleteBatch(id: String) throws { batchesByID[id] = nil }

    // MARK: Stock

    public func stockItems() throws -> [CosmeticStockItem] {
        stockByID.values.sorted(by: CosmeticStoreOrder.stock)
    }

    public func save(_ item: CosmeticStockItem) throws {
        guard item.isComplete else { throw CosmeticStoreError.incomplete }
        stockByID[item.id] = item
    }

    public func deleteStockItem(id: String) throws { stockByID[id] = nil }
}
