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
    case material, recipe, batch, stock, stirDay

    var recordType: String {
        switch self {
        case .material: return "Material"
        case .recipe: return "Recipe"
        case .batch: return "Batch"
        case .stock: return "Stock"
        case .stirDay: return "StirDay"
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

final class SyncingCosmeticStore: CosmeticMaterialStore, CosmeticRecipeStore, CosmeticBatchStore, CosmeticStockStore,
    CosmeticTransactionalStore {

    typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore & CosmeticStockStore

    let base: Store
    /// Told of every save (`deleted` false) and removal through this store.
    var onChange: ((CareRecordKind, String, _ deleted: Bool) -> Void)?

    init(base: Store) {
        self.base = base
    }

    /// Changes made inside `atomically`, told to the sync only once kept.
    private var held: [(CareRecordKind, String, Bool)]?

    fileprivate func report(_ kind: CareRecordKind, _ id: String, deleted: Bool) {
        if held != nil { held?.append((kind, id, deleted)) } else { onChange?(kind, id, deleted) }
    }

    /// Several writes as one: all kept and then sent, or none of them.
    func atomically(_ work: () throws -> Void) throws {
        guard let transactional = base as? CosmeticTransactionalStore, held == nil else {
            try work()
            return
        }
        held = []
        do {
            try transactional.atomically(work)
        } catch {
            held = nil
            throw error
        }
        let changes = held ?? []
        held = nil
        for (kind, id, deleted) in changes { onChange?(kind, id, deleted) }
    }

    func materials() throws -> [CosmeticMaterial] { try base.materials() }
    func material(id: String) throws -> CosmeticMaterial? { try base.material(id: id) }
    func save(_ material: CosmeticMaterial) throws {
        try base.save(material)
        report(.material, material.id, deleted: false)
    }
    func deleteMaterial(id: String) throws {
        try base.deleteMaterial(id: id)
        report(.material, id, deleted: true)
    }

    func recipes() throws -> [CosmeticRecipe] { try base.recipes() }
    func recipe(id: String) throws -> CosmeticRecipe? { try base.recipe(id: id) }
    func save(_ recipe: CosmeticRecipe) throws {
        try base.save(recipe)
        report(.recipe, recipe.id, deleted: false)
    }
    func deleteRecipe(id: String) throws {
        try base.deleteRecipe(id: id)
        report(.recipe, id, deleted: true)
    }

    func batches(recipeID: String?) throws -> [CosmeticBatch] { try base.batches(recipeID: recipeID) }
    func batch(id: String) throws -> CosmeticBatch? { try base.batch(id: id) }
    func save(_ batch: CosmeticBatch) throws {
        try base.save(batch)
        report(.batch, batch.id, deleted: false)
    }
    func deleteBatch(id: String) throws {
        try base.deleteBatch(id: id)
        report(.batch, id, deleted: true)
    }

    func stockItems() throws -> [CosmeticStockItem] { try base.stockItems() }
    func save(_ item: CosmeticStockItem) throws {
        try base.save(item)
        report(.stock, item.id, deleted: false)
    }
    func deleteStockItem(id: String) throws {
        try base.deleteStockItem(id: id)
        report(.stock, id, deleted: true)
    }
}

extension SyncingCosmeticStore: CosmeticStirDayStore {
    private var days: CosmeticStirDayStore? { base as? CosmeticStirDayStore }

    func stirDays() throws -> [CosmeticStirDay] { try days?.stirDays() ?? [] }
    func save(_ day: CosmeticStirDay) throws {
        try days?.save(day)
        report(.stirDay, day.id, deleted: false)
    }
    func deleteStirDay(id: String) throws {
        try days?.deleteStirDay(id: id)
        report(.stirDay, id, deleted: true)
    }
}
