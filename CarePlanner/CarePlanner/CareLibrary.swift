//
//  CareLibrary.swift
//  CarePlanner
//
//  The raw materials, recipes and batches, loaded from the store once and
//  kept for the screens; every change goes to the store first and to the
//  lists after. On first launch the starter materials are added, once.
//

import BakePlannerCore
import CarePlannerStorage
import Foundation
import Observation

@Observable
@MainActor
final class CareLibrary {

    typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore

    private(set) var materials: [CosmeticMaterial] = []
    private(set) var recipes: [CosmeticRecipe] = []
    /// Newest first.
    private(set) var batches: [CosmeticBatch] = []
    /// The last failure of the store, for an alert.
    var lastError: String?
    /// Why nothing is being kept on disk, shown as a banner for as long as
    /// it is so; nil when the database file is in use.
    private(set) var storageWarning: String?

    private let store: Store

    static let starterSeededKey = "starterMaterialsSeeded"

    init(store: Store, seedStarterMaterials: Bool = true) {
        self.store = store
        reload()
        if seedStarterMaterials { seedStarterMaterialsOnce() }
    }

    /// The library on the app's database file in Application Support.
    static func onDisk() -> CareLibrary {
        do {
            let folder = URL.applicationSupportDirectory.appendingPathComponent("CarePlanner", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let store = try SQLiteCosmeticStore(path: folder.appendingPathComponent("careplanner.sqlite").path)
            return CareLibrary(store: store)
        } catch {
            // Without a file the app still runs; the data just do not keep.
            let library = CareLibrary(store: InMemoryCosmeticStore())
            if case CarePlannerDatabaseError.newerSchema = error {
                library.storageWarning = String(localized: "Die Daten stammen von einer neueren Version von CarePlanner. Bis die App aktualisiert ist, werden Änderungen nicht gesichert.")
            } else {
                library.storageWarning = String(localized: "Die Datenbank lässt sich nicht öffnen (\(error.localizedDescription)). Änderungen gehen beim Beenden der App verloren.")
            }
            return library
        }
    }

    func reload() {
        do {
            materials = try store.materials()
            recipes = try store.recipes()
            batches = try store.batches(recipeID: nil)
        } catch {
            lastError = error.localizedDescription
        }
    }

    var materialsByID: [String: CosmeticMaterial] {
        Dictionary(materials.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    var recipesByID: [String: CosmeticRecipe] {
        Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    func recipe(id: String) -> CosmeticRecipe? { recipes.first { $0.id == id } }

    /// Recipes that make something kept for other recipes (a fat phase).
    var intermediates: [CosmeticRecipe] { recipes.filter(\.isIntermediate) }

    // MARK: Changes

    @discardableResult
    func save(_ material: CosmeticMaterial) -> Bool {
        perform { try store.save(material) }
    }

    func deleteMaterial(id: String) {
        perform { try store.deleteMaterial(id: id) }
    }

    @discardableResult
    func save(_ recipe: CosmeticRecipe) -> Bool {
        perform { try store.save(recipe) }
    }

    func deleteRecipe(id: String) {
        perform { try store.deleteRecipe(id: id) }
    }

    // MARK: Batches

    /// Makes a batch of `recipe` now, draws its intermediates from stock and
    /// keeps both in one go; returns the draft (for the shortfall) or nil
    /// when it could not be kept.
    @discardableResult
    func makeBatch(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection, factor: Double) -> CosmeticBatchDraft? {
        let draft = CosmeticBatchMaking.make(recipe, selection, factor: factor, madeAt: .now, materials: materialsByID,
                                             recipes: recipesByID, stock: batches)
        let kept = perform {
            for source in draft.drawnBatches { try store.save(source) }
            try store.save(draft.batch)
        }
        guard kept else { return nil }
        CareReminders.shared.schedule(draft.batch)
        for source in draft.drawnBatches { CareReminders.shared.schedule(source) }
        return draft
    }

    @discardableResult
    func save(_ batch: CosmeticBatch) -> Bool {
        let kept = perform { try store.save(batch) }
        if kept { CareReminders.shared.schedule(batch) }
        return kept
    }

    /// Removes a batch; what it drew from stock goes back to the batches
    /// that are still there.
    func deleteBatch(id: String) {
        guard let batch = batches.first(where: { $0.id == id }) else { return }
        perform {
            for used in batch.usedBatches {
                guard var source = batches.first(where: { $0.id == used.batchID }), source.remainingGrams != nil else { continue }
                source.remainingGrams = (source.remainingGrams ?? 0) + used.grams
                try store.save(source)
            }
            try store.deleteBatch(id: id)
        }
        CareReminders.shared.cancel(batchID: id)
    }

    /// Recipes that use a material, so it is not removed unnoticed.
    func recipes(using materialID: String) -> [CosmeticRecipe] {
        recipes.filter { recipe in
            let positions = recipe.blocks.flatMap(\.positions) + recipe.preservations.flatMap(\.positions)
            return positions.contains { position in
                ([position] + position.alternatives.flatMap { $0 }).contains { $0.content == .material(id: materialID) }
            }
        }
    }

    // MARK: Helpers

    private func seedStarterMaterialsOnce() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.starterSeededKey) else { return }
        for material in CosmeticStarterMaterials.missing(from: materials) {
            try? store.save(material)
        }
        defaults.set(true, forKey: Self.starterSeededKey)
        reload()
    }

    @discardableResult
    private func perform(_ change: () throws -> Void) -> Bool {
        do {
            try change()
            reload()
            return true
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }
}
