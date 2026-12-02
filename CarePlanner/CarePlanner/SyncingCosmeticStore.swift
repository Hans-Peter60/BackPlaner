//
//  SyncingCosmeticStore.swift
//  CarePlanner
//
//  The store the library works on: it hands every call to the SQLite store
//  and reports each save and removal to the iCloud sync (CareSync), so no
//  change in the app can forget to travel. What other devices changed is
//  written to `base` directly and so is not sent back.
//

import BakePlannerCore
import Foundation

/// The four kinds of entries CarePlanner keeps in step across devices,
/// with the prefix of their CloudKit record names.
enum CareRecordKind: String, CaseIterable {
    case material, recipe, batch, stock

    var recordType: String {
        switch self {
        case .material: return "Material"
        case .recipe: return "Recipe"
        case .batch: return "Batch"
        case .stock: return "Stock"
        }
    }

    func recordName(_ id: String) -> String { "\(rawValue)-\(id)" }

    /// The kind and id of a record name, nil for one this build does not know.
    static func parse(_ name: String) -> (CareRecordKind, String)? {
        for kind in allCases where name.hasPrefix(kind.rawValue + "-") {
            return (kind, String(name.dropFirst(kind.rawValue.count + 1)))
        }
        return nil
    }
}

final class SyncingCosmeticStore: CosmeticMaterialStore, CosmeticRecipeStore, CosmeticBatchStore, CosmeticStockStore {

    typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore & CosmeticStockStore

    let base: Store
    /// Told of every save (`deleted` false) and removal through this store.
    var onChange: ((CareRecordKind, String, _ deleted: Bool) -> Void)?

    init(base: Store) {
        self.base = base
    }

    func materials() throws -> [CosmeticMaterial] { try base.materials() }
    func material(id: String) throws -> CosmeticMaterial? { try base.material(id: id) }
    func save(_ material: CosmeticMaterial) throws {
        try base.save(material)
        onChange?(.material, material.id, false)
    }
    func deleteMaterial(id: String) throws {
        try base.deleteMaterial(id: id)
        onChange?(.material, id, true)
    }

    func recipes() throws -> [CosmeticRecipe] { try base.recipes() }
    func recipe(id: String) throws -> CosmeticRecipe? { try base.recipe(id: id) }
    func save(_ recipe: CosmeticRecipe) throws {
        try base.save(recipe)
        onChange?(.recipe, recipe.id, false)
    }
    func deleteRecipe(id: String) throws {
        try base.deleteRecipe(id: id)
        onChange?(.recipe, id, true)
    }

    func batches(recipeID: String?) throws -> [CosmeticBatch] { try base.batches(recipeID: recipeID) }
    func batch(id: String) throws -> CosmeticBatch? { try base.batch(id: id) }
    func save(_ batch: CosmeticBatch) throws {
        try base.save(batch)
        onChange?(.batch, batch.id, false)
    }
    func deleteBatch(id: String) throws {
        try base.deleteBatch(id: id)
        onChange?(.batch, id, true)
    }

    func stockItems() throws -> [CosmeticStockItem] { try base.stockItems() }
    func save(_ item: CosmeticStockItem) throws {
        try base.save(item)
        onChange?(.stock, item.id, false)
    }
    func deleteStockItem(id: String) throws {
        try base.deleteStockItem(id: id)
        onChange?(.stock, id, true)
    }
}
