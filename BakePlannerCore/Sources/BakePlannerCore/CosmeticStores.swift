//
//  CosmeticStores.swift
//  BakePlannerCore
//
//  Where the CarePlanner app keeps its raw materials, recipes and batches.
//  The protocols live in the core so the screens do not depend on a
//  database; CarePlannerStorage keeps them in SQLite, the in-memory stores
//  serve tests and previews. CarePlanner's data are its own: nothing here
//  touches BakePlanner's or CookPlanner's.
//

import Foundation

public enum CosmeticStoreError: LocalizedError, Equatable {
    /// An entry without a name or without an id cannot be kept.
    case incomplete
    /// The entry was written by a newer CarePlanner in a format this build
    /// does not know; it is left alone rather than read half-understood.
    case newerFormat(found: Int, supported: Int)
}

public protocol CosmeticMaterialStore {
    /// Every raw material, by name.
    func materials() throws -> [CosmeticMaterial]
    func material(id: String) throws -> CosmeticMaterial?
    /// Keeps the material: a new one is added, one with a known id replaced.
    func save(_ material: CosmeticMaterial) throws
    /// Removes the material. Nothing happens for an unknown id.
    func deleteMaterial(id: String) throws
}

public protocol CosmeticRecipeStore {
    /// Every recipe, by name.
    func recipes() throws -> [CosmeticRecipe]
    func recipe(id: String) throws -> CosmeticRecipe?
    /// Keeps the recipe whole: blocks, preservations and steps included.
    func save(_ recipe: CosmeticRecipe) throws
    /// Removes the recipe; its batches stay. Nothing happens for an unknown id.
    func deleteRecipe(id: String) throws
}

public protocol CosmeticBatchStore {
    /// The batches of one recipe, or all for nil, newest first.
    func batches(recipeID: String?) throws -> [CosmeticBatch]
    func batch(id: String) throws -> CosmeticBatch?
    func save(_ batch: CosmeticBatch) throws
    /// Removes the batch. Nothing happens for an unknown id.
    func deleteBatch(id: String) throws
}

extension CosmeticMaterial {
    /// A material can be kept when it has an id and a name.
    public var isComplete: Bool { !id.isEmpty && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}

extension CosmeticRecipe {
    public var isComplete: Bool { !id.isEmpty && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}

extension CosmeticBatch {
    public var isComplete: Bool { !id.isEmpty && !recipeID.isEmpty }
}

/// The order every store lists in, so in-memory and SQLite stores agree.
public enum CosmeticStoreOrder {

    /// By name as Finder sorts, then by id.
    public static func byName(_ lhs: (name: String, id: String), _ rhs: (name: String, id: String)) -> Bool {
        let order = lhs.name.localizedStandardCompare(rhs.name)
        return order == .orderedSame ? lhs.id < rhs.id : order == .orderedAscending
    }

    /// Newest first, then by id.
    public static func newestFirst(_ lhs: CosmeticBatch, _ rhs: CosmeticBatch) -> Bool {
        lhs.madeAt == rhs.madeAt ? lhs.id < rhs.id : lhs.madeAt > rhs.madeAt
    }
}

/// A store that can keep several writes as one: making a batch changes the
/// batch, the intermediates it drew from and the shelf – all or nothing.
public protocol CosmeticTransactionalStore: AnyObject {
    func atomically(_ work: () throws -> Void) throws
}

/// Where stirring days are kept until they are made.
public protocol CosmeticStirDayStore: AnyObject {
    func stirDays() throws -> [CosmeticStirDay]
    func save(_ day: CosmeticStirDay) throws
    func deleteStirDay(id: String) throws
}
