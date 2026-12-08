//
//  Persistence.swift
//  BackPlaner
//
//  Created by Hans-Peter Müller on 08.02.24.
//

import BakePlannerCore
import CoreData
import CloudKit

struct PersistenceController {
    /// The app's store. A UI test run gets a fresh in-memory one instead (see
    /// UITestSupport), so it neither depends on nor touches the real recipes.
    static let shared = PersistenceController(inMemory: UITestSupport.isActive)

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        return result
    }()

    let container: NSPersistentCloudKitContainer

    /// Why the store on disk could not be opened, if it could not. The app
    /// then runs on an empty in-memory store and ContentView explains it,
    /// instead of stopping at launch: a full device or a failed migration
    /// used to end in a crash with no word to the user.
    let loadError: NSError?

    private static let cloudKitContainerIdentifier = "iCloud.de.hpm64625.BackPlaner"

    /// The data model, loaded once. Each container loading its own copy left
    /// several models with the same entities side by side — the tests make
    /// many in-memory stores — and `Recipe(context:)` could pick an entity
    /// of the wrong one ("Failed to find a unique match for an
    /// NSEntityDescription"), which ended in a save refused with an
    /// incompatible model.
    private static let model: NSManagedObjectModel? = Bundle.main
        .url(forResource: "BackPlaner", withExtension: "momd")
        .flatMap(NSManagedObjectModel.init(contentsOf:))

    init(inMemory: Bool = false) {
        let container = Self.model.map { NSPersistentCloudKitContainer(name: "BackPlaner", managedObjectModel: $0) }
            ?? NSPersistentCloudKitContainer(name: "BackPlaner")

        guard let storeDescription = container.persistentStoreDescriptions.first else {
            fatalError("Unable to find a persistent store description.")
        }

        if inMemory {
            storeDescription.url = URL(fileURLWithPath: "/dev/null")
            storeDescription.cloudKitContainerOptions = nil
        } else {
            storeDescription.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(
                containerIdentifier: Self.cloudKitContainerIdentifier
            )
            storeDescription.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
            storeDescription.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        // Stores are added synchronously (the default), so the error is known
        // once this returns. Typical causes: the device is out of space, the
        // store is locked by data protection, or it could not be migrated.
        var failure: NSError?
        container.loadPersistentStores { _, error in
            if let error = error as NSError? { failure = error }
        }

        if let failure {
            AppLog.persistence.error("Store could not be loaded, running in memory: \(failure), \(failure.userInfo)")
            // The file on disk is left untouched, so the recipes are there
            // again once the cause is gone and the app is restarted.
            let fallback = NSPersistentStoreDescription(url: URL(fileURLWithPath: "/dev/null"))
            fallback.cloudKitContainerOptions = nil
            container.persistentStoreDescriptions = [fallback]
            container.loadPersistentStores { _, error in
                if let error {
                    AppLog.persistence.error("In-memory fallback store failed too: \(error)")
                }
            }
        }

        self.container = container
        self.loadError = failure

        #if DEBUG
        initializeCloudKitSchemaIfRequested()
        #endif
    }

    #if DEBUG
    /// Pushes the whole managed object model into the CloudKit **Development**
    /// schema when the app is launched with `-initializeCloudKitSchema`.
    ///
    /// CloudKit only learns a field once a record carrying it has been
    /// written, so an attribute no user has filled yet does not exist in
    /// Development and cannot be deployed to Production — new bake-history
    /// fields would then silently never sync for store users. This creates
    /// (and removes again) one record of every entity with every attribute
    /// set, which is what the schema deployment in the CloudKit Console
    /// needs to see. Debug builds only: they alone talk to Development.
    private func initializeCloudKitSchemaIfRequested() {
        guard ProcessInfo.processInfo.arguments.contains("-initializeCloudKitSchema"),
              loadError == nil else { return }
        do {
            try container.initializeCloudKitSchema(options: [.printSchema])
            AppLog.persistence.info("CloudKit development schema initialized from the managed object model")
        } catch {
            AppLog.persistence.error("CloudKit schema initialization failed: \(error)")
        }
    }
    #endif
}

