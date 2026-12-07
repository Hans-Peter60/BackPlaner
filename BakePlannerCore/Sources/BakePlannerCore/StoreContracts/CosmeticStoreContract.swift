//
//  CosmeticStoreContract.swift
//  BakePlannerCore
//
//  What every CarePlanner store must do, written once and checked against
//  each store: in memory and SQLite. Each check takes a new, empty store
//  and throws ContractViolation when the store behaves differently.
//

import Foundation

public enum CosmeticStoreContract {

    public typealias Store = CosmeticMaterialStore & CosmeticRecipeStore & CosmeticBatchStore & CosmeticStockStore
    public typealias Check = (Store) throws -> Void

    public static let checks: [(name: String, run: Check)] = [
        ("an empty store has nothing", emptyStore),
        ("a material comes back as it was kept, every field", material),
        ("a recipe comes back as it was kept: blocks, alternatives, preservations, steps", recipe),
        ("a batch comes back as it was kept: choices, actual amounts, used batches", batch),
        ("materials and recipes come by name, batches newest first and per recipe", order),
        ("keeping an entry again replaces it", replace),
        ("removed entries are gone, the others stay; batches outlive their recipe", delete),
        ("entries without a name or id are refused", incomplete),
        ("stock items come back as kept, by material and date, and go when removed", stock),
    ]

    // MARK: Checks

    public static func emptyStore(_ store: Store) throws {
        try expect(store.materials().isEmpty, "an empty store has materials")
        try expect(store.recipes().isEmpty, "an empty store has recipes")
        try expect(store.batches(recipeID: nil).isEmpty, "an empty store has batches")
        try expect(store.stockItems().isEmpty, "an empty store has stock")
        try expect(store.material(id: "none") == nil && store.recipe(id: "none") == nil && store.batch(id: "none") == nil,
                   "an empty store finds an entry")
    }

    public static func material(_ store: Store) throws {
        let material = sampleMaterial()
        try store.save(material)
        let read = try store.material(id: material.id)
        try expect(read == material, "the material read differs: \(String(describing: read))")
        let plain = CosmeticMaterial(id: "plain", name: "Wasser", category: .water)
        try store.save(plain)
        try expect(store.material(id: "plain") == plain, "a material with no optional field differs")
    }

    public static func recipe(_ store: Store) throws {
        for recipe in [sampleFatPhase(), sampleRecipe()] {
            try store.save(recipe)
            let read = try store.recipe(id: recipe.id)
            try expect(read == recipe, "\(recipe.name) read differs: \(String(describing: read))")
        }
    }

    public static func batch(_ store: Store) throws {
        let batch = sampleBatch()
        try store.save(batch)
        let read = try store.batch(id: batch.id)
        try expect(read == batch, "the batch read differs: \(String(describing: read))")
    }

    public static func order(_ store: Store) throws {
        for (id, name) in [("c", "Zinkoxid"), ("a", "Aloe Vera"), ("b", "Bienenwachs")] {
            try store.save(CosmeticMaterial(id: id, name: name, category: .other))
            try store.save(CosmeticRecipe(id: id, name: name, productType: .anhydrous, blocks: []))
        }
        try expect(store.materials().map(\.id) == ["a", "b", "c"], "the materials do not come by name")
        try expect(store.recipes().map(\.id) == ["a", "b", "c"], "the recipes do not come by name")
        let day: TimeInterval = 86_400
        let start = Date(timeIntervalSinceReferenceDate: 820_000_000)
        try store.save(CosmeticBatch(id: "old", recipeID: "a", recipeName: "Aloe Vera", madeAt: start, bestBefore: start + 30 * day))
        try store.save(CosmeticBatch(id: "new", recipeID: "a", recipeName: "Aloe Vera", madeAt: start + day, bestBefore: start + 31 * day))
        try store.save(CosmeticBatch(id: "other", recipeID: "b", recipeName: "Bienenwachs", madeAt: start + 2 * day, bestBefore: start + 99 * day))
        try expect(store.batches(recipeID: nil).map(\.id) == ["other", "new", "old"], "the batches do not come newest first")
        try expect(store.batches(recipeID: "a").map(\.id) == ["new", "old"], "the batches of one recipe are wrong")
        try expect(store.batches(recipeID: "none").isEmpty, "an unknown recipe has batches")
    }

    public static func replace(_ store: Store) throws {
        var material = sampleMaterial()
        try store.save(material)
        material.name = "Tensoderm neu"
        material.inci = []
        try store.save(material)
        try expect(store.materials() == [material], "keeping a material again did not replace it")
        var recipe = sampleRecipe()
        try store.save(recipe)
        recipe.blocks = [CosmeticBlock(id: "only", name: "Alles", positions: [.material("water", .init(100, .gram), position: "w")])]
        recipe.steps = []
        try store.save(recipe)
        try expect(store.recipes() == [recipe], "keeping a recipe again did not replace it whole")
        var batch = sampleBatch()
        try store.save(batch)
        batch.remainingGrams = 12
        batch.notes = "fast aufgebraucht"
        try store.save(batch)
        try expect(store.batches(recipeID: nil) == [batch], "keeping a batch again did not replace it")
    }

