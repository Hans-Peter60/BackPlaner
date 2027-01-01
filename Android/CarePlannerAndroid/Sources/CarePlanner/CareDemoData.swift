//
//  CareDemoData.swift
//  CarePlanner (Android)
//
//  The iPhone's demo data (CarePlanner/CarePlanner/CareDemoData.swift),
//  asked for with the intent extra CareDemoData
//  (`adb shell am start -n de.hpm64625.careplanner/care.planner.MainActivity --ez CareDemoData true`,
//  read in Main.kt) instead of a launch argument. Only adds what is not
//  there yet. With it the
//  library gets an example fat phase on stock, a cream and a lotion made
//  from it, a shower gel, a lip balm and a deodorant, with a few batches
//  (our own example values, not published recipes), to look at the app
//  and take the store pictures without typing.
//

import BakePlannerCore
import Foundation

enum CareDemoData {

    /// Set from Main.kt when the activity was started with the extra.
    nonisolated(unsafe) static var isRequested = false

    static let fatPhase = CosmeticRecipe(id: "demo-fat", name: "Fettphase mit Sheabutter", productType: .emulsion, isIntermediate: true, blocks: [
        CosmeticBlock(id: "demo-fat-block", name: "Fettphase", role: .fatPhase, positions: [
            .material("starter-emulsan", .init(20, .gram), position: "demo-f1"),
            .material("starter-shea", .init(10, .gram), position: "demo-f2"),
            .material("starter-almond", .init(40, .milliliter), position: "demo-f3"),
            .material("starter-jojoba", .init(10, .milliliter), position: "demo-f4"),
        ]),
    ], steps: [
        CosmeticStep(id: "demo-fs1", text: "Alles im Wasserbad aufschmelzen", temperature: .init(70, .heatTo)),
        CosmeticStep(id: "demo-fs2", text: "In ein Schraubglas füllen und im Kühlschrank aufbewahren"),
    ], storageLifeDays: 365)

    static let cream = CosmeticRecipe(id: "demo-cream", name: "Handcreme", productType: .emulsion, blocks: [
        CosmeticBlock(id: "demo-base", name: "Ansatz", positions: [
            CosmeticPosition(id: "demo-fat-use", .intermediate(recipeID: "demo-fat"), .init(10, .gram)),
            .material("starter-water", .init(20, .milliliter), position: "demo-water"),
        ]),
        CosmeticBlock(id: "demo-actives", name: "Wirkstoffe", role: .actives, positions: [
            .material("starter-panthenol", .init(0.5, .measuringSpoon), position: "demo-a1"),
            .material("starter-glycerin", .init(0.5, .measuringSpoon), position: "demo-a2"),
            .material("starter-vitamine", .init(4, .drop), position: "demo-a3"),
        ]),
        CosmeticBlock(id: "demo-lavender", name: "Lavendel", role: .fragrance, kind: .choice(group: "Duft"), positions: [
            .material("starter-lavender", .init(3, .drop), position: "demo-d1"),
        ]),
        CosmeticBlock(id: "demo-orange", name: "Orange", role: .fragrance, kind: .choice(group: "Duft"), positions: [
            .material("starter-orange", .init(3, .drop), position: "demo-d2"),
        ]),
    ], preservations: [
        CosmeticPreservation(id: "demo-euxyl", name: "Euxyl", positions: [
            .material("starter-euxyl", .init(3, .drop), position: "demo-p1", followsDosingRule: true),
        ], shelfLifeDays: 90),
        CosmeticPreservation(id: "demo-none", name: "ohne, Kühlschrank", shelfLifeDays: 7, storage: .fridge),
    ], steps: [
        CosmeticStep(id: "demo-s1", text: "Fettphase erwärmen", positionIDs: ["demo-fat-use"], temperature: .init(70, .heatTo)),
        CosmeticStep(id: "demo-s2", text: "Wasser aufkochen und abkühlen lassen", positionIDs: ["demo-water"], temperature: .init(70, .coolTo)),
        CosmeticStep(id: "demo-s3", text: "Wasser in die Fettphase rühren und kalt rühren", temperature: .init(30, .coolTo),
                     after: ["demo-s1", "demo-s2"]),
        CosmeticStep(id: "demo-s4", text: "Wirkstoffe und Duft einrühren", positionIDs: ["demo-a1", "demo-a2", "demo-a3", "demo-d1", "demo-d2"]),
    ])

    /// A little on the shelf: enough panthenol, too little glycerin.
    static let stock = [
        CosmeticStockItem(id: "demo-stock-panthenol", materialID: "starter-panthenol", grams: 50),
        CosmeticStockItem(id: "demo-stock-glycerin", materialID: "starter-glycerin", grams: 1),
        CosmeticStockItem(id: "demo-stock-almond", materialID: "starter-almond", grams: 250,
                          bestBefore: Calendar.current.date(byAdding: .day, value: 10, to: Date())),
    ]

