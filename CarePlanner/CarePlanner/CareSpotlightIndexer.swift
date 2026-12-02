//
//  CareSpotlightIndexer.swift
//  CarePlanner
//
//  Keeps the recipes in the app's Spotlight index as RecipeEntity items:
//  all of them once per launch, and again whenever the library reloaded —
//  a save, a delete, a recipe from iCloud. Recipes that are gone leave the
//  index too; the ids indexed last time are kept in UserDefaults for that.
//  Changes come in bursts (a backup saves every recipe), so the pass runs
//  two seconds after the last one.
//

import AppIntents
import BakePlannerCore
import CoreSpotlight
import Foundation
import os

@MainActor
final class CareSpotlightIndexer {

    static let shared = CareSpotlightIndexer()

    /// A named index, as Apple asks for in production.
    static let indexName = "CarePlannerRecipes"
    private static let indexedIDsKey = "spotlight.indexedRecipeIDs"
    private static let log = Logger(subsystem: "de.hpm64625.CarePlanner", category: "spotlight")

    private var pendingPass: Task<Void, Never>?
    /// What the index last got, so a save that changes no recipe (a batch,
    /// the stock) does not read every photo again.
    private var lastSignature: Int?

    private init() {}

    /// Indexes every recipe shortly; called at launch and after every change.
    func schedulePass() {
        pendingPass?.cancel()
        pendingPass = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard !Task.isCancelled else { return }
            do {
                try await self?.indexAll()
            } catch {
                Self.log.error("Spotlight: recipes could not be indexed: \(error.localizedDescription)")
            }
        }
    }

    /// Every recipe into the index, recipes that are gone out of it.
    func indexAll() async throws {
        guard let library = CareLibrary.current else { return }
        var hasher = Hasher()
        hasher.combine(library.recipes)
        hasher.combine(library.materials.map(\.name))
        let signature = hasher.finalize()
        guard signature != lastSignature else { return }
        let entities = library.recipes.map { RecipeEntity(recipe: $0, library: library, withThumbnail: true) }
        let index = CSSearchableIndex(name: Self.indexName)
        let current = Set(entities.map(\.id))
        let previous = Set(UserDefaults.standard.stringArray(forKey: Self.indexedIDsKey) ?? [])
        let gone = Array(previous.subtracting(current))
        if !gone.isEmpty {
            try await index.deleteAppEntities(identifiedBy: gone, ofType: RecipeEntity.self)
        }
        if !entities.isEmpty {
            try await index.indexAppEntities(entities)
        }
        UserDefaults.standard.set(Array(current), forKey: Self.indexedIDsKey)
        lastSignature = signature
        Self.log.info("Spotlight: \(entities.count) recipes indexed, \(gone.count) removed")
    }
}