// MARK: - One-time store maintenance

extension PersistenceController {

    private static let orphanCleanupKey = "maintenance.orphanCleanupV1"

    /// Removes objects that lost their owning recipe back when the model still
    /// used `Nullify` delete rules: deleting a recipe left its components,
    /// ingredients, instructions and bake histories behind. Those rows are
    /// invisible in the UI (the bake-history list filters on `recipe != nil`)
    /// but stay in the store — and in CloudKit — forever.
    ///
    /// Runs once per installation. The delete rules are `Cascade` now, so no new
    /// orphans appear and this never has to run again. If the pass fails it is
    /// retried on the next launch, since the flag is only set after a successful
    /// save.
    func cleanUpOrphanedObjectsIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.orphanCleanupKey) else { return }
        // On the empty fallback store the pass would succeed without touching
        // the real one, and the flag would keep it from ever running there.
        guard loadError == nil else { return }

        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        context.perform {
            // Components first: deleting one now cascades into its ingredients,
            // so those need no pass of their own.
            var deleted = Self.deleteObjects(
                Component.fetchRequest(),
                where: "recipe == nil",
                in: context
            )
            deleted += Self.deleteObjects(
                Instruction.fetchRequest(),
                where: "recipe == nil",
                in: context
            )
            deleted += Self.deleteObjects(
                BakeHistory.fetchRequest(),
                where: "recipe == nil",
                in: context
            )
            // Ingredients whose component is already gone. Shopping-list
            // ingredients are deliberately component-less copies, so they may
            // only be removed when they belong to no shopping list either.
            deleted += Self.deleteObjects(
                Ingredient.fetchRequest(),
                where: "component == nil AND shoppingCarts.@count == 0",
                in: context
            )

            guard context.hasChanges else {
                defaults.set(true, forKey: Self.orphanCleanupKey)
                AppLog.persistence.info("Orphan cleanup found nothing to remove")
                return
            }

            do {
                try context.save()
                defaults.set(true, forKey: Self.orphanCleanupKey)
                AppLog.persistence.info("Orphan cleanup removed \(deleted) leftover objects")
            } catch {
                context.rollback()
                AppLog.persistence.error("Orphan cleanup failed, will retry on next launch: \(error)")
            }
        }
    }

    private static let stepNumberKey = "maintenance.stepNumbersV1"

    /// Rounds the step numbers that float arithmetic left crooked
    /// (4.199999999999999 for 4.2, after fold steps moved up by one) to the
    /// hundredth, as every step is stored from now on. Only those steps are
    /// written, so iCloud gets nothing else. Runs once; a failed pass is
    /// retried on the next launch.
    func roundStepNumbersIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.stepNumberKey), loadError == nil else { return }

        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        context.perform {
            var rounded = 0
            for instruction in (try? context.fetch(Instruction.fetchRequest())) ?? [] {
                let step = Plausible.stepNumber(instruction.step)
                if step != instruction.step {
                    instruction.step = step
                    rounded += 1
                }
            }
            do {
                if context.hasChanges { try context.save() }
                defaults.set(true, forKey: Self.stepNumberKey)
                AppLog.persistence.info("Step numbers rounded: \(rounded)")
            } catch {
                context.rollback()
                AppLog.persistence.error("Rounding step numbers failed, will retry on next launch: \(error)")
            }
        }
    }

    private static let pictureLimitKey = "maintenance.pictureLimitV1"

    /// Brings every recipe picture and bake photo kept before the 200 KB
    /// limit (PictureLimit) within it, in the background, a few objects at
    /// a time so the memory stays small. Only pictures that change are
    /// written, and iCloud gets them like any edit, so the other devices
    /// see the smaller copies too. Runs once; a failed pass is retried on
    /// the next launch.
    func fitStoredPicturesIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.pictureLimitKey), loadError == nil else { return }

        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        context.perform {
            var fitted = 0
            do {
                let recipeIDs = try context.fetch(Recipe.fetchRequest()).map(\.objectID)
                for (index, id) in recipeIDs.enumerated() {
                    guard let recipe = try? context.existingObject(with: id) as? Recipe else { continue }
                    let image = recipe.image
                    if !image.isEmpty, !PictureLimit.isWithinLimit(image),
                       let small = PictureLimit.fitted(image), small.count < image.count {
                        recipe.image = small
                        fitted += 1
                    }
                    if index % 10 == 9 { try Self.saveAndReset(context) }
                }
                try Self.saveAndReset(context)
                let historyIDs = try context.fetch(BakeHistory.fetchRequest()).map(\.objectID)
                for (index, id) in historyIDs.enumerated() {
                    guard let entry = try? context.existingObject(with: id) as? BakeHistory,
                          let images = entry.images, images.contains(where: { !PictureLimit.isWithinLimit($0) }) else { continue }
                    entry.images = images.map { PictureLimit.isWithinLimit($0) ? $0 : (PictureLimit.fitted($0) ?? $0) }
                    fitted += 1
                    if index % 10 == 9 { try Self.saveAndReset(context) }
                }
                try Self.saveAndReset(context)
                defaults.set(true, forKey: Self.pictureLimitKey)
                AppLog.persistence.info("Pictures fitted to the size limit: \(fitted)")
            } catch {
                context.rollback()
                AppLog.persistence.error("Fitting pictures failed, will retry on next launch: \(error)")
            }
        }
    }

    private static func saveAndReset(_ context: NSManagedObjectContext) throws {
        if context.hasChanges { try context.save() }
        context.reset()
    }

    private static let variantLinkKey = "maintenance.variantLinkV1"

    /// Links the copies the flour substitution and the starter adjustment
    /// wrote before variants existed to their origin: a recipe whose name
    /// carries the dated suffix ("Landbrot – Dinkelmehl 630 (14.10.2026)")
    /// becomes a variant of the recipe named "Landbrot", when there is
    /// exactly one. Runs once; a failed pass is retried on the next launch.
    func linkDatedCopiesIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: Self.variantLinkKey), loadError == nil else { return }

        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        context.perform {
            guard let recipes = try? context.fetch(Recipe.fetchRequest()) else { return }
            let originals = Dictionary(grouping: recipes.filter { !AdjustedRecipe.hasDatedSuffix($0.name) },
                                       by: { $0.name.trimmingCharacters(in: .whitespaces) })
            var linked = 0
            for copy in recipes where copy.origin == nil {
                guard let base = AdjustedRecipe.baseName(of: copy.name),
                      let candidates = originals[base], candidates.count == 1,
                      let origin = candidates.first, origin != copy else { continue }
                copy.origin = origin
                linked += 1
            }
            guard context.hasChanges else {
                defaults.set(true, forKey: Self.variantLinkKey)
                AppLog.persistence.info("Variant linking found no dated copies to link")
                return
            }
            do {
                try context.save()
                defaults.set(true, forKey: Self.variantLinkKey)
                AppLog.persistence.info("Variant linking attached \(linked) dated copies to their origin")
            } catch {
                context.rollback()
                AppLog.persistence.error("Variant linking failed, will retry on next launch: \(error)")
            }
        }
    }

    /// Deletes every object matching `predicateFormat` and returns how many were
    /// marked for deletion. Uses ordinary deletes instead of an
    /// `NSBatchDeleteRequest` so the model's cascade rules apply and the changes
    /// propagate through CloudKit.
    private static func deleteObjects<T: NSManagedObject>(
        _ request: NSFetchRequest<T>,
        where predicateFormat: String,
        in context: NSManagedObjectContext
    ) -> Int {
        request.predicate = NSPredicate(format: predicateFormat)
        request.returnsObjectsAsFaults = false

        guard let objects = try? context.fetch(request) else { return 0 }

        var deleted = 0
        for object in objects where !object.isDeleted {
            context.delete(object)
            deleted += 1
        }
        return deleted
    }
}
