//
//  CareDemoData.swift
//  CarePlanner
//
//  Development builds only: with the launch argument -CareDemoData the
//  library gets an example fat phase on stock, a cream and a lotion made
//  from it, a shower gel, a lip balm and a deodorant, with a few batches
//  (our own example values, not published recipes), to look at the app
//  and take the store pictures without typing.
//

#if DEBUG
import BakePlannerCore
import Foundation
import SwiftUI

enum CareDemoData {

    static var isRequested: Bool { ProcessInfo.processInfo.arguments.contains("-CareDemoData") }

    /// `-CareResetData`: starts from an empty store, so the demo data is
    /// seeded again in the language of the run — without reinstalling,
    /// which would ask for the notification permission once more.
    static func resetIfRequested() {
        guard ProcessInfo.processInfo.arguments.contains("-CareResetData") else { return }
        let support = URL.applicationSupportDirectory.appendingPathComponent("CarePlanner")
        try? FileManager.default.removeItem(at: support)
        if let bundle = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundle)
        }
    }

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
                          bestBefore: Calendar.current.date(byAdding: .day, value: 10, to: .now)),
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
            library.save(localized(fatPhase))
            library.save(localized(cream))
            library.makeBatch(localized(fatPhase), CosmeticSelection(), factor: 1)
        }
        if library.stockItems.isEmpty {
            for item in stock { library.save(item) }
        }
        // The further recipes, with tags, a favourite and a few batches: one
        // shower gel used up, so the stirring day has something to refill.
        if library.recipe(id: showerGel.id) == nil {
            var gel = localized(showerGel)
            gel.tags = ["Dusche", "Sommer"].map(text)
            var body = localized(lotion)
            body.tags = ["Körper"].map(text)
            body.isFavorite = true
            var lip = localized(lipBalm)
            lip.tags = ["Lippen", "Winter", "Geschenk"].map(text)
            var deodorant = localized(deo)
            deodorant.tags = ["Sommer"].map(text)
            for recipe in [gel, body, lip, deodorant] { library.save(recipe) }
            if var cream = library.recipe(id: cream.id), cream.tags.isEmpty {
                cream.tags = ["Hand", "Winter"].map(text)
                cream.isFavorite = true
                library.save(cream)
            }
            if let made = library.makeBatch(gel, CosmeticSelection(preservationID: "demo-sh-euxyl"), factor: 2) {
                var used = made.batch
                used.usedUpAt = .now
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
                latest.notes = text("Genau richtig")
                library.save(latest)
            }
            // Two earlier lotion batches, kept without stock bookings, so the pH chart has a run.
            let calendar = Calendar.current
            // They differ the way batches do, for "Chargen vergleichen": size,
            // a few more drops of lavender, rating, notes and the looks after.
            let earlier: [(weeksAgo: Int, ph: Double, factor: Double, lavender: Double, rating: Int, note: String, looked: String)] = [
                (10, 5.2, 1, 10, 3, "Etwas zu flüssig", "Riecht schwächer"),
                (5, 5.4, 1.5, 6, 4, "Mehr Lavendel wäre schön", ""),
            ]
            for item in earlier {
                let madeAt = calendar.date(byAdding: .day, value: -7 * item.weeksAgo, to: .now) ?? .now
                var older = CosmeticBatch(recipeID: lotion.id, recipeName: text(lotion.name), madeAt: madeAt, factor: item.factor,
                                          selection: CosmeticSelection(preservationID: "demo-lo-euxyl"),
                                          actuals: item.lavender == 6 ? [:] : ["demo-lo4": CosmeticQuantity(item.lavender, .drop)],
                                          measuredPH: item.ph,
                                          bestBefore: calendar.date(byAdding: .day, value: 90, to: madeAt) ?? madeAt,
                                          rating: item.rating, notes: text(item.note))
                let week = { (weeks: Int) in calendar.date(byAdding: .day, value: 7 * weeks, to: madeAt) ?? madeAt }
                older.observations = [CosmeticBatchObservation(observedAt: week(1), unchanged: true),
                                      CosmeticBatchObservation(observedAt: week(4), unchanged: item.looked.isEmpty, note: text(item.looked))]
                if item.weeksAgo > 6 { older.usedUpAt = .now }
                library.save(older)
            }
        }
        addPhotos(library)
        planStirDay(library)
    }

    // MARK: Photos

    /// `-CareDemoPhotos <folder>`: the pictures `<recipe id>.jpg` from a
    /// folder on the Mac (the simulator reads it), for recipes without one —
    /// docs/careplanner/appstore/demo/pictures holds those of the store pictures.
    @MainActor
    private static func addPhotos(_ library: CareLibrary) {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-CareDemoPhotos"), index + 1 < arguments.count else { return }
        let folder = URL(fileURLWithPath: arguments[index + 1])
        for recipe in library.recipes where recipe.photoID == nil {
            guard let data = try? Data(contentsOf: folder.appendingPathComponent("\(recipe.id).jpg")),
                  let photoID = CarePhotoStore.add(data) else { continue }
            library.setPhoto(photoID, ofRecipe: recipe.id)
        }
    }

    // MARK: Store pictures

    /// `-CareScreen <screen>`: the app opens on one of the store pictures.
    enum Screen: String {
        case recipe, result, stirday, stirmode, batches, label, percent, compare, paywall
    }

    static var screen: Screen? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-CareScreen"), index + 1 < arguments.count else { return nil }
        return Screen(rawValue: arguments[index + 1])
    }

    /// The stirring day of the store pictures: the used-up shower gel, a
    /// lotion and lip balm, planned once.
    @MainActor
    private static func planStirDay(_ library: CareLibrary) {
        guard screen == .stirday || screen == .stirmode, library.stirDay == nil else { return }
        library.save(CosmeticStirDay(createdAt: .now, entries: [
            .init(recipeID: showerGel.id, factor: 2, selection: CosmeticSelection(preservationID: "demo-sh-euxyl")),
            .init(recipeID: lotion.id, factor: 1, selection: CosmeticSelection(preservationID: "demo-lo-euxyl")),
            .init(recipeID: lipBalm.id, factor: 2),
        ]))
    }

    /// What the app shows first for `screen`; the recipe pages and the
    /// batches open inside the tabs through CareRequests.
    @MainActor
    @ViewBuilder
    static func view(for screen: Screen, library: CareLibrary) -> some View {
        switch screen {
        case .stirday:
            StirDayView()
        case .stirmode:
            if let day = library.stirDay {
                StirModeView(day: day, recipes: library.recipesByID)
            }
        case .label:
            if let batch = library.batches.filter({ $0.recipeID == lotion.id }).max(by: { $0.madeAt < $1.madeAt }) {
                BatchLabelView(batch: batch)
            }
        case .percent:
            // The hand cream written in percent of 100 g, the water filling
            // the rest – only in the editor, nothing is saved.
            RecipeEditorView(recipe: percentCream(library), isNew: false)
        case .compare:
            if let recipe = library.recipe(id: lotion.id),
               let comparison = CosmeticBatchComparison.of(recipeID: recipe.id, batches: library.batches, recipe: recipe) {
                NavigationStack {
                    BatchComparisonView(comparison: comparison, recipe: recipe)
                }
            }
        case .paywall:
            CareProPaywallView()
        case .recipe, .result, .batches:
            RootTabView()
                .onAppear {
                    if screen == .batches {
                        CareRequests.shared.tab = .batches
                    } else {
                        CareRequests.shared.open(recipeID: cream.id, stirring: false)
                    }
                }
        }
    }

    /// The hand cream as a formula in percent: 100 g, water filling the rest.
    @MainActor
    private static func percentCream(_ library: CareLibrary) -> CosmeticRecipe {
        let materials = library.materialsByID, recipes = library.recipesByID
        var recipe = CosmeticPercentFormula.start(library.recipe(id: cream.id) ?? cream, materials: materials, recipes: recipes)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials, recipes: recipes)
        let water = recipe.blocks.flatMap(\.positions).first { position in
            guard case .material(let id) = position.content else { return false }
            return CosmeticPercentFormula.canFill(position, in: recipe) && materials[id]?.category == .water
        }
        CosmeticPercentFormula.setFiller(water?.id, in: &recipe, materials: materials, recipes: recipes)
        return recipe
    }

    // MARK: English and French

    /// The demo texts in the app's language: German, English or French.
    static func text(_ german: String) -> String {
        switch AppSettings.languageCode {
        case "en": return translations[german]?.en ?? german
        case "fr": return translations[german]?.fr ?? german
        default: return german
        }
    }

    static func localized(_ recipe: CosmeticRecipe) -> CosmeticRecipe {
        var copy = recipe
        copy.name = text(recipe.name)
        copy.blocks = recipe.blocks.map { block in
            var block = block
            block.name = text(block.name)
            if case .choice(let group) = block.kind { block.kind = .choice(group: text(group)) }
            return block
        }
        copy.preservations = recipe.preservations.map { preservation in
            var preservation = preservation
            preservation.name = text(preservation.name)
            return preservation
        }
        copy.steps = recipe.steps.map { step in
            var step = step
            step.text = text(step.text)
            return step
        }
        return copy
    }

    private static let translations: [String: (en: String, fr: String)] = [
        "Fettphase mit Sheabutter": ("Fat phase with shea butter", "Phase grasse au karité"),
        "Handcreme": ("Hand cream", "Crème pour les mains"),
        "Genau richtig": ("Just right", "Parfait"),
        "Etwas zu flüssig": ("A little too runny", "Un peu trop liquide"),
        "Riecht schwächer": ("Smells fainter", "Sent moins fort"),
        "Mehr Lavendel wäre schön": ("A little more lavender would be nice", "Un peu plus de lavande serait bien"),
        "Duschgel Orange": ("Orange shower gel", "Gel douche orange"),
        "Bodylotion Lavendel": ("Lavender body lotion", "Lait corporel lavande"),
        "Lippenbalsam": ("Lip balm", "Baume à lèvres"),
        "Deo-Roller Lemongras": ("Lemongrass roll-on deodorant", "Déodorant roll-on citronnelle"),
        "Fettphase": ("Fat phase", "Phase grasse"),
        "Ansatz": ("Base", "Base"),
        "Wirkstoffe": ("Actives", "Actifs"),
        "Lavendel": ("Lavender", "Lavande"),
        "Orange": ("Orange", "Orange"),
        "Tenside": ("Surfactants", "Tensioactifs"),
        "Pflege und Duft": ("Care and scent", "Soin et parfum"),
        "Balsam": ("Balm", "Baume"),
        "Deo": ("Deodorant", "Déodorant"),
        "Duft": ("Scent", "Parfum"),
        "ohne, Kühlschrank": ("none, fridge", "sans, au réfrigérateur"),
        "Alles im Wasserbad aufschmelzen": ("Melt everything in a water bath", "Faire fondre le tout au bain-marie"),
        "In ein Schraubglas füllen und im Kühlschrank aufbewahren":
            ("Fill into a screw-top jar and keep in the fridge", "Verser dans un bocal à vis et garder au réfrigérateur"),
        "Fettphase erwärmen": ("Warm the fat phase", "Chauffer la phase grasse"),
        "Wasser aufkochen und abkühlen lassen": ("Boil the water and let it cool", "Faire bouillir l’eau et la laisser refroidir"),
        "Wasser in die Fettphase rühren und kalt rühren":
            ("Stir the water into the fat phase and stir until cool", "Incorporer l’eau à la phase grasse et remuer jusqu’à refroidissement"),
        "Wirkstoffe und Duft einrühren": ("Stir in the actives and scent", "Incorporer les actifs et le parfum"),
        "Tenside und Wasser kalt verrühren, ohne Schaum zu schlagen":
            ("Mix surfactants and water cold without whipping up foam", "Mélanger à froid tensioactifs et eau sans faire mousser"),
        "Glycerin, Duft und Konservierer einrühren": ("Stir in glycerin, scent and preservative", "Incorporer glycérine, parfum et conservateur"),
        "Wasser erwärmen": ("Warm the water", "Chauffer l’eau"),
        "Wasser einrühren und kalt rühren": ("Stir in the water and stir until cool", "Incorporer l’eau et remuer jusqu’à refroidissement"),
        "Wachs, Butter und Öl im Wasserbad schmelzen": ("Melt wax, butter and oil in a water bath", "Faire fondre cire, beurre et huile au bain-marie"),
        "Vitamin E einrühren und in Hülsen gießen": ("Stir in the vitamin E and pour into tubes", "Incorporer la vitamine E et couler dans les tubes"),
        "Natron im Wasser lösen": ("Dissolve the baking soda in the water", "Dissoudre le bicarbonate dans l’eau"),
        "Weingeist und Duft zugeben, in Roller füllen": ("Add ethanol and scent, fill into the roller", "Ajouter l’alcool et le parfum, remplir le roll-on"),
        "Dusche": ("Shower", "Douche"),
        "Sommer": ("Summer", "Été"),
        "Körper": ("Body", "Corps"),
        "Lippen": ("Lips", "Lèvres"),
        "Winter": ("Winter", "Hiver"),
        "Geschenk": ("Gift", "Cadeau"),
        "Hand": ("Hands", "Mains"),
    ]
}
#endif