    public static func delete(_ store: Store) throws {
        try store.save(sampleMaterial())
        try store.save(CosmeticMaterial(id: "keep", name: "Glycerin", category: .active))
        try store.deleteMaterial(id: sampleMaterial().id)
        try store.deleteMaterial(id: "none")
        try expect(store.materials().map(\.id) == ["keep"], "removing a material went wrong")
        try store.save(sampleRecipe())
        try store.save(sampleFatPhase())
        try store.save(sampleBatch())
        try store.deleteRecipe(id: sampleRecipe().id)
        try store.deleteRecipe(id: "none")
        try expect(store.recipes().map(\.id) == [sampleFatPhase().id], "removing a recipe went wrong")
        try expect(store.batch(id: sampleBatch().id) == sampleBatch(), "a batch went with its recipe")
        try store.deleteBatch(id: sampleBatch().id)
        try store.deleteBatch(id: "none")
        try expect(store.batches(recipeID: nil).isEmpty, "the removed batch is still there")
    }

    public static func incomplete(_ store: Store) throws {
        let refused: [() throws -> Void] = [
            { try store.save(CosmeticMaterial(id: "x", name: "  ", category: .oil)) },
            { try store.save(CosmeticMaterial(id: "", name: "Ohne Kennung", category: .oil)) },
            { try store.save(CosmeticRecipe(id: "x", name: "", productType: .gel, blocks: [])) },
            { try store.save(CosmeticRecipe(id: "", name: "Ohne Kennung", productType: .gel, blocks: [])) },
            { try store.save(CosmeticBatch(id: "", recipeID: "r", recipeName: "R", madeAt: Date(), bestBefore: Date())) },
            { try store.save(CosmeticBatch(id: "b", recipeID: "", recipeName: "R", madeAt: Date(), bestBefore: Date())) },
        ]
        for (index, save) in refused.enumerated() {
            do {
                try save()
                throw ContractViolation(description: "incomplete entry \(index) was kept")
            } catch CosmeticStoreError.incomplete {}
        }
        try emptyStore(store)
    }

    public static func stock(_ store: Store) throws {
        let day: TimeInterval = 86_400
        let start = Date(timeIntervalSinceReferenceDate: 820_000_000)
        let later = CosmeticStockItem(id: "s2", materialID: "jojoba", grams: 91.5, bestBefore: start + 300 * day, note: "neue Flasche")
        let sooner = CosmeticStockItem(id: "s1", materialID: "jojoba", grams: 12, bestBefore: start + 20 * day)
        let undated = CosmeticStockItem(id: "s0", materialID: "jojoba", grams: 50)
        let other = CosmeticStockItem(id: "s3", materialID: "almond", grams: 100, bestBefore: start)
        for item in [later, undated, other, sooner] { try store.save(item) }
        try expect(store.stockItems() == [other, sooner, later, undated], "the stock does not come by material and date")
        var emptied = sooner
        emptied.grams = 0
        try store.save(emptied)
        try expect(store.stockItems().first { $0.id == "s1" } == emptied, "keeping an item again did not replace it")
        try store.deleteStockItem(id: "s3")
        try store.deleteStockItem(id: "none")
        try expect(store.stockItems().map(\.id) == ["s1", "s2", "s0"], "removing a stock item went wrong")
        do {
            try store.save(CosmeticStockItem(id: "x", materialID: "", grams: 1))
            throw ContractViolation(description: "a stock item without a material was kept")
        } catch CosmeticStoreError.incomplete {}
    }

    // MARK: Samples

    /// A material using every field.
    public static func sampleMaterial() -> CosmeticMaterial {
        CosmeticMaterial(id: "tensoderm", name: "Tensoderm", synonyms: ["Rewoderm"], category: .thickener,
                         inci: [.init("PEG-200 Hydrogenated Glyceryl Palmate", share: 0.6), .init("Aqua")],
                         density: 1.05, bulkDensity: 0.7, dropsPerMl: 18, usageRange: 0.01...0.08,
                         dosingRule: .init(CosmeticQuantity(1, .measuringSpoon), perGrams: 100), maxTemperature: 45,
                         makesProductSensitive: true,
                         notes: [.init(.handling, "vorher im Wasserbad erwärmen"), .init(.troubleshooting, "zu dick: etwas Wasser")])
    }

