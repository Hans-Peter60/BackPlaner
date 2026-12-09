//
//  CareLibrary.swift
//  CarePlanner
//
//  The raw materials, recipes, batches and the shelf, loaded from the store
//  once and kept for the screens; every change goes to the store first and
//  to the lists after. On first launch the starter materials are added,
//  once. The shopping list is a small list of its own in UserDefaults.
//

import BakePlannerCore
import CarePlannerStorage
import Foundation
import Observation

@Observable
@MainActor
final class CareLibrary {

    typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore & CosmeticStockStore

    private(set) var materials: [CosmeticMaterial] = []
    private(set) var recipes: [CosmeticRecipe] = []
    /// Newest first.
    private(set) var batches: [CosmeticBatch] = []
    /// The raw materials on the shelf, by material and date.
    private(set) var stockItems: [CosmeticStockItem] = []
    /// Stirring days planned and not yet made, newest first.
    private(set) var stirDays: [CosmeticStirDay] = []
    /// Raw materials to buy, in the order they were added.
    private(set) var shoppingList: [CareShoppingEntry] = CareShoppingEntry.load()
    /// The last failure of the store, for an alert.
    var lastError: String?
    /// Why nothing is being kept on disk, shown as a banner for as long as
    /// it is so; nil when the database file is in use.
    private(set) var storageWarning: String?

    private let store: Store
    /// The store underneath the sync wrapper, for what other devices changed
    /// (written there, it is not sent back); the store itself without sync.
    private let baseStore: Store

    static let starterSeededKey = "starterMaterialsSeeded"

    /// The app's library, for Siri, Shortcuts and Spotlight; set at launch.
    static var current: CareLibrary?

    init(store: Store, seedStarterMaterials: Bool = true) {
        self.store = store
        self.baseStore = (store as? SyncingCosmeticStore)?.base ?? store
        reload()
        if seedStarterMaterials { seedStarterMaterialsOnce() }
    }