    /// More recipes for the store pictures: a shower gel, a body lotion from
    /// the fat phase, a lip balm and a deodorant (own example values).
    static let showerGel = CosmeticRecipe(id: "demo-shower", name: "Duschgel Orange", productType: .surfactant, blocks: [
        CosmeticBlock(id: "demo-sh-base", name: "Tenside", positions: [
            .material("starter-sugar", .init(30, .gram), position: "demo-sh1"),
            .material("starter-betaine", .init(20, .gram), position: "demo-sh2"),
            .material("starter-water", .init(50, .milliliter), position: "demo-sh3"),
        ]),
        CosmeticBlock(id: "demo-sh-care", name: "Pflege und Duft", role: .actives, positions: [
            .material("starter-glycerin", .init(1, .teaspoon), position: "demo-sh4"),
            .material("starter-orange", .init(8, .drop), position: "demo-sh5"),
        ]),
    ], preservations: [
        CosmeticPreservation(id: "demo-sh-euxyl", name: "Euxyl", positions: [
            .material("starter-euxyl", .init(10, .drop), position: "demo-sh6", followsDosingRule: true),
        ], shelfLifeDays: 120),
    ], steps: [
        CosmeticStep(id: "demo-shs1", text: "Tenside und Wasser kalt verrühren, ohne Schaum zu schlagen", positionIDs: ["demo-sh1", "demo-sh2", "demo-sh3"]),
        CosmeticStep(id: "demo-shs2", text: "Glycerin, Duft und Konservierer einrühren", positionIDs: ["demo-sh4", "demo-sh5", "demo-sh6"]),
    ])

    static let lotion = CosmeticRecipe(id: "demo-lotion", name: "Bodylotion Lavendel", productType: .emulsion, blocks: [
        CosmeticBlock(id: "demo-lo-base", name: "Ansatz", positions: [
            CosmeticPosition(id: "demo-lo1", .intermediate(recipeID: "demo-fat"), .init(15, .gram)),
            .material("starter-water", .init(85, .milliliter), position: "demo-lo2"),
        ]),
        CosmeticBlock(id: "demo-lo-act", name: "Wirkstoffe", role: .actives, positions: [
            .material("starter-glycerin", .init(1, .teaspoon), position: "demo-lo3"),
            .material("starter-lavender", .init(6, .drop), position: "demo-lo4"),
        ]),
    ], preservations: [
        CosmeticPreservation(id: "demo-lo-euxyl", name: "Euxyl", positions: [
            .material("starter-euxyl", .init(10, .drop), position: "demo-lo5", followsDosingRule: true),
        ], shelfLifeDays: 90),
    ], steps: [
        CosmeticStep(id: "demo-los1", text: "Fettphase erwärmen", positionIDs: ["demo-lo1"], temperature: .init(70, .heatTo)),
        CosmeticStep(id: "demo-los2", text: "Wasser erwärmen", positionIDs: ["demo-lo2"], temperature: .init(70, .heatTo)),
        CosmeticStep(id: "demo-los3", text: "Wasser einrühren und kalt rühren", temperature: .init(30, .coolTo), after: ["demo-los1", "demo-los2"]),
        CosmeticStep(id: "demo-los4", text: "Glycerin, Duft und Konservierer einrühren", positionIDs: ["demo-lo3", "demo-lo4", "demo-lo5"]),
    ])

    static let lipBalm = CosmeticRecipe(id: "demo-lip", name: "Lippenbalsam", productType: .anhydrous,
                                        yield: CosmeticQuantity(4, .piece), blocks: [
        CosmeticBlock(id: "demo-li-base", name: "Balsam", positions: [
            .material("starter-beeswax", .init(4, .gram), position: "demo-li1"),
            .material("starter-cocoa", .init(4, .gram), position: "demo-li2"),
            .material("starter-almond", .init(8, .milliliter), position: "demo-li3"),
            .material("starter-vitamine", .init(3, .drop), position: "demo-li4"),
        ]),
    ], steps: [
        CosmeticStep(id: "demo-lis1", text: "Wachs, Butter und Öl im Wasserbad schmelzen", positionIDs: ["demo-li1", "demo-li2", "demo-li3"],
                     temperature: .init(70, .heatTo)),
        CosmeticStep(id: "demo-lis2", text: "Vitamin E einrühren und in Hülsen gießen", positionIDs: ["demo-li4"]),
    ])

    static let deo = CosmeticRecipe(id: "demo-deo", name: "Deo-Roller Lemongras", productType: .gel, blocks: [
        CosmeticBlock(id: "demo-de-base", name: "Deo", positions: [
            .material("starter-water", .init(40, .milliliter), position: "demo-de1"),
            .material("starter-spirit", .init(10, .milliliter), position: "demo-de2"),
            .material("starter-soda", .init(1, .teaspoon), position: "demo-de3"),
            .material("starter-lemongrass", .init(5, .drop), position: "demo-de4"),
        ]),
    ], steps: [
        CosmeticStep(id: "demo-des1", text: "Natron im Wasser lösen", positionIDs: ["demo-de1", "demo-de3"]),
        CosmeticStep(id: "demo-des2", text: "Weingeist und Duft zugeben, in Roller füllen", positionIDs: ["demo-de2", "demo-de4"]),
    ])

