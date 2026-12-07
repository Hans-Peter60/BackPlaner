//
//  CosmeticBackup.swift
//  BakePlannerCore
//
//  CremePlanner's backup file (.cremeplanner): raw materials, recipes,
//  batches, the shelf and the shopping list as one JSON document with a
//  format number. Only CarePlanner reads it; baking and cooking backups
//  stay in their own apps. Restoring merges: what the store has stays as
//  it is, what only the file has is added, so restoring twice adds nothing.
//

import Foundation

public struct CosmeticBackup: Equatable, Sendable, Codable {

    /// One raw material to buy.
    public struct ShoppingEntry: Equatable, Sendable, Codable {
        public var materialID: String
        public var grams: Double?

        public init(materialID: String, grams: Double?) {
            self.materialID = materialID
            self.grams = grams
        }
    }

    /// The format this build writes. Raise it only with a way to read the
    /// older files; a newer file is refused, not read half-understood.
    public static let currentFormat = 1
    /// Marks the file as CarePlanner's, so another app's JSON is not taken for one.
    /// The app's mark inside the file, from its working title; it stays
    /// so that files written before the app was named CremePlanner read.
    public static let appName = "CarePlanner"
    /// The files' extension; `.careplanner` files from before still open.
    public static let fileExtension = "cremeplanner"

    public var format: Int
    public var app: String
    public var exportedAt: Date
    public var materials: [CosmeticMaterial]
    public var recipes: [CosmeticRecipe]
    public var batches: [CosmeticBatch]
    public var stock: [CosmeticStockItem]
    public var shoppingList: [ShoppingEntry]
    /// The photos of recipes and batches by file name, as JPEG; nil in
    /// backups made before photos existed.
    public var photos: [String: Data]?

    public init(exportedAt: Date, materials: [CosmeticMaterial], recipes: [CosmeticRecipe], batches: [CosmeticBatch],
                stock: [CosmeticStockItem], shoppingList: [ShoppingEntry] = [], photos: [String: Data]? = nil) {
        self.format = Self.currentFormat
        self.app = Self.appName
        self.exportedAt = exportedAt
        self.materials = materials
        self.recipes = recipes
        self.batches = batches
        self.stock = stock
        self.shoppingList = shoppingList
        self.photos = photos
    }

    public enum ReadError: Error, Equatable {
        /// Not a CarePlanner backup (another app's file, or not JSON at all).
        case notABackup
        /// Written by a newer CarePlanner.
        case newerFormat(found: Int, supported: Int)
    }

    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        // Dates as seconds since 2001, as in the database: ISO 8601 would
        // drop the fractions of a second and a restored batch would differ.
        return try encoder.encode(self)
    }

    public static func decode(_ data: Data) throws -> CosmeticBackup {
        // The head first: a newer file may not decode as this build's type.
        struct Head: Decodable { var format: Int?; var app: String? }
        let decoder = JSONDecoder()
        guard let head = try? decoder.decode(Head.self, from: data), head.app == appName, let format = head.format else {
            throw ReadError.notABackup
        }
        guard format <= currentFormat else { throw ReadError.newerFormat(found: format, supported: currentFormat) }
        do {
            return try decoder.decode(CosmeticBackup.self, from: data)
        } catch {
            throw ReadError.notABackup
        }
    }

    /// The file name for a backup made on `date`: "CremePlanner 2026-12-01.cremeplanner".
    public static func fileName(for date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "CremePlanner %04d-%02d-%02d.\(fileExtension)", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }
}

/// What a restore added.
public struct CosmeticRestoreResult: Equatable, Sendable {
    public var materials = 0
    public var recipes = 0
    public var batches = 0
    public var stock = 0

    public var isEmpty: Bool { materials + recipes + batches + stock == 0 }

    public init(materials: Int = 0, recipes: Int = 0, batches: Int = 0, stock: Int = 0) {
        self.materials = materials
        self.recipes = recipes
        self.batches = batches
        self.stock = stock
    }
}

public enum CosmeticRestore {

    public typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore & CosmeticStockStore

    /// Adds what only the backup has; entries the store knows by id stay
    /// as they are.
    @discardableResult
    public static func merge(_ backup: CosmeticBackup, into store: Store) throws -> CosmeticRestoreResult {
        var result = CosmeticRestoreResult()
        let materialIDs = Set(try store.materials().map(\.id))
        for material in backup.materials where !materialIDs.contains(material.id) && material.isComplete {
            try store.save(material)
            result.materials += 1
        }
        let recipeIDs = Set(try store.recipes().map(\.id))
        for recipe in backup.recipes where !recipeIDs.contains(recipe.id) && recipe.isComplete {
            try store.save(recipe)
            result.recipes += 1
        }
        let batchIDs = Set(try store.batches(recipeID: nil).map(\.id))
        for batch in backup.batches where !batchIDs.contains(batch.id) && batch.isComplete {
            try store.save(batch)
            result.batches += 1
        }
        let stockIDs = Set(try store.stockItems().map(\.id))
        for item in backup.stock where !stockIDs.contains(item.id) && item.isComplete {
            try store.save(item)
            result.stock += 1
        }
        return result
    }

    /// The backup of everything in the store.
    public static func backup(of store: Store, shoppingList: [CosmeticBackup.ShoppingEntry] = [],
                              photo: (String) -> Data? = { _ in nil }, now: Date = Date()) throws -> CosmeticBackup {
        let recipes = try store.recipes()
        let batches = try store.batches(recipeID: nil)
        var photos: [String: Data] = [:]
        for id in recipes.compactMap(\.photoID) + batches.compactMap(\.photoID) {
            if let data = photo(id) { photos[id] = data }
        }
        return CosmeticBackup(exportedAt: now, materials: try store.materials(), recipes: recipes, batches: batches,
                              stock: try store.stockItems(), shoppingList: shoppingList, photos: photos.isEmpty ? nil : photos)
    }
}
