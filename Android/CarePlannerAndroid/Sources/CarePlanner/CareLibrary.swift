import BakePlannerCore
import CarePlannerStorage
import Foundation
import Observation
import SkipFuse

/// CremePlanner's raw materials, recipes, batches and shelf on Android:
/// loaded from the SQLite file once (CarePlannerStorage, the iPhone's
/// store) and kept for the screens; every change goes to the store first
/// and to the lists after, as on the iPhone (CareLibrary.swift there). No
/// iCloud here: the data stay on the phone, a backup file carries them.
/// The shopping list and the "starter materials added" mark live in the
/// settings file (UserDefaults does not keep on Android).
@Observable
@MainActor
final class CareLibrary {

    typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore & CosmeticStockStore

    private(set) var materials: [CosmeticMaterial] = [] {
        didSet { materialsByID = Dictionary(materials.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first }) }
    }
    private(set) var recipes: [CosmeticRecipe] = [] {
        didSet { recipesByID = Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first }) }
    }
    /// Newest first.
    private(set) var batches: [CosmeticBatch] = []
    private(set) var stockItems: [CosmeticStockItem] = []
    /// Stirring days planned and not yet made, newest first.
    private(set) var stirDays: [CosmeticStirDay] = []
    /// Raw materials to buy, in the order they were added.
    private(set) var shoppingList: [CareShoppingEntry] = []
    /// The last failure of the store, for an alert.
    var lastError: String?
    /// Why nothing is being kept on disk; nil when the database file is in use.
    private(set) var storageWarning: String?

    /// The store; CareTransfer.swift reads it for the backup.
    private(set) var store: Store = InMemoryCosmeticStore()
    private var isLoaded = false

    nonisolated static let starterSeededKey = "starterMaterialsSeeded"
    nonisolated static let shoppingListKey = "shoppingList"

    /// Opens the database and reads everything; harmless to call again.
    func load() {
        guard !isLoaded else { return }
        isLoaded = true
        do {
            let folder = URL.applicationSupportDirectory
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            store = try SQLiteCosmeticStore(path: folder.appendingPathComponent("careplanner.sqlite").path)
        } catch {
            // Without a file the app still runs; the data just do not keep.
            if case CarePlannerDatabaseError.newerSchema = error {
                storageWarning = String(localized: "Die Daten stammen von einer neueren Version von CremePlanner. Bis die App aktualisiert ist, werden Änderungen nicht gesichert.", bundle: .module)
            } else {
                storageWarning = String(localized: "Die Datenbank lässt sich nicht öffnen (\(error.localizedDescription /*%@*/)). Änderungen gehen beim Beenden der App verloren.", bundle: .module)
            }
            logger.error("could not open the database: \(error)")
        }
        shoppingList = CareShoppingEntry.load()
        reload()
        seedStarterMaterialsOnce()
    }

    func reload() {
        do {
            materials = try store.materials()
            recipes = try store.recipes()
            batches = try store.batches(recipeID: nil)
            stockItems = try store.stockItems()
            stirDays = try (store as? CosmeticStirDayStore)?.stirDays() ?? []
        } catch {
            lastError = error.localizedDescription
        }
        rescheduleRemindersIfChanged()
    }

    /// What each batch and shelf reminder was last set for, by reminder
    /// key, kept in a file so a start does not set them all again: setting
    /// some 300 alarms one by one held the main thread for seconds at
    /// every start and after every change. Only reminders whose batch or
    /// item changed are set again; those whose batch or item went are
    /// cancelled; a switch in Einstellungen sets them all.
    private var reminderSignatures: [String: String]?

    private static var reminderSignaturesURL: URL {
        URL.applicationSupportDirectory.appendingPathComponent("CarePlanner/reminder-signatures.json")
    }

    private func rescheduleRemindersIfChanged() {
        let names = materialsByID
        var current: [String: String] = [
            "settings": "\(CareSettings.batchReminders)\(CareSettings.stockReminders)\(CareSettings.observationReminders)",
        ]
        for batch in batches {
            current["batch." + batch.id] = "\(batch.bestBefore.timeIntervalSince1970):\(batch.isUsedUp):\(batch.recipeName):\(batch.observations.count)"
        }
        for item in stockItems {
            current["stock." + item.id] = "\(item.grams):\(item.bestBefore?.timeIntervalSince1970 ?? 0):\(names[item.materialID]?.name ?? "")"
        }
        let previous = reminderSignatures ?? (try? Data(contentsOf: Self.reminderSignaturesURL))
            .flatMap { try? JSONDecoder().decode([String: String].self, from: $0) } ?? [:]
        guard current != previous else {
            reminderSignatures = current
            return
        }
        if previous["settings"] != current["settings"] {
            CareReminders.rescheduleAll(batches: batches, stock: stockItems, materials: names)
        } else {
            for batch in batches where previous["batch." + batch.id] != current["batch." + batch.id] {
                CareReminders.schedule(batch)
            }
            for item in stockItems where previous["stock." + item.id] != current["stock." + item.id] {
                CareReminders.schedule(item, materialName: names[item.materialID]?.name ?? "")
            }
            for key in previous.keys where current[key] == nil {
                if key.hasPrefix("batch.") {
                    CareReminders.cancel(batchID: String(key.dropFirst("batch.".count)))
                } else if key.hasPrefix("stock.") {
                    CareReminders.cancel(stockItemID: String(key.dropFirst("stock.".count)))
                }
            }
        }
        reminderSignatures = current
        if let data = try? JSONEncoder().encode(current) {
            try? FileManager.default.createDirectory(at: Self.reminderSignaturesURL.deletingLastPathComponent(),
                                                     withIntermediateDirectories: true)
            try? data.write(to: Self.reminderSignaturesURL, options: .atomic)
        }
    }

    /// After a switch in Einstellungen.
    func rescheduleReminders() {
        reminderSignatures = ["settings": ""]
        rescheduleRemindersIfChanged()
    }

    /// Kept with the lists rather than built on each use: every row of the
    /// editor and the recipe page asks for them, many times a redraw.
    private(set) var materialsByID: [String: CosmeticMaterial] = [:]
    private(set) var recipesByID: [String: CosmeticRecipe] = [:]

    func recipe(id: String) -> CosmeticRecipe? { recipes.first { $0.id == id } }

    // MARK: Changes

    @discardableResult
    func save(_ material: CosmeticMaterial) -> Bool {
        perform { try store.save(material) }
    }

    /// Removes a raw material with its stock items and its line on the
    /// shopping list, which would otherwise stay without a name.
    func deleteMaterial(id: String) {
        let items = stockItems(of: id)
        let deleted = performAtomically {
            for item in items { try store.deleteStockItem(id: item.id) }
            try store.deleteMaterial(id: id)
        }
        if deleted { removeFromShoppingList(materialID: id) }
    }

    /// Recipes that use `recipeID` as an intermediate (a fat phase).
    func recipes(usingIntermediate recipeID: String) -> [CosmeticRecipe] {
        recipes.filter { recipe in
            recipe.id != recipeID && recipe.allPositions.contains { $0.content == .intermediate(recipeID: recipeID) }
        }
    }

    /// Recipes that use a material, so it is not removed unnoticed.
    func recipes(using materialID: String) -> [CosmeticRecipe] {
        recipes.filter { $0.uses(materialID: materialID) }
    }

    @discardableResult
    func save(_ recipe: CosmeticRecipe) -> Bool {
        perform { try store.save(recipe) }
    }

    func deleteRecipe(id: String) {
        let photo = recipe(id: id)?.photoID
        if perform({ try store.deleteRecipe(id: id) }) { CarePhotoStore.delete(photo) }
    }

    /// Gives a recipe a new photo (or none) and removes the old file.
    func setPhoto(_ photoID: String?, ofRecipe id: String) {
        guard var recipe = recipe(id: id) else { return }
        let old = recipe.photoID
        recipe.photoID = photoID
        if save(recipe), old != photoID { CarePhotoStore.delete(old) }
    }

    /// Gives a batch a new photo (or none) and removes the old file.
    func setPhoto(_ photoID: String?, ofBatch id: String) {
        guard var batch = batches.first(where: { $0.id == id }) else { return }
        let old = batch.photoID
        batch.photoID = photoID
        if save(batch), old != photoID { CarePhotoStore.delete(old) }
    }

    func toggleFavorite(_ id: String) {
        guard var recipe = recipe(id: id) else { return }
        recipe.isFavorite.toggle()
        save(recipe)
    }

    /// Lets a duplicate go up in the material kept: every recipe and stock
    /// item moves over, the shopping list too, the kept material learns the
    /// duplicate's name as a synonym and its missing values, and the
    /// duplicate is gone. All in one go, or nothing.
    @discardableResult
    func mergeMaterial(_ duplicateID: String, into keptID: String) -> Bool {
        guard duplicateID != keptID, let duplicate = materialsByID[duplicateID], let kept = materialsByID[keptID] else { return false }
        let users = recipes(using: duplicateID)
        let items = stockItems.filter { $0.materialID == duplicateID }
        let merged = performAtomically {
            try store.save(kept.absorbing(duplicate))
            for recipe in users { try store.save(recipe.replacingMaterial(duplicateID, with: keptID)) }
            for var item in items {
                item.materialID = keptID
                try store.save(item)
            }
            try store.deleteMaterial(id: duplicateID)
        }
        if merged, let index = shoppingList.firstIndex(where: { $0.materialID == duplicateID }) {
            let entry = shoppingList.remove(at: index)
            if let other = shoppingList.firstIndex(where: { $0.materialID == keptID }) {
                shoppingList[other].grams = max(shoppingList[other].grams ?? 0, entry.grams ?? 0)
            } else {
                shoppingList.insert(CareShoppingEntry(materialID: keptID, grams: entry.grams), at: index)
            }
            CareShoppingEntry.save(shoppingList)
        }
        return merged
    }

    // MARK: Batches

    /// What making a batch did: the batch, and what was missing of
    /// intermediates and of tracked raw materials.
    struct MadeBatch: Equatable {
        var batch: CosmeticBatch
        var missingIntermediates: [String: Double]
        var missingMaterials: [String: Double]
    }

    /// Makes a batch of `recipe` now, draws its intermediates from stock,
    /// books its raw materials off the shelf and keeps all of it in one go;
    /// nil when it could not be kept.
    @discardableResult
    func makeBatch(_ recipe: CosmeticRecipe, _ selection: CosmeticSelection, factor: Double) -> MadeBatch? {
        var draft = CosmeticBatchMaking.make(recipe, selection, factor: factor, madeAt: Date(), materials: materialsByID,
                                             recipes: recipesByID, stock: batches)
        let composition = CosmeticComposer.compose(recipe, selection, factor: factor, materials: materialsByID, recipes: recipesByID)
        let booking = CosmeticStockKeeping.book(composition, items: stockItems)
        draft.batch.stockBookings = booking.bookings
        let kept = performAtomically {
            for source in draft.drawnBatches { try store.save(source) }
            for item in booking.updatedItems { try store.save(item) }
            try store.save(draft.batch)
        }
        guard kept else { return nil }
        return MadeBatch(batch: draft.batch, missingIntermediates: draft.shortfall, missingMaterials: booking.shortfall)
    }

    @discardableResult
    func save(_ batch: CosmeticBatch) -> Bool {
        perform { try store.save(batch) }
    }

    /// Removes a batch. With `givesBack` what it drew – raw materials and
    /// intermediates – goes back to the shelf (a batch made by mistake);
    /// without, it stays used (a jar long empty).
    func deleteBatch(id: String, givesBack: Bool) {
        guard let batch = batches.first(where: { $0.id == id }) else { return }
        let deleted = performAtomically {
            guard givesBack else {
                try store.deleteBatch(id: id)
                return
            }
            for item in CosmeticStockKeeping.giveBack(batch.stockBookings ?? [], to: stockItems) {
                try store.save(item)
            }
            for used in batch.usedBatches {
                guard var source = batches.first(where: { $0.id == used.batchID }), source.remainingGrams != nil else { continue }
                source.remainingGrams = (source.remainingGrams ?? 0) + used.grams
                try store.save(source)
            }
            try store.deleteBatch(id: id)
        }
        if deleted { CarePhotoStore.delete(batch.photoID) }
    }

    // MARK: Stirring day

    /// The stirring day being planned; one at a time, the newest if two
    /// came from a backup.
    var stirDay: CosmeticStirDay? { stirDays.first }

    /// Keeps the day with its intermediates filled in (what the products
    /// need and the stock lacks).
    @discardableResult
    func save(_ day: CosmeticStirDay) -> CosmeticStirDay? {
        guard let days = store as? CosmeticStirDayStore else { return nil }
        let completed = CosmeticStirDayPlanning.completed(day, recipes: recipesByID, materials: materialsByID, batches: batches)
        // Only the stirring days read again: a stepper on an entry saves on
        // every tap, and reading the whole database each time redrew every
        // tab. A stirring day changes no batch, shelf or reminder.
        do {
            try days.save(completed)
            stirDays = try days.stirDays()
            return completed
        } catch {
            lastError = error.localizedDescription
            reload()
            return nil
        }
    }

    func deleteStirDay(id: String) {
        guard let days = store as? CosmeticStirDayStore else { return }
        perform { try days.deleteStirDay(id: id) }
    }

    /// What making a stirring day did.
    struct MadeStirDay {
        var batches: [CosmeticBatch]
        var missingIntermediates: [String: Double]
        var missingMaterials: [String: Double]
    }

    /// Makes every batch of the day at once – intermediates first, so the
    /// products draw from them – books the shelf and closes the day. All
    /// of it is kept, or none.
    func make(_ day: CosmeticStirDay) -> MadeStirDay? {
        let completed = CosmeticStirDayPlanning.completed(day, recipes: recipesByID, materials: materialsByID, batches: batches)
        let made = CosmeticStirDayPlanning.make(completed, madeAt: Date(), recipes: recipesByID, materials: materialsByID,
                                                batches: batches, items: stockItems)
        let kept = performAtomically {
            for source in made.drawnBatches { try store.save(source) }
            for item in made.updatedItems { try store.save(item) }
            for batch in made.batches { try store.save(batch) }
            try (store as? CosmeticStirDayStore)?.deleteStirDay(id: day.id)
        }
        guard kept else { return nil }
        return MadeStirDay(batches: made.batches, missingIntermediates: made.missingIntermediates,
                           missingMaterials: made.missingMaterials)
    }

    // MARK: Shelf

    @discardableResult
    func save(_ item: CosmeticStockItem) -> Bool {
        perform { try store.save(item) }
    }

    func deleteStockItem(id: String) {
        perform { try store.deleteStockItem(id: id) }
    }

    func stockItems(of materialID: String) -> [CosmeticStockItem] {
        stockItems.filter { $0.materialID == materialID }
    }

    /// Grams on the shelf per material, over items not past their date.
    var shelfGrams: [String: Double] { CosmeticStockKeeping.grams(in: stockItems) }

    /// Adds the starter materials that are missing (deleted ones too) and
    /// gives those there the synonyms of this build; returns how many were added.
    @discardableResult
    func restoreStarterMaterials() -> Int {
        let refreshed = CosmeticStarterMaterials.refreshed(materials, languageCode: AppSettings.languageCode)
        let known = Set(materials.map(\.id))
        perform { for material in refreshed { try store.save(material) } }
        return refreshed.filter { !known.contains($0.id) }.count
    }

    // MARK: Shopping list

    /// Adds the materials; one already on the list keeps the larger amount,
    /// so adding the same shortfall twice does not double it.
    func addToShoppingList(_ grams: [String: Double]) {
        for (materialID, amount) in grams.sorted(by: { $0.key < $1.key }) {
            if let index = shoppingList.firstIndex(where: { $0.materialID == materialID }) {
                shoppingList[index].grams = max(shoppingList[index].grams ?? 0, amount)
            } else {
                shoppingList.append(CareShoppingEntry(materialID: materialID, grams: amount))
            }
        }
        CareShoppingEntry.save(shoppingList)
    }

    /// Adds entries from a backup that the list does not have yet.
    func addToShoppingList(entries: [CareShoppingEntry]) {
        for entry in entries where !shoppingList.contains(where: { $0.materialID == entry.materialID }) {
            shoppingList.append(entry)
        }
        CareShoppingEntry.save(shoppingList)
    }

    func removeFromShoppingList(materialID: String) {
        shoppingList.removeAll { $0.materialID == materialID }
        CareShoppingEntry.save(shoppingList)
    }

    // MARK: Import

    /// Keeps what an import made: its new raw materials, its intermediates
    /// and the product; returns the product as kept, nil when it failed.
    func adopt(_ result: CosmeticImportResult) -> CosmeticRecipe? {
        let kept = performAtomically {
            for material in result.newMaterials { try store.save(material) }
            for recipe in result.recipes { try store.save(recipe) }
        }
        return kept ? result.product.flatMap { recipe(id: $0.id) } : nil
    }

    // MARK: Helpers

    private func seedStarterMaterialsOnce() {
        guard !SettingsFile.flag(Self.starterSeededKey, default: false) else {
            // Later builds bring new synonyms; a starter material the person
            // deleted stays deleted (Einstellungen can bring it back).
            let known = Set(materials.map(\.id))
            let updates = CosmeticStarterMaterials.refreshed(materials, languageCode: AppSettings.languageCode).filter { known.contains($0.id) }
            if !updates.isEmpty {
                for material in updates { try? store.save(material) }
                reload()
            }
            return
        }
        for material in CosmeticStarterMaterials.missing(from: materials, languageCode: AppSettings.languageCode) {
            try? store.save(material)
        }
        SettingsFile.set(true, forKey: Self.starterSeededKey)
        reload()
    }

    /// A change of several entries as one: all of it is kept, or none.
    @discardableResult
    private func performAtomically(_ change: () throws -> Void) -> Bool {
        perform {
            if let transactional = store as? CosmeticTransactionalStore {
                try transactional.atomically(change)
            } else {
                try change()
            }
        }
    }

    @discardableResult
    private func perform(_ change: () throws -> Void) -> Bool {
        do {
            try change()
            reload()
            return true
        } catch {
            lastError = error.localizedDescription
            // Part of the change may have been written: show what the store holds.
            reload()
            return false
        }
    }
}

/// A raw material to buy: what a batch lacked, or noted by hand. Kept as
/// JSON in the settings file, in the iPhone's form.
struct CareShoppingEntry: Codable, Equatable, Identifiable {
    var materialID: String
    /// Grams still needed; nil when just noted to buy.
    var grams: Double?

    var id: String { materialID }

    static func load() -> [CareShoppingEntry] {
        guard let text = SettingsFile.text(CareLibrary.shoppingListKey),
              let entries = try? JSONDecoder().decode([CareShoppingEntry].self, from: Data(text.utf8)) else { return [] }
        return entries
    }

    static func save(_ entries: [CareShoppingEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        SettingsFile.set(String(decoding: data, as: UTF8.self), forKey: CareLibrary.shoppingListKey)
    }

    /// The list as text for a note or a message: "• Jojobaöl (≈ 8 g)".
    static func text(_ entries: [CareShoppingEntry], materials: [String: CosmeticMaterial]) -> String {
        entries.map { entry in
            let name = materials[entry.materialID]?.name ?? entry.materialID
            guard let grams = entry.grams else { return "• \(name)" }
            return "• \(name) (\(CareFormat.grams(grams, estimated: true)))"
        }.joined(separator: "\n")
    }
}