    /// Adds the two recipes and a fat phase batch once, and the shelf once.
    @MainActor
    static func seed(_ library: CareLibrary) {
        guard isRequested else { return }
        if library.recipe(id: fatPhase.id) == nil {
            library.save(fatPhase)
            library.save(cream)
            library.makeBatch(fatPhase, CosmeticSelection(), factor: 1)
        }
        if library.stockItems.isEmpty {
            for item in stock { library.save(item) }
        }
        // The further recipes, with tags, a favourite and a few batches: one
        // shower gel used up, so the stirring day has something to refill.
        if library.recipe(id: showerGel.id) == nil {
            var gel = showerGel
            gel.tags = ["Dusche", "Sommer"]
            var body = lotion
            body.tags = ["Körper"]
            body.isFavorite = true
            var lip = lipBalm
            lip.tags = ["Lippen", "Winter", "Geschenk"]
            var deodorant = deo
            deodorant.tags = ["Sommer"]
            for recipe in [gel, body, lip, deodorant] { library.save(recipe) }
            if var cream = library.recipe(id: cream.id), cream.tags.isEmpty {
                cream.tags = ["Hand", "Winter"]
                cream.isFavorite = true
                library.save(cream)
            }
            if let made = library.makeBatch(gel, CosmeticSelection(preservationID: "demo-sh-euxyl"), factor: 2) {
                var used = made.batch
                used.usedUpAt = Date()
                library.save(used)
            }
            library.makeBatch(lip, CosmeticSelection(), factor: 2)
            library.makeBatch(body, CosmeticSelection(preservationID: "demo-lo-euxyl"), factor: 1)
        }

        // Prices and pH values, so the cost and pH sections have something to
        // show; added to demo stores seeded before as well.
        if library.materialsByID["starter-jojoba"]?.packPrice == nil {
            let prices: [(String, Double, Double)] = [
                ("starter-jojoba", 12.90, 86), ("starter-almond", 7.90, 228), ("starter-shea", 8.50, 250), ("starter-emulsan", 5.50, 100),
                ("starter-euxyl", 5.90, 50), ("starter-glycerin", 4.50, 315), ("starter-panthenol", 6.90, 36), ("starter-vitamine", 5.90, 29),
                ("starter-lavender", 6.50, 9.2), ("starter-orange", 4.90, 9.2), ("starter-lemongrass", 5.90, 9.2), ("starter-betaine", 5.90, 260),
                ("starter-sugar", 6.90, 275), ("starter-beeswax", 6.90, 100), ("starter-cocoa", 7.90, 200), ("starter-water", 0.90, 1000),
                ("starter-soda", 2.50, 500), ("starter-starch", 1.50, 400), ("starter-spirit", 9.90, 395),
            ]
            for (id, price, grams) in prices {
                guard var material = library.materialsByID[id] else { continue }
                material.packPrice = price
                material.packGrams = grams
                library.save(material)
            }
        }
        if !library.batches.contains(where: { $0.measuredPH != nil }) {
            if var latest = library.batches.first(where: { $0.recipeID == lotion.id }) {
                latest.measuredPH = 5.6
                latest.rating = 5
                latest.notes = "Genau richtig"
                library.save(latest)
            }
            // Two earlier lotion batches, kept without stock bookings, so the pH chart has a run.
            let calendar = Calendar.current
            // They differ the way batches do, for "Chargen vergleichen" (as on
            // the iPhone): size, a few more drops of lavender, rating, notes
            // and the looks after.
            let earlier: [(weeksAgo: Int, ph: Double, factor: Double, lavender: Double, rating: Int, note: String, looked: String)] = [
                (10, 5.2, 1, 10, 3, "Etwas zu flüssig", "Riecht schwächer"),
                (5, 5.4, 1.5, 6, 4, "Mehr Lavendel wäre schön", ""),
            ]
            for item in earlier {
                let madeAt = calendar.date(byAdding: .day, value: -7 * item.weeksAgo, to: Date()) ?? Date()
                var older = CosmeticBatch(recipeID: lotion.id, recipeName: lotion.name, madeAt: madeAt, factor: item.factor,
                                          selection: CosmeticSelection(preservationID: "demo-lo-euxyl"),
                                          actuals: item.lavender == 6 ? [:] : ["demo-lo4": CosmeticQuantity(item.lavender, .drop)],
                                          measuredPH: item.ph,
                                          bestBefore: calendar.date(byAdding: .day, value: 90, to: madeAt) ?? madeAt,
                                          rating: item.rating, notes: item.note)
                let week = { (weeks: Int) in calendar.date(byAdding: .day, value: 7 * weeks, to: madeAt) ?? madeAt }
                older.observations = [CosmeticBatchObservation(observedAt: week(1), unchanged: true),
                                      CosmeticBatchObservation(observedAt: week(4), unchanged: item.looked.isEmpty, note: item.looked)]
                if item.weeksAgo > 6 { older.usedUpAt = Date() }
                library.save(older)
            }
        }
    }
}
