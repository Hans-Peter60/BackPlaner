//
//  CareDemoData.swift
//  CarePlanner
//
//  Development builds only: with the launch argument -CareDemoData the
//  library gets an example fat phase on stock and a cream made from it
//  (our own example values, not a published recipe), to look at the
//  recipe page and the batches without typing.
//

#if DEBUG
import BakePlannerCore
import Foundation

enum CareDemoData {

    static var isRequested: Bool { ProcessInfo.processInfo.arguments.contains("-CareDemoData") }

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
    }
}
#endif