    /// An intermediate, kept a year.
    public static func sampleFatPhase() -> CosmeticRecipe {
        CosmeticRecipe(id: "fett", name: "Fettphase", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(id: "f", name: "Fettphase", role: .fatPhase, positions: [
                .material("emulsan", .init(22, .gram), position: "f1"),
                .material("jojoba", .init(9, .milliliter), position: "f2"),
            ]),
        ], storageLifeDays: 365, source: "eigene")
    }

    /// A recipe using every kind of block, position, preservation and step field.
    public static func sampleRecipe() -> CosmeticRecipe {
        CosmeticRecipe(id: "creme", name: "Creme mit Duft", productType: .emulsion, yield: .init(35, .milliliter, approximate: true), blocks: [
            CosmeticBlock(id: "ansatz", name: "Ansatz", role: .base, positions: [
                CosmeticPosition(id: "fat", .intermediate(recipeID: "fett"), .init(10, .gram)),
                .material("water", .init(20, .milliliter), position: "water"),
                .material("tensoderm", .init(1, .measuringSpoon, upTo: 2), position: "thick", followsDosingRule: true),
                .material("jojoba", .init(15, .milliliter), position: "oil",
                          alternatives: [[.material("avocado", .init(15, .milliliter), position: "oil-a")],
                                         [.material("cocoa", .init(3, .gram), position: "oil-b1"), .material("shea", .init(3, .gram), position: "oil-b2")]]),
                CosmeticPosition(id: "regrease", .material(id: "haarsoft"), .init(1, .teaspoon), optional: true, condition: "bei trockener Haut"),
            ]),
            CosmeticBlock(id: "morning", name: "Guten Morgen", role: .fragrance, kind: .choice(group: "duft"),
                          positions: [.material("orange", .init(20, .drop), position: "d1")]),
            CosmeticBlock(id: "evening", name: "Guten Abend", role: .fragrance, kind: .choice(group: "duft"),
                          positions: [.material("lavender", .init(10, .drop), position: "d2")]),
            CosmeticBlock(id: "extra", name: "Extra", role: .actives, kind: .optional, condition: "für reife Haut",
                          positions: [.material("q10", .init(2, .measuringSpoon), position: "q10")]),
        ], preservations: [
            CosmeticPreservation(id: "biogard", name: "Biogard", positions: [.material("biogard", .init(4, .drop), position: "bio")],
                                 shelfLifeDays: 90, storage: .fridge),
            CosmeticPreservation(id: "basis", name: "Basiswasser", positions: [
                .material("basewater", .init(3, .milliliter), position: "bw",
                          replaces: .init(positionID: "water", quantity: .init(3, .milliliter))),
            ], shelfLifeDays: 60),
            CosmeticPreservation(id: "frozen", name: "einfrieren", shelfLifeDays: 120, storage: .freezer),
        ], steps: [
            CosmeticStep(id: "s1", text: "Fettphase erwärmen", positionIDs: ["fat", "q10"], temperature: .init(70, .heatTo)),
            CosmeticStep(id: "s2", text: "Wasser erwärmen", positionIDs: ["water"], temperature: .init(70, .heatTo), after: []),
            CosmeticStep(id: "s3", text: "Zusammenrühren und kalt rühren", temperature: .init(30, .coolTo), waitMinutes: 2...3,
                         after: ["s1", "s2"], troubleshooting: ["zu flüssig: pH prüfen"]),
            CosmeticStep(id: "s4", text: "Abfüllen und durchhärten", restHours: 2...4),
        ], targetPH: 5.2...5.8, storageLifeDays: 10, source: "Hobbythek, nachgebaut", notes: "für den Winter")
    }

    /// A batch using every field.
    public static func sampleBatch() -> CosmeticBatch {
        CosmeticBatch(id: "charge", recipeID: "creme", recipeName: "Creme mit Duft",
                      madeAt: Date(timeIntervalSinceReferenceDate: 818_000_000.5), factor: 1.5,
                      selection: CosmeticSelection(choices: ["duft": "evening"], included: ["regrease", "extra"],
                                                   alternatives: ["oil": 2], preservationID: "biogard"),
                      actuals: ["thick": .init(1.5, .measuringSpoon), "d2": .init(12, .drop)],
                      usedBatches: [.init(batchID: "fett-1", grams: 15)],
                      stockBookings: [.init(itemID: "s1", grams: 2.5), .init(itemID: "s2", grams: 0.75)], measuredPH: 5.6,
                      bestBefore: Date(timeIntervalSinceReferenceDate: 825_776_000), remainingGrams: 40, rating: 4,
                      notes: "etwas fester als sonst")
    }

    // MARK: Helpers

    private static func expect(_ condition: Bool, _ message: @autoclosure () -> String) throws {
        if !condition { throw ContractViolation(description: message()) }
    }
}