    /// The library on the app's database file in Application Support.
    static func onDisk() -> CareLibrary {
        do {
            let folder = URL.applicationSupportDirectory.appendingPathComponent("CarePlanner", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let sqlite = try SQLiteCosmeticStore(path: folder.appendingPathComponent("careplanner.sqlite").path)
            let store = SyncingCosmeticStore(base: sqlite)
            store.onChange = { kind, id, deleted in
                MainActor.assumeIsolated { CareSync.shared.changed(kind, id: id, deleted: deleted) }
            }
            return CareLibrary(store: store)
        } catch {
            // Without a file the app still runs; the data just do not keep.
            let library = CareLibrary(store: InMemoryCosmeticStore())
            if case CarePlannerDatabaseError.newerSchema = error {
                library.storageWarning = String(localized: "Die Daten stammen von einer neueren Version von CremePlanner. Bis die App aktualisiert ist, werden Änderungen nicht gesichert.")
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
            stockItems = try store.stockItems()
            stirDays = try (store as? CosmeticStirDayStore)?.stirDays() ?? []
        } catch {
            lastError = error.localizedDescription
        }
        if Self.current === self {
            CareSpotlightIndexer.shared.schedulePass()
            CareWidgetPublisher.publish(self)
        }
    }

    var materialsByID: [String: CosmeticMaterial] {
        Dictionary(materials.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    var recipesByID: [String: CosmeticRecipe] {
        Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    func recipe(id: String) -> CosmeticRecipe? { recipes.first { $0.id == id } }

    /// Batches and raw materials running out within 14 days or already
    /// over, soonest first, for Siri.
    func expiringSoon(now: Date = .now) -> [CosmeticExpiryEntry] {
        CosmeticExpiry.soon(batches: batches, stock: stockItems, materials: materialsByID, now: now)
    }

    /// Recipes that make something kept for other recipes (a fat phase).
    var intermediates: [CosmeticRecipe] { recipes.filter(\.isIntermediate) }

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
        guard deleted else { return }
        for item in items { CareReminders.shared.cancel(stockItemID: item.id) }
        removeFromShoppingList(materialID: id)
    }

    /// Recipes that use `recipeID` as an intermediate (a fat phase), so it
    /// is not removed from under them.
    func recipes(usingIntermediate recipeID: String) -> [CosmeticRecipe] {
        recipes.filter { recipe in
            recipe.id != recipeID && recipe.allPositions.contains { $0.content == .intermediate(recipeID: recipeID) }
        }
    }

    @discardableResult
    func save(_ recipe: CosmeticRecipe) -> Bool {
        perform { try store.save(recipe) }
    }

    func deleteRecipe(id: String) {
        let photo = recipe(id: id)?.photoID
        if perform({ try store.deleteRecipe(id: id) }) { CarePhotoStore.delete(photo) }
    }

    func toggleFavorite(_ id: String) {
        guard var recipe = recipe(id: id) else { return }
        recipe.isFavorite.toggle()
        save(recipe)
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
        var draft = CosmeticBatchMaking.make(recipe, selection, factor: factor, madeAt: .now, materials: materialsByID,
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
        CareReminders.shared.schedule(draft.batch)
        for source in draft.drawnBatches { CareReminders.shared.schedule(source) }
        for item in booking.updatedItems { scheduleReminder(item) }
        return MadeBatch(batch: draft.batch, missingIntermediates: draft.shortfall, missingMaterials: booking.shortfall)
    }

    @discardableResult
    func save(_ batch: CosmeticBatch) -> Bool {
        let kept = perform { try store.save(batch) }
        if kept { CareReminders.shared.schedule(batch) }
        return kept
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
        guard deleted else { return }
        CarePhotoStore.delete(batch.photoID)
        CareReminders.shared.cancel(batchID: id)
        let returned = Set((batch.stockBookings ?? []).map(\.itemID))
        for item in stockItems where returned.contains(item.id) { scheduleReminder(item) }
    }

    // MARK: Stirring day

    /// The stirring day being planned; one at a time, the newest if two
    /// came from two devices.
    var stirDay: CosmeticStirDay? { stirDays.first }

    /// Keeps the day with its intermediates filled in (what the products
    /// need and the stock lacks).
    @discardableResult
    func save(_ day: CosmeticStirDay) -> CosmeticStirDay? {
        guard let days = store as? CosmeticStirDayStore else { return nil }
        let completed = CosmeticStirDayPlanning.completed(day, recipes: recipesByID, materials: materialsByID, batches: batches)
        return perform { try days.save(completed) } ? completed : nil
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
        let made = CosmeticStirDayPlanning.make(completed, madeAt: .now, recipes: recipesByID, materials: materialsByID,
                                                batches: batches, items: stockItems)
        let kept = performAtomically {
            for source in made.drawnBatches { try store.save(source) }
            for item in made.updatedItems { try store.save(item) }
            for batch in made.batches { try store.save(batch) }
            try (store as? CosmeticStirDayStore)?.deleteStirDay(id: day.id)
        }
        guard kept else { return nil }
        for batch in made.batches + made.drawnBatches { CareReminders.shared.schedule(batch) }
        for item in made.updatedItems { scheduleReminder(item) }
        return MadeStirDay(batches: made.batches, missingIntermediates: made.missingIntermediates,
                           missingMaterials: made.missingMaterials)
    }

    // MARK: Shelf

    @discardableResult
    func save(_ item: CosmeticStockItem) -> Bool {
        let kept = perform { try store.save(item) }
        if kept { scheduleReminder(item) }
        return kept
    }

    func deleteStockItem(id: String) {
        if perform({ try store.deleteStockItem(id: id) }) { CareReminders.shared.cancel(stockItemID: id) }
    }

    private func scheduleReminder(_ item: CosmeticStockItem) {
        CareReminders.shared.schedule(item, materialName: materialsByID[item.materialID]?.name ?? "")
    }

    /// Adds the starter materials that are missing (deleted ones too) and
    /// gives those there the synonyms of this build; returns how many were added.
    @discardableResult
    func restoreStarterMaterials() -> Int {
        let refreshed = CosmeticStarterMaterials.refreshed(materials, languageCode: AppSettings.languageCode)
        let known = Set(materials.map(\.id))
        perform { for material in refreshed { try store.save(material) } }
        return refreshed.filter { !known.contains($0.id) }.count
    }

    func stockItems(of materialID: String) -> [CosmeticStockItem] {
        stockItems.filter { $0.materialID == materialID }
    }

    /// Grams on the shelf per material, over items not past their date.
    var shelfGrams: [String: Double] { CosmeticStockKeeping.grams(in: stockItems) }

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

    func removeFromShoppingList(materialID: String) {
        shoppingList.removeAll { $0.materialID == materialID }
        CareShoppingEntry.save(shoppingList)
    }

    // MARK: Import

    /// Keeps what an import made: its new raw materials, its intermediates
    /// and the product; returns the product as kept, nil when it failed.
    func adopt(_ result: CosmeticImportResult) -> CosmeticRecipe? {
        let kept = perform {
            for material in result.newMaterials { try store.save(material) }
            for recipe in result.recipes { try store.save(recipe) }
        }
        return kept ? result.product.flatMap { recipe(id: $0.id) } : nil
    }

    // MARK: Backup

    /// Everything as a backup file's contents; nil when the store cannot be read.
    func backupData() -> Data? {
        do {
            let list = shoppingList.map { CosmeticBackup.ShoppingEntry(materialID: $0.materialID, grams: $0.grams) }
            return try CosmeticRestore.backup(of: store, shoppingList: list, photo: CarePhotoStore.data).encoded()
        } catch {
            lastError = error.localizedDescription
            return nil
        }
    }

    /// Merges a backup file in: what is here stays, what only the file has
    /// is added; returns what was added, nil when the file was refused.
    func restore(_ data: Data) -> CosmeticRestoreResult? {
        do {
            let backup = try CosmeticBackup.decode(data)
            for (id, photo) in backup.photos ?? [:] where !CarePhotoStore.exists(id) {
                CarePhotoStore.write(CarePhotoStore.incoming(photo), as: id)
            }
            var merged = CosmeticRestoreResult()
            if let transactional = store as? CosmeticTransactionalStore {
                try transactional.atomically { merged = try CosmeticRestore.merge(backup, into: store) }
            } else {
                merged = try CosmeticRestore.merge(backup, into: store)
            }
            let result = merged
            reload()
            let missing = backup.shoppingList.filter { entry in !shoppingList.contains { $0.materialID == entry.materialID } }
            if !missing.isEmpty {
                shoppingList += missing.map { CareShoppingEntry(materialID: $0.materialID, grams: $0.grams) }
                CareShoppingEntry.save(shoppingList)
            }
            for batch in batches { CareReminders.shared.schedule(batch) }
            for item in stockItems { scheduleReminder(item) }
            return result
        } catch CosmeticBackup.ReadError.newerFormat {
            lastError = String(localized: "Die Sicherung stammt von einer neueren Version von CremePlanner. Bitte die App aktualisieren.")
        } catch CosmeticBackup.ReadError.notABackup {
            lastError = String(localized: "Diese Datei ist keine Sicherung von CremePlanner.")
        } catch {
            lastError = error.localizedDescription
        }
        return nil
    }

    /// Recipes that use a material, so it is not removed unnoticed.
    func recipes(using materialID: String) -> [CosmeticRecipe] {
        recipes.filter { $0.uses(materialID: materialID) }
    }

    /// Lets a duplicate go up in the material kept: every recipe and stock
    /// item moves over, the shopping list too, the kept material learns the
    /// duplicate's name as a synonym and its missing values, and the
    /// duplicate is gone. All in one go, or nothing.
    @discardableResult
    func mergeMaterial(_ duplicateID: String, into keptID: String) -> Bool {
        guard duplicateID != keptID, let duplicate = materialsByID[duplicateID], let kept = materialsByID[keptID] else { return false }
        let merged = performAtomically {
            try store.save(kept.absorbing(duplicate))
            for recipe in recipes(using: duplicateID) {
                try store.save(recipe.replacingMaterial(duplicateID, with: keptID))
            }
            for var item in stockItems where item.materialID == duplicateID {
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

    // MARK: Other devices

    /// What a fetch from iCloud brought, taken in at once.
    struct RemoteChanges {
        var materials: [CosmeticMaterial] = []
        var recipes: [CosmeticRecipe] = []
        var batches: [CosmeticBatch] = []
        var stock: [CosmeticStockItem] = []
        var stirDays: [CosmeticStirDay] = []

        var isEmpty: Bool { materials.isEmpty && recipes.isEmpty && batches.isEmpty && stock.isEmpty && stirDays.isEmpty }
    }

    /// Keeps what other devices changed, without sending it back, and sets
    /// the reminders for it.
    func applyRemote(_ changes: RemoteChanges) {
        // Entry by entry: one that cannot be written must not drop the rest.
        func keep(_ write: () throws -> Void) {
            do { try write() } catch { lastError = error.localizedDescription }
        }
        // Photos a change on another device replaced: their files would
        // otherwise stay here for good, unreferenced.
        var replacedPhotos: [String] = []
        let recipesBefore = recipesByID
        let batchesBefore = Dictionary(batches.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for material in changes.materials where material.isComplete { keep { try baseStore.save(material) } }
        for recipe in changes.recipes where recipe.isComplete {
            if let old = recipesBefore[recipe.id]?.photoID, old != recipe.photoID { replacedPhotos.append(old) }
            keep { try baseStore.save(recipe) }
        }
        for batch in changes.batches where batch.isComplete {
            if let old = batchesBefore[batch.id]?.photoID, old != batch.photoID { replacedPhotos.append(old) }
            keep { try baseStore.save(batch) }
        }
        for item in changes.stock where item.isComplete { keep { try baseStore.save(item) } }
        if let days = baseStore as? CosmeticStirDayStore {
            for day in changes.stirDays where day.isComplete { keep { try days.save(day) } }
        }
        reload()
        let stillUsed = Set(recipes.compactMap(\.photoID) + batches.compactMap(\.photoID))
        for photo in replacedPhotos where !stillUsed.contains(photo) { CarePhotoStore.delete(photo) }
        for batch in changes.batches { CareReminders.shared.schedule(batch) }
        for item in changes.stock { scheduleReminder(item) }
    }

    /// Removes what another device removed, without sending it back.
    func removeRemote(_ kind: CareRecordKind, id: String) {
        do {
            switch kind {
            case .material: try baseStore.deleteMaterial(id: id)
            case .recipe:
                let photo = recipe(id: id)?.photoID
                try baseStore.deleteRecipe(id: id)
                CarePhotoStore.delete(photo)
            case .batch:
                let photo = batches.first { $0.id == id }?.photoID
                try baseStore.deleteBatch(id: id)
                CarePhotoStore.delete(photo)
                CareReminders.shared.cancel(batchID: id)
            case .stock:
                try baseStore.deleteStockItem(id: id)
                CareReminders.shared.cancel(stockItemID: id)
            case .stirDay:
                try (baseStore as? CosmeticStirDayStore)?.deleteStirDay(id: id)
            }
        } catch {
            lastError = error.localizedDescription
        }
        reload()
    }

    // MARK: Helpers

    private func seedStarterMaterialsOnce() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.starterSeededKey) else {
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
        defaults.set(true, forKey: Self.starterSeededKey)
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
