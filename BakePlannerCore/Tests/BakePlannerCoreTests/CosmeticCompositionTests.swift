import Foundation
import Testing
@testable import BakePlannerCore

/// Raw materials and the six example recipes of docs/careplanner/Idee-Kosmetik.md,
/// in our own words: only amounts and structure, no recipe texts.
private enum Fixture {
    static let water = CosmeticMaterial(id: "water", name: "Wasser", category: .water, inci: [.init("Aqua")], density: 1)
    static let betaine = CosmeticMaterial(id: "betaine", name: "Betain", category: .surfactant,
                                          inci: [.init("Cocamidopropyl Betaine", share: 0.3), .init("Aqua")])
    static let collagen = CosmeticMaterial(id: "collagen", name: "Collagentensid", category: .surfactant)
    static let mild = CosmeticMaterial(id: "mild", name: "Sanfttensid", category: .surfactant)
    static let face = CosmeticMaterial(id: "face", name: "Facetensid", category: .surfactant)
    static let tensoderm = CosmeticMaterial(id: "tensoderm", name: "Tensoderm", synonyms: ["Rewoderm"], category: .thickener,
                                            notes: [.init(.handling, "vorher im Wasserbad erwärmen, 2 Minuten quellen lassen")])
    static let panthenol = CosmeticMaterial(id: "panthenol", name: "D-Panthenol", category: .active, density: 1.2)
    static let glycerin = CosmeticMaterial(id: "glycerin", name: "Glycerin", category: .active, inci: [.init("Glycerin")], density: 1.26)
    static let lecithin = CosmeticMaterial(id: "lecithin", name: "Fluidlecithin Super", category: .emulsifier, makesProductSensitive: true)
    static let haarsoft = CosmeticMaterial(id: "haarsoft", name: "Haarsoft", category: .active)
    static let kalkex = CosmeticMaterial(id: "kalkex", name: "Kalkex", category: .phAdjuster)
    static let euxyl = CosmeticMaterial(id: "euxyl", name: "Euxyl", category: .preservative,
                                        dosingRule: .init(CosmeticQuantity(1, .drop), perGrams: 10))
    static let biogard = CosmeticMaterial(id: "biogard", name: "Biogard", category: .preservative, usageRange: 0.002...0.01)
    static let baseWater = CosmeticMaterial(id: "basewater", name: "Kosmetisches Basiswasser", category: .preservative)
    static let spirit = CosmeticMaterial(id: "spirit", name: "Weingeist", category: .preservative, density: 0.79)
    static let litsea = CosmeticMaterial(id: "litsea", name: "Litsea cubeba", category: .fragrance)
    static let orange = CosmeticMaterial(id: "orange", name: "Orangenöl", category: .fragrance)
    static let mandarin = CosmeticMaterial(id: "mandarin", name: "Mandarinenöl", category: .fragrance)
    static let emulsan = CosmeticMaterial(id: "emulsan", name: "Emulsan", category: .emulsifier)
    static let shea = CosmeticMaterial(id: "shea", name: "Sheabutter", category: .butter, bulkDensity: 0.8)
    static let squalane = CosmeticMaterial(id: "squalane", name: "Squalan", category: .oil, density: 0.81)
    static let jojoba = CosmeticMaterial(id: "jojoba", name: "Jojobaöl", category: .oil, inci: [.init("Simmondsia Chinensis Seed Oil")], density: 0.86)
    static let avocado = CosmeticMaterial(id: "avocado", name: "Avocadoöl", category: .oil, density: 0.91)
    static let wheatGerm = CosmeticMaterial(id: "wheatgerm", name: "Weizenkeimöl", category: .oil, density: 0.92)
    static let liposomes = CosmeticMaterial(id: "liposomes", name: "Liposomen-Gel 20 %", category: .active)
    static let vitaminE = CosmeticMaterial(id: "vitamine", name: "Vitamin-E-Acetat", category: .active, density: 0.95)
    static let seaBuckthorn = CosmeticMaterial(id: "seabuckthorn", name: "Sanddornkernöl", category: .oil)
    static let beeswax = CosmeticMaterial(id: "beeswax", name: "Bienenwachs", category: .wax, inci: [.init("Cera Alba")], bulkDensity: 0.6)
    static let cocoa = CosmeticMaterial(id: "cocoa", name: "Kakaobutter", category: .butter, bulkDensity: 0.4)
    static let bisabolol = CosmeticMaterial(id: "bisabolol", name: "Alpha-Bisabolol", category: .active)
    static let starch = CosmeticMaterial(id: "starch", name: "Speisestärke", category: .thickener, bulkDensity: 0.55)
    static let soda = CosmeticMaterial(id: "soda", name: "Natron", category: .other, bulkDensity: 1.1)

    static let materials: [String: CosmeticMaterial] = Dictionary(uniqueKeysWithValues: [
        water, betaine, collagen, mild, face, tensoderm, panthenol, glycerin, lecithin, haarsoft, kalkex, euxyl, biogard,
        baseWater, spirit, litsea, orange, mandarin, emulsan, shea, squalane, jojoba, avocado, wheatGerm, liposomes, vitaminE,
        seaBuckthorn, beeswax, cocoa, bisabolol, starch, soda,
    ].map { ($0.id, $0) })

    /// 1: mild shower gel with a morning or an evening scent.
    static let showerGel = CosmeticRecipe(id: "showergel", name: "Duschgel, mild", productType: .surfactant, blocks: [
        CosmeticBlock(name: "Basis", positions: [
            .material("water", .init(70, .milliliter)),
            .material("betaine", .init(35, .milliliter)),
            .material("collagen", .init(25, .milliliter)),
            .material("tensoderm", .init(1, .measuringSpoon, upTo: 2)),
            .material("panthenol", .init(15, .drop)),
            .material("haarsoft", .init(1, .teaspoon), position: "regrease", optional: true),
        ]),
        CosmeticBlock(id: "morning", name: "Guten Morgen", role: .fragrance, kind: .choice(group: "scent"), positions: [
            .material("litsea", .init(15, .drop)), .material("orange", .init(20, .drop)),
        ]),
        CosmeticBlock(id: "evening", name: "Guten Abend", role: .fragrance, kind: .choice(group: "scent"), positions: [
            .material("mandarin", .init(30, .drop)),
        ]),
    ], preservations: [
        CosmeticPreservation(id: "euxyl", name: "Euxyl", positions: [.material("euxyl", .init(14, .drop))], shelfLifeDays: 90),
    ])

    /// The fat phase of example 2, made on stock and kept a year in the fridge.
    static let fatPhase = CosmeticRecipe(id: "fatphase", name: "Fettphase Emulsan", productType: .emulsion, isIntermediate: true, blocks: [
        CosmeticBlock(name: "Fettphase", role: .fatPhase, positions: [
            .material("emulsan", .init(22, .gram)),
            .material("shea", .init(10, .gram)),
            .material("squalane", .init(3, .milliliter)),
            .material("jojoba", .init(9, .milliliter)),
            .material("wheatgerm", .init(45, .milliliter)),
        ]),
    ], storageLifeDays: 365)

    /// 2: cream, 10 g fat phase to 20 g water (1:2), actives, Biogard.
    static let cream = CosmeticRecipe(id: "cream", name: "Creme, reife Haut", productType: .emulsion, blocks: [
        CosmeticBlock(name: "Ansatz", positions: [
            CosmeticPosition(id: "fat", .intermediate(recipeID: "fatphase"), .init(10, .gram)),
            .material("water", .init(20, .gram)),
        ]),
        CosmeticBlock(name: "Wirkstoffe", role: .actives, positions: [
            .material("liposomes", .init(0.5, .measuringSpoon)),
            .material("panthenol", .init(0.5, .measuringSpoon)),
            .material("vitamine", .init(0.5, .measuringSpoon)),
            .material("glycerin", .init(0.5, .measuringSpoon)),
            .material("seabuckthorn", .init(0.5, .measuringSpoon)),
        ]),
    ], preservations: [
        CosmeticPreservation(id: "biogard", name: "Biogard", positions: [.material("biogard", .init(4, .drop))], shelfLifeDays: 90, storage: .fridge),
        CosmeticPreservation(id: "none", name: "ohne", shelfLifeDays: 7, storage: .fridge),
    ])

    /// 3: body lotion, where Basiswasser takes the place of part of the water.
    static let lotion = CosmeticRecipe(id: "lotion", name: "Bodylotion", productType: .emulsion, blocks: [
        CosmeticBlock(name: "Ansatz", positions: [
            CosmeticPosition(id: "fat", .intermediate(recipeID: "fatphase"), .init(30, .gram)),
            .material("water", .init(90, .milliliter), position: "lotionwater"),
        ]),
    ], preservations: [
        CosmeticPreservation(id: "basewater", name: "Basiswasser", positions: [
            .material("basewater", .init(11, .milliliter),
                      replaces: .init(positionID: "lotionwater", quantity: .init(11, .milliliter))),
        ], shelfLifeDays: 90),
    ])

    /// 4: wash gel; lecithin or Haarsoft or plant oil; Euxyl by its rule, if at all.
    static let washGel = CosmeticRecipe(id: "washgel", name: "Waschgel", productType: .surfactant, blocks: [
        CosmeticBlock(name: "Basis", positions: [
            .material("water", .init(100, .milliliter)),
            .material("mild", .init(3, .teaspoon)),
            .material("face", .init(40, .milliliter)),
            .material("collagen", .init(26, .milliliter)),
            .material("lecithin", .init(4, .milliliter), position: "regreaser", alternatives: [
                [.material("haarsoft", .init(4, .milliliter))], [.material("avocado", .init(4, .milliliter))],
            ]),
            .material("panthenol", .init(2, .teaspoon)),
            .material("glycerin", .init(4, .milliliter)),
            .material("tensoderm", .init(16, .milliliter, approximate: true)),
            .material("kalkex", .init(40, .drop, approximate: true)),
            .material("euxyl", .init(19, .drop), position: "euxyl", optional: true, followsDosingRule: true),
        ]),
    ])

    /// 5: deodorant roller, starch gel with soda; Basiswasser or spirit.
    static let deo = CosmeticRecipe(id: "deo", name: "Deoroller mit Natron", productType: .gel, blocks: [
        CosmeticBlock(name: "Basis", positions: [
            .material("water", .init(37, .milliliter)),
            .material("basewater", .init(3, .milliliter), position: "alcohol", alternatives: [[.material("spirit", .init(3, .milliliter))]]),
            .material("starch", .init(0.5, .teaspoon, upTo: 1)),
            .material("soda", .init(1, .teaspoon)),
        ]),
    ])

    /// 6: lip balm for about five sticks; beeswax alone or cocoa butter with less beeswax.
    static let lipBalm = CosmeticRecipe(id: "lipbalm", name: "Lippenpflegestift", productType: .anhydrous, yield: .init(5, .piece), blocks: [
        CosmeticBlock(name: "Fette und Wachse", role: .fatPhase, positions: [
            .material("jojoba", .init(15, .milliliter), position: "oil", alternatives: [[.material("avocado", .init(15, .milliliter))]]),
            .material("beeswax", .init(4, .measuringSpoon), position: "wax", alternatives: [[
                .material("cocoa", .init(3, .gram)), .material("beeswax", .init(3, .gram)),
            ]]),
            .material("shea", .init(2, .gram)),
            .material("bisabolol", .init(4, .drop)),
            .material("vitamine", .init(4, .drop)),
        ]),
    ])

    static let recipes: [String: CosmeticRecipe] = Dictionary(uniqueKeysWithValues: [
        showerGel, fatPhase, cream, lotion, washGel, deo, lipBalm,
    ].map { ($0.id, $0) })
}

@Suite("CarePlanner: spoons, drops and grams")
struct CosmeticQuantityTests {

    @Test("Spoons and drops become millilitres; water stays exact, oils without a density are estimated")
    func conversion() throws {
        let spoon = try #require(CosmeticQuantityConverter.grams(of: .init(2, .measuringSpoon), Fixture.water))
        #expect(spoon == CosmeticGrams(5, estimated: false))
        let drops = try #require(CosmeticQuantityConverter.grams(of: .init(20, .drop), Fixture.water))
        #expect(abs(drops.grams - 1) < 0.0001)
        #expect(drops.estimated)
        let oil = try #require(CosmeticQuantityConverter.grams(of: .init(10, .milliliter), Fixture.seaBuckthorn))
        #expect(abs(oil.grams - 9.2) < 0.0001)
        #expect(oil.estimated)
        let jojoba = try #require(CosmeticQuantityConverter.grams(of: .init(10, .milliliter), Fixture.jojoba))
        #expect(jojoba == CosmeticGrams(8.6, estimated: false))
        #expect(CosmeticQuantityConverter.grams(of: .init(3, .gram), Fixture.emulsan) == CosmeticGrams(3, estimated: false))
        #expect(CosmeticQuantityConverter.grams(of: .init(1, .piece), Fixture.emulsan) == nil)
    }

    @Test("Solids measured with a spoon use their loose weight: 4 ML beeswax pastilles are 6 g, as the lip balm says")
    func bulkDensity() throws {
        let wax = try #require(CosmeticQuantityConverter.grams(of: .init(4, .measuringSpoon), Fixture.beeswax))
        #expect(abs(wax.grams - 6) < 0.0001)
        #expect(!wax.estimated)
        let cocoa = try #require(CosmeticQuantityConverter.grams(of: .init(3, .measuringSpoon), Fixture.cocoa))
        #expect(abs(cocoa.grams - 3) < 0.0001)
        // A wax without its own loose weight falls back to the wax default, marked as estimated.
        let other = CosmeticMaterial(name: "Candelillawachs", category: .wax)
        let estimated = try #require(CosmeticQuantityConverter.grams(of: .init(4, .measuringSpoon), other))
        #expect(abs(estimated.grams - 6) < 0.0001)
        #expect(estimated.estimated)
    }

    @Test("Scaled amounts are rounded to what one can measure")
    func scaling() {
        #expect(CosmeticQuantity(4, .drop).scaled(by: 2.4) == CosmeticQuantity(10, .drop))
        #expect(CosmeticQuantity(0.1, .drop).scaled(by: 0.5) == CosmeticQuantity(1, .drop))
        #expect(CosmeticQuantity(0.5, .measuringSpoon).scaled(by: 1.5) == CosmeticQuantity(0.75, .measuringSpoon))
        #expect(CosmeticQuantity(1, .measuringSpoon, upTo: 2).scaled(by: 2) == CosmeticQuantity(2, .measuringSpoon, upTo: 4))
        #expect(CosmeticQuantity(22, .gram).scaled(by: 1.37) == CosmeticQuantity(30, .gram))
        #expect(CosmeticQuantity(3, .milliliter).scaled(by: 1.37) == CosmeticQuantity(4.1, .milliliter))
        #expect(CosmeticQuantity(15, .milliliter).scaled(by: 1) == CosmeticQuantity(15, .milliliter))
    }
}

@Suite("CarePlanner: what a batch is made of")
struct CosmeticCompositionTests {

    let materials = Fixture.materials
    let recipes = Fixture.recipes

    @Test("The first block of a choice group is used until another is chosen")
    func choiceGroups() {
        let morning = CosmeticComposer.compose(Fixture.showerGel, materials: materials)
        #expect(morning.materialIDs.contains("litsea"))
        #expect(!morning.materialIDs.contains("mandarin"))
        let evening = CosmeticComposer.compose(Fixture.showerGel, CosmeticSelection(choices: ["scent": "evening"]), materials: materials)
        #expect(evening.materialIDs.contains("mandarin"))
        #expect(!evening.materialIDs.contains("litsea"))
    }

    @Test("Optional positions and the preservation come in only when chosen")
    func optionalParts() {
        let plain = CosmeticComposer.compose(Fixture.showerGel, materials: materials)
        #expect(!plain.materialIDs.contains("haarsoft"))
        #expect(!plain.materialIDs.contains("euxyl"))
        let dry = CosmeticComposer.compose(Fixture.showerGel, CosmeticSelection(included: ["regrease"], preservationID: "euxyl"), materials: materials)
        #expect(dry.materialIDs.contains("haarsoft"))
        #expect(dry.materialIDs.contains("euxyl"))
    }

    @Test("The fat phase opens up into its materials: the cream holds about 7 % Emulsan")
    func intermediate() {
        let cream = CosmeticComposer.compose(Fixture.cream, CosmeticSelection(preservationID: "biogard"), materials: materials, recipes: recipes)
        let fatPhase = CosmeticComposer.compose(Fixture.fatPhase, materials: materials).totalGrams
        #expect(abs(fatPhase - (22 + 10 + 3 * 0.81 + 9 * 0.86 + 45 * 0.92)) < 0.001)
        #expect(abs(cream.grams(of: "emulsan") - 10 * 22 / fatPhase) < 0.001)
        #expect(cream.share(of: "emulsan") > 0.07 && cream.share(of: "emulsan") < 0.075)
        // About 36 g in all, close to the "ca. 35 ml" the recipe promises.
        #expect(cream.totalGrams > 35 && cream.totalGrams < 38)
        #expect(cream.lines.filter { $0.intermediateID == "fatphase" }.count == 5)
        #expect(cream.unresolved.isEmpty)
    }

    @Test("Basiswasser takes its place from the water: 11 ml less water, the same batch")
    func replacement() {
        let plain = CosmeticComposer.compose(Fixture.lotion, materials: materials, recipes: recipes)
        let preserved = CosmeticComposer.compose(Fixture.lotion, CosmeticSelection(preservationID: "basewater"), materials: materials, recipes: recipes)
        #expect(preserved.grams(of: "water") == 79)
        #expect(preserved.parts.first { $0.position.id == "lotionwater" }?.quantity == CosmeticQuantity(79, .milliliter))
        #expect(abs(preserved.totalGrams - plain.totalGrams) < 0.001)
        // Twice the lotion takes twice off.
        let double = CosmeticComposer.compose(Fixture.lotion, CosmeticSelection(preservationID: "basewater"), factor: 2, materials: materials, recipes: recipes)
        #expect(double.grams(of: "water") == 158)
    }

    @Test("Euxyl follows its rule of one drop per 10 ml: about 22 drops for the wash gel, where the recipe prints 19")
    func dosingRule() {
        let selection = CosmeticSelection(included: ["euxyl"])
        let gel = CosmeticComposer.compose(Fixture.washGel, selection, materials: materials)
        #expect(gel.parts.first { $0.position.id == "euxyl" }?.quantity == CosmeticQuantity(22, .drop))
        let double = CosmeticComposer.compose(Fixture.washGel, selection, factor: 2, materials: materials)
        #expect(double.parts.first { $0.position.id == "euxyl" }?.quantity == CosmeticQuantity(44, .drop))
    }

    @Test("An alternative can replace one material by a group: cocoa butter and less beeswax")
    func alternatives() {
        let wax = CosmeticComposer.compose(Fixture.lipBalm, materials: materials)
        #expect(wax.grams(of: "beeswax") == 6)
        #expect(!wax.materialIDs.contains("cocoa"))
        let cocoa = CosmeticComposer.compose(Fixture.lipBalm, CosmeticSelection(alternatives: ["wax": 1, "oil": 1]), materials: materials)
        #expect(cocoa.grams(of: "beeswax") == 3)
        #expect(cocoa.grams(of: "cocoa") == 3)
        #expect(cocoa.materialIDs.contains("avocado"))
        #expect(!cocoa.materialIDs.contains("jojoba"))
        // An alternative that does not exist leaves the position as it is.
        let unknown = CosmeticComposer.compose(Fixture.lipBalm, CosmeticSelection(alternatives: ["wax": 5]), materials: materials)
        #expect(unknown.grams(of: "beeswax") == 6)
    }

    @Test("Lip balm: about 28 % wax, and ten sticks are twice the recipe")
    func pieces() throws {
        let balm = CosmeticComposer.compose(Fixture.lipBalm, materials: materials)
        let wax = balm.share(of: .wax, materials: materials)
        #expect(wax > 0.27 && wax < 0.30)
        let factor = try #require(CosmeticComposer.factor(pieces: 10, Fixture.lipBalm))
        #expect(factor == 2)
        let ten = CosmeticComposer.compose(Fixture.lipBalm, factor: factor, materials: materials)
        #expect(ten.parts.first { $0.position.id == "oil" }?.quantity == CosmeticQuantity(30, .milliliter))
        #expect(ten.parts.last?.quantity == CosmeticQuantity(8, .drop))
        #expect(CosmeticComposer.factor(pieces: 10, Fixture.cream) == nil)
    }

    @Test("A batch size in grams gives the factor")
    func factorToMake() {
        let factor = CosmeticComposer.factor(toMake: 200, Fixture.showerGel, materials: materials)
        let batch = CosmeticComposer.compose(Fixture.showerGel, factor: factor, materials: materials)
        #expect(abs(batch.totalGrams - 200) < 3)
        #expect(CosmeticComposer.factor(toMake: 0, Fixture.showerGel, materials: materials) == 1)
    }

    @Test("Unknown materials, pieces and an intermediate that contains itself are left out, not guessed")
    func unresolved() {
        let loop = CosmeticRecipe(id: "loop", name: "Schleife", productType: .emulsion, blocks: [
            CosmeticBlock(name: "A", positions: [
                CosmeticPosition(id: "self", .intermediate(recipeID: "loop"), .init(10, .gram)),
                .material("missing", .init(5, .gram), position: "missing"),
                .material("water", .init(1, .piece), position: "piece"),
                .material("water", .init(10, .gram)),
            ]),
        ])
        let made = CosmeticComposer.compose(loop, materials: materials, recipes: ["loop": loop])
        #expect(Set(made.unresolved.map(\.id)) == ["self", "missing", "piece"])
        #expect(made.totalGrams == 10)
    }
}

@Suite("CarePlanner: INCI list, shelf life and hints")
struct CosmeticChecksTests {

    let materials = Fixture.materials
    let recipes = Fixture.recipes

    @Test("INCI names are summed across materials and sorted by share; unknown ones keep their trade name")
    func inci() {
        let gel = CosmeticComposer.compose(Fixture.showerGel, materials: materials)
        let entries = CosmeticInciList.entries(gel, materials: materials)
        // Water from the water and from the betaine solution.
        #expect(entries.first?.name == "Aqua")
        #expect(abs((entries.first?.grams ?? 0) - (70 + 35 * 0.7)) < 0.001)
        #expect(entries.map(\.name).contains("Cocamidopropyl Betaine"))
        #expect(entries.first { $0.name == "Collagentensid" }?.known == false)
        #expect(zip(entries, entries.dropFirst()).allSatisfy { $0.grams >= $1.grams })
        #expect(abs(entries.reduce(0) { $0 + $1.share } - 1) < 0.0001)
        // 25 g Collagentensid outweigh the 10.5 g betaine in 35 ml of its solution.
        #expect(CosmeticInciList.text(Array(entries.prefix(3))) == "Aqua, Collagentensid, Cocamidopropyl Betaine")
    }

    @Test("Materials of the fat phase appear in the cream's INCI list")
    func inciThroughIntermediate() {
        let cream = CosmeticComposer.compose(Fixture.cream, materials: materials, recipes: recipes)
        let names = CosmeticInciList.entries(cream, materials: materials).map(\.name)
        #expect(names.contains("Simmondsia Chinensis Seed Oil"))
        #expect(names.contains("Emulsan"))
    }

    @Test("The shelf life comes from the preservation, the recipe or the product type, and never outlives the fat phase")
    func shelfLife() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Berlin"))
        let made = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 15)))
        #expect(CosmeticShelfLife.days(Fixture.cream, CosmeticSelection(preservationID: "biogard")) == 90)
        #expect(CosmeticShelfLife.days(Fixture.cream) == 7)
        #expect(CosmeticShelfLife.days(Fixture.fatPhase) == 365)
        #expect(CosmeticShelfLife.days(Fixture.washGel) == 56)
        let preserved = CosmeticShelfLife.bestBefore(madeAt: made, Fixture.cream, CosmeticSelection(preservationID: "biogard"), calendar: calendar)
        #expect(preserved == calendar.date(from: DateComponents(year: 2027, month: 3, day: 1)))
        let fatPhaseRunsOut = try #require(calendar.date(from: DateComponents(year: 2027, month: 1, day: 10)))
        let capped = CosmeticShelfLife.bestBefore(madeAt: made, Fixture.cream, CosmeticSelection(preservationID: "biogard"),
                                                  usedBatchesBestBefore: [fatPhaseRunsOut], calendar: calendar)
        #expect(capped == fatPhaseRunsOut)
    }

    @Test("Lecithin without a preservative is flagged; Haarsoft instead, or Euxyl, clears it")
    func sensitive() {
        let lecithin = CosmeticComposer.compose(Fixture.washGel, materials: materials)
        let findings = CosmeticPlausibility.findings(Fixture.washGel, composition: lecithin, materials: materials)
        #expect(findings.contains(.sensitiveWithoutPreservative(materialID: "lecithin")))
        #expect(findings.contains(.unpreserved(days: 56)))

        let haarsoft = CosmeticSelection(alternatives: ["regreaser": 1])
        let withHaarsoft = CosmeticComposer.compose(Fixture.washGel, haarsoft, materials: materials)
        let fewer = CosmeticPlausibility.findings(Fixture.washGel, haarsoft, composition: withHaarsoft, materials: materials)
        #expect(!fewer.contains(.sensitiveWithoutPreservative(materialID: "lecithin")))

        let euxyl = CosmeticSelection(included: ["euxyl"])
        let preserved = CosmeticComposer.compose(Fixture.washGel, euxyl, materials: materials)
        #expect(CosmeticPlausibility.findings(Fixture.washGel, euxyl, composition: preserved, materials: materials).isEmpty)
    }

    @Test("Water-free products and products with Basiswasser or spirit need no hint about preserving")
    func noPreservationHint() {
        let balm = CosmeticComposer.compose(Fixture.lipBalm, materials: materials)
        #expect(CosmeticPlausibility.findings(Fixture.lipBalm, composition: balm, materials: materials).isEmpty)
        let deo = CosmeticComposer.compose(Fixture.deo, materials: materials)
        #expect(CosmeticPlausibility.findings(Fixture.deo, composition: deo, materials: materials).isEmpty)
        let spirit = CosmeticSelection(alternatives: ["alcohol": 1])
        let withSpirit = CosmeticComposer.compose(Fixture.deo, spirit, materials: materials)
        #expect(CosmeticPlausibility.findings(Fixture.deo, spirit, composition: withSpirit, materials: materials).isEmpty)
        // The fat phase is kept, not applied: no hint either.
        let fat = CosmeticComposer.compose(Fixture.fatPhase, materials: materials)
        #expect(CosmeticPlausibility.findings(Fixture.fatPhase, composition: fat, materials: materials).isEmpty)
    }

    @Test("A preservative far above its usual share is flagged")
    func usageRange() {
        let heavy = CosmeticRecipe(id: "heavy", name: "Zu viel", productType: .emulsion, blocks: [
            CosmeticBlock(name: "A", positions: [.material("water", .init(30, .gram)), .material("biogard", .init(40, .drop))]),
        ])
        let made = CosmeticComposer.compose(heavy, materials: materials)
        let findings = CosmeticPlausibility.findings(heavy, composition: made, materials: materials)
        #expect(findings.count == 1)
        guard case .outsideUsageRange(let id, let share, _) = findings.first else {
            Issue.record("expected a usage-range hint")
            return
        }
        #expect(id == "biogard")
        #expect(share > 0.06)
        // The cream's 4 drops are within the range.
        let cream = CosmeticComposer.compose(Fixture.cream, CosmeticSelection(preservationID: "biogard"), materials: materials, recipes: recipes)
        #expect(CosmeticPlausibility.findings(Fixture.cream, CosmeticSelection(preservationID: "biogard"), composition: cream, materials: materials).isEmpty)
    }
}

@Suite("CarePlanner: stores")
struct CosmeticStoreTests {

    @Test("Every check of the store contract, in memory", arguments: CosmeticStoreContract.checks.map(\.name))
    func contract(_ name: String) throws {
        let check = try #require(CosmeticStoreContract.checks.first { $0.name == name })
        try check.run(InMemoryCosmeticStore())
    }

    @Test("Recipes, materials and batches survive JSON unchanged, as the SQLite store keeps them")
    func codable() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        let recipe = CosmeticStoreContract.sampleRecipe()
        #expect(try decoder.decode(CosmeticRecipe.self, from: encoder.encode(recipe)) == recipe)
        let material = CosmeticStoreContract.sampleMaterial()
        #expect(try decoder.decode(CosmeticMaterial.self, from: encoder.encode(material)) == material)
        let batch = CosmeticStoreContract.sampleBatch()
        #expect(try decoder.decode(CosmeticBatch.self, from: encoder.encode(batch)) == batch)
    }
}

@Suite("CarePlanner: starter materials")
struct CosmeticStarterMaterialsTests {

    @Test("Ids are unique and fixed; seeding again adds nothing")
    func ids() {
        let ids = CosmeticStarterMaterials.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(ids.allSatisfy { $0.hasPrefix("starter-") })
        #expect(CosmeticStarterMaterials.missing(from: CosmeticStarterMaterials.all).isEmpty)
        #expect(CosmeticStarterMaterials.missing(from: []).count == ids.count)
    }

    @Test("Every starter material can be kept, and the values are sane")
    func values() throws {
        let store = InMemoryCosmeticStore()
        for material in CosmeticStarterMaterials.all {
            try store.save(material)
            #expect((material.density ?? 1) > 0.5 && (material.density ?? 1) < 1.5, "\(material.name)")
            if let range = material.usageRange { #expect(range.lowerBound >= 0 && range.upperBound < 1, "\(material.name)") }
        }
        // Spoon weights the lip balm recipe states: 4 ML beeswax ≈ 6 g, 1 ML shea ≈ 2 g.
        let beeswax = try #require(CosmeticStarterMaterials.all.first { $0.id == "starter-beeswax" })
        #expect(abs((CosmeticQuantityConverter.grams(of: .init(4, .measuringSpoon), beeswax)?.grams ?? 0) - 6) < 0.01)
        let shea = try #require(CosmeticStarterMaterials.all.first { $0.id == "starter-shea" })
        #expect(abs((CosmeticQuantityConverter.grams(of: .init(1, .measuringSpoon), shea)?.grams ?? 0) - 2) < 0.01)
    }
}

@Suite("CarePlanner: making a batch")
struct CosmeticBatchMakingTests {

    let materials = Fixture.materials
    let recipes = Fixture.recipes
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    func day(_ month: Int, _ day: Int, _ year: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 15))!
    }

    @Test("A fat phase goes into stock with all its grams and keeps a year")
    func intermediate() {
        let draft = CosmeticBatchMaking.make(Fixture.fatPhase, madeAt: day(11, 3), materials: materials, recipes: recipes,
                                             stock: [], id: "fat-1", calendar: calendar)
        #expect(abs((draft.batch.remainingGrams ?? 0) - 83.57) < 0.01)
        #expect(calendar.dateComponents([.year, .month, .day], from: draft.batch.bestBefore) == DateComponents(year: 2027, month: 11, day: 3))
        #expect(draft.drawnBatches.isEmpty && draft.shortfall.isEmpty)
    }

    @Test("A cream draws its fat phase from the batch that runs out first, and keeps no longer than it")
    func drawsFromStock() {
        let early = CosmeticBatch(id: "early", recipeID: "fatphase", recipeName: "Fettphase", madeAt: day(1, 10),
                                  bestBefore: day(12, 20), remainingGrams: 6)
        let late = CosmeticBatch(id: "late", recipeID: "fatphase", recipeName: "Fettphase", madeAt: day(11, 1),
                                 bestBefore: day(11, 1, 2027), remainingGrams: 80)
        let over = CosmeticBatch(id: "over", recipeID: "fatphase", recipeName: "Fettphase", madeAt: day(1, 1),
                                 bestBefore: day(11, 30), remainingGrams: 50)
        let draft = CosmeticBatchMaking.make(Fixture.cream, CosmeticSelection(preservationID: "biogard"), madeAt: day(12, 1),
                                             materials: materials, recipes: recipes, stock: [late, over, early], calendar: calendar)
        #expect(draft.batch.usedBatches == [.init(batchID: "early", grams: 6), .init(batchID: "late", grams: 4)])
        #expect(draft.drawnBatches.map(\.remainingGrams) == [0, 76])
        #expect(draft.shortfall.isEmpty)
        // 90 days with Biogard, but the early fat phase runs out on 20 Dec.
        #expect(calendar.isDate(draft.batch.bestBefore, inSameDayAs: day(12, 20)))
        #expect(draft.batch.remainingGrams == nil)
    }

    @Test("Without enough fat phase the batch is still made, and the missing grams are told")
    func shortfall() {
        let little = CosmeticBatch(id: "little", recipeID: "fatphase", recipeName: "Fettphase", madeAt: day(11, 1),
                                   bestBefore: day(11, 1, 2027), remainingGrams: 25)
        let draft = CosmeticBatchMaking.make(Fixture.lotion, madeAt: day(12, 1), materials: materials, recipes: recipes,
                                             stock: [little], calendar: calendar)
        #expect(draft.batch.usedBatches == [.init(batchID: "little", grams: 25)])
        #expect(abs((draft.shortfall["fatphase"] ?? 0) - 5) < 0.0001)
    }

    @Test("Stock and uses: 74 g of fat phase are seven creams and two lotions")
    func uses() {
        let stock = [CosmeticBatch(id: "s", recipeID: "fatphase", recipeName: "Fettphase", madeAt: day(11, 1),
                                   bestBefore: day(11, 1, 2027), remainingGrams: 74)]
        #expect(CosmeticBatchMaking.stockGrams(of: "fatphase", in: stock, now: day(12, 1), calendar: calendar) == 74)
        #expect(CosmeticBatchMaking.uses(of: Fixture.cream, stock: stock, materials: materials, recipes: recipes, now: day(12, 1), calendar: calendar) == 7)
        #expect(CosmeticBatchMaking.uses(of: Fixture.lotion, stock: stock, materials: materials, recipes: recipes, now: day(12, 1), calendar: calendar) == 2)
        #expect(CosmeticBatchMaking.uses(of: Fixture.lipBalm, stock: stock, materials: materials, recipes: recipes) == nil)
        // Stock past its date does not count.
        #expect(CosmeticBatchMaking.stockGrams(of: "fatphase", in: stock, now: day(11, 2, 2027), calendar: calendar) == 0)
    }

    @Test("The reminder comes at 9:00 a week before the date, not for used-up or past batches")
    func reminder() {
        let batch = CosmeticBatch(id: "b", recipeID: "cream", recipeName: "Creme", madeAt: day(12, 1), bestBefore: day(3, 1, 2027))
        let reminder = CosmeticBatchMaking.reminderDate(for: batch, now: day(12, 1), calendar: calendar)
        #expect(reminder == calendar.date(from: DateComponents(year: 2027, month: 2, day: 22, hour: 9)))
        #expect(CosmeticBatchMaking.reminderDate(for: batch, now: day(2, 23, 2027), calendar: calendar) == nil)
        var empty = batch
        empty.remainingGrams = 0
        #expect(CosmeticBatchMaking.reminderDate(for: empty, now: day(12, 1), calendar: calendar) == nil)
        #expect(CosmeticBatchMaking.shelfLife(of: batch, now: day(2, 25, 2027), calendar: calendar) == .soon(days: 4))
    }
}

@Suite("CarePlanner: raw materials on the shelf")
struct CosmeticStockTests {

    let materials = Fixture.materials
    let recipes = Fixture.recipes
    let now = Date(timeIntervalSinceReferenceDate: 818_000_000)
    let day: TimeInterval = 86_400

    @Test("Booking takes from the item that runs out first, skips items past their date, and tells what is missing")
    func booking() {
        let balm = CosmeticComposer.compose(Fixture.lipBalm, materials: materials)
        let items = [
            CosmeticStockItem(id: "w-new", materialID: "beeswax", grams: 50, bestBefore: now + 300 * day),
            CosmeticStockItem(id: "w-old", materialID: "beeswax", grams: 4, bestBefore: now + 10 * day),
            CosmeticStockItem(id: "w-over", materialID: "beeswax", grams: 100, bestBefore: now - day),
            CosmeticStockItem(id: "jojoba", materialID: "jojoba", grams: 5),
        ]
        let booked = CosmeticStockKeeping.book(balm, items: items, now: now)
        #expect(booked.bookings.filter { $0.itemID.hasPrefix("w-") } == [.init(itemID: "w-old", grams: 4), .init(itemID: "w-new", grams: 2)])
        #expect(booked.updatedItems.first { $0.id == "w-new" }?.grams == 48)
        #expect(booked.updatedItems.first { $0.id == "w-old" }?.grams == 0)
        // 15 ml jojoba are 12.9 g; 5 g on the shelf.
        #expect(abs((booked.shortfall["jojoba"] ?? 0) - 7.9) < 0.0001)
        // Shea and the drops are not tracked: neither booked nor missing.
        #expect(booked.shortfall["shea"] == nil)
        #expect(!booked.bookings.contains { $0.itemID == "shea" })
        #expect(CosmeticStockKeeping.missing(balm, items: items, now: now) == booked.shortfall)
    }

    @Test("What comes in through the fat phase is not booked again")
    func intermediatesAreNotBookedTwice() {
        let cream = CosmeticComposer.compose(Fixture.cream, materials: materials, recipes: recipes)
        let items = [CosmeticStockItem(id: "e", materialID: "emulsan", grams: 1), CosmeticStockItem(id: "g", materialID: "glycerin", grams: 100)]
        let booked = CosmeticStockKeeping.book(cream, items: items, now: now)
        #expect(booked.shortfall.isEmpty)
        #expect(booked.bookings.map(\.itemID) == ["g"])
        #expect(CosmeticStockKeeping.needs(cream)["emulsan"] == nil)
    }

    @Test("Grams on the shelf leave out items past their date; giving back restores the items that are left")
    func shelfAndGiveBack() {
        let items = [
            CosmeticStockItem(id: "a", materialID: "almond", grams: 80, bestBefore: now + day),
            CosmeticStockItem(id: "b", materialID: "almond", grams: 20, bestBefore: now - day),
            CosmeticStockItem(id: "c", materialID: "jojoba", grams: 10),
        ]
        #expect(CosmeticStockKeeping.grams(in: items, now: now) == ["almond": 80, "jojoba": 10])
        let back = CosmeticStockKeeping.giveBack([.init(itemID: "a", grams: 5), .init(itemID: "gone", grams: 3), .init(itemID: "a", grams: 1)], to: items)
        #expect(back.map(\.id) == ["a"])
        #expect(back.first?.grams == 86)
    }

    @Test("A batch kept before the shelf existed still reads, without stock bookings")
    func olderBatchDocument() throws {
        var batch = CosmeticStoreContract.sampleBatch()
        batch.stockBookings = nil
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(batch)) as? [String: Any] ?? [:]
        json.removeValue(forKey: "stockBookings")
        let data = try JSONSerialization.data(withJSONObject: json)
        #expect(try JSONDecoder().decode(CosmeticBatch.self, from: data) == batch)
    }
}

@Suite("CarePlanner: the order of the stirring mode")
struct CosmeticStirPlanTests {

    func step(_ id: String, after: [String] = [], positions: [String] = []) -> CosmeticStep {
        CosmeticStep(id: id, text: id, positionIDs: positions, after: after)
    }

    @Test("Without names steps follow one another")
    func sequence() {
        let stages = CosmeticStirPlan.stages(of: [step("a"), step("b"), step("c")])
        #expect(stages.map { $0.map(\.id) } == [["a"], ["b"], ["c"]])
        #expect(CosmeticStirPlan.stages(of: []).isEmpty)
    }

    @Test("Fat phase and water side by side, then stirred together, then the actives")
    func emulsion() {
        let steps = [step("fat"), step("water"), step("join", after: ["fat", "water"]), step("actives")]
        #expect(CosmeticStirPlan.stages(of: steps).map { $0.map(\.id) } == [["fat", "water"], ["join"], ["actives"]])
    }

    @Test("A step after a prepared one: melting first, then two things side by side")
    func joinLater() {
        let steps = [step("melt"), step("fat"), step("water"), step("join", after: ["fat", "water"])]
        #expect(CosmeticStirPlan.stages(of: steps).map { $0.map(\.id) } == [["melt"], ["fat", "water"], ["join"]])
    }

    @Test("Unknown ids, a step naming itself and loops do not hang or drop steps")
    func robust() {
        let steps = [step("a", after: ["b"]), step("b", after: ["a"]), step("c", after: ["ghost", "c"])]
        let stages = CosmeticStirPlan.stages(of: steps)
        #expect(Set(stages.flatMap { $0.map(\.id) }) == ["a", "b", "c"])
    }

    @Test("A step's parts follow the chosen alternative")
    func parts() {
        let stepWithOil = step("s", positions: ["oil"])
        let recipe = CosmeticRecipe(id: "r", name: "Balsam", productType: .anhydrous, blocks: Fixture.lipBalm.blocks, steps: [stepWithOil])
        let plain = CosmeticComposer.compose(recipe, materials: Fixture.materials)
        #expect(CosmeticStirPlan.parts(of: stepWithOil, in: recipe, plain).compactMap { part -> String? in
            if case .material(let id) = part.position.content { return id }
            return nil
        } == ["jojoba"])
        let avocado = CosmeticComposer.compose(recipe, CosmeticSelection(alternatives: ["oil": 1]), materials: Fixture.materials)
        #expect(CosmeticStirPlan.parts(of: stepWithOil, in: recipe, avocado).compactMap { part -> String? in
            if case .material(let id) = part.position.content { return id }
            return nil
        } == ["avocado"])
        #expect(CosmeticStirPlan.parts(of: step("none"), in: recipe, plain).isEmpty)
        // Everything but the oil is named by no step, the alternative's oil counts as named.
        #expect(CosmeticStirPlan.unassignedParts(of: recipe, avocado).count == avocado.parts.count - 1)
        #expect(!CosmeticStirPlan.unassignedParts(of: recipe, avocado).contains { $0.position.content == .material(id: "avocado") })
    }
}

@Suite("CarePlanner: label and backup")
struct CosmeticLabelBackupTests {

    @Test("The label carries name, dates, weight, storage and INCI, and marks trade names")
    func label() {
        let batch = CosmeticBatch(id: "b", recipeID: "cream", recipeName: "Creme, reife Haut", madeAt: Date(timeIntervalSinceReferenceDate: 0),
                                  selection: CosmeticSelection(preservationID: "biogard"), bestBefore: Date(timeIntervalSinceReferenceDate: 86_400 * 90))
        let label = CosmeticLabel.of(batch, recipe: Fixture.cream, materials: Fixture.materials, recipes: Fixture.recipes)
        #expect(label.name == "Creme, reife Haut")
        #expect(label.storage == .fridge)
        #expect((label.grams ?? 0) > 35 && (label.grams ?? 0) < 38)
        #expect(label.inci.first == "Aqua")
        #expect(label.unknownInci.contains("Emulsan"))
        #expect(label.inciText.hasPrefix("Aqua, "))
        let orphan = CosmeticLabel.of(batch, recipe: nil, materials: Fixture.materials, recipes: Fixture.recipes)
        #expect(orphan.inci.isEmpty && orphan.grams == nil)
    }

    @Test("A backup survives the file unchanged and restoring it into an empty store gives everything back")
    func roundTrip() throws {
        let source = InMemoryCosmeticStore()
        try source.save(CosmeticStoreContract.sampleMaterial())
        try source.save(CosmeticStoreContract.sampleFatPhase())
        try source.save(CosmeticStoreContract.sampleRecipe())
        try source.save(CosmeticStoreContract.sampleBatch())
        try source.save(CosmeticStockItem(id: "s", materialID: "tensoderm", grams: 80, bestBefore: Date(timeIntervalSinceReferenceDate: 830_000_000)))
        let backup = try CosmeticRestore.backup(of: source, shoppingList: [.init(materialID: "tensoderm", grams: 5)],
                                                now: Date(timeIntervalSinceReferenceDate: 818_000_000))
        let read = try CosmeticBackup.decode(backup.encoded())
        #expect(read == backup)

        let target = InMemoryCosmeticStore()
        let added = try CosmeticRestore.merge(read, into: target)
        #expect(added == CosmeticRestoreResult(materials: 1, recipes: 2, batches: 1, stock: 1))
        #expect(try target.recipes() == source.recipes())
        #expect(try target.batches(recipeID: nil) == source.batches(recipeID: nil))
        // Restoring again adds nothing.
        #expect(try CosmeticRestore.merge(read, into: target).isEmpty)
    }

    @Test("Restoring keeps what the store has under the same id")
    func mergeKeepsExisting() throws {
        let store = InMemoryCosmeticStore()
        var mine = CosmeticStoreContract.sampleMaterial()
        mine.name = "Mein Tensoderm"
        try store.save(mine)
        let backup = CosmeticBackup(exportedAt: Date(), materials: [CosmeticStoreContract.sampleMaterial()], recipes: [], batches: [], stock: [])
        #expect(try CosmeticRestore.merge(backup, into: store).isEmpty)
        #expect(try store.material(id: mine.id)?.name == "Mein Tensoderm")
    }

    @Test("Another app's JSON and a newer format are refused")
    func refusals() throws {
        #expect(throws: CosmeticBackup.ReadError.notABackup) { try CosmeticBackup.decode(Data("{\"format\":1,\"app\":\"BakePlanner\"}".utf8)) }
        #expect(throws: CosmeticBackup.ReadError.notABackup) { try CosmeticBackup.decode(Data("kein JSON".utf8)) }
        #expect(throws: CosmeticBackup.ReadError.newerFormat(found: 2, supported: 1)) {
            try CosmeticBackup.decode(Data("{\"format\":2,\"app\":\"CarePlanner\",\"somethingNew\":true}".utf8))
        }
    }

    @Test("The file name carries the date")
    func fileName() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 10))!
        #expect(CosmeticBackup.fileName(for: date, calendar: calendar) == "CremePlanner 2026-12-01.cremeplanner")
    }
}

@Suite("CarePlanner: importing what the cloud AI read")
struct CosmeticImportTests {

    /// An answer as analyzeCosmeticRecipe gives it for a cream with a fat
    /// phase on stock (amounts of example 2, our own wording).
    static let answer = #"""
    {"recipe": {
      "title": "Creme für reife Haut", "sourceLanguage": "de", "productType": "emulsion",
      "yieldAmount": 35, "yieldUnit": "ml",
      "blocks": [{"name": "Ansatz", "kind": "fixed", "choiceGroup": "", "condition": "", "role": "base"},
                 {"name": "Wirkstoffe", "kind": "fixed", "choiceGroup": "", "condition": "", "role": "actives"}],
      "ingredients": [
        {"name": "Fettphase", "category": "other", "amount": 10, "amountMax": 0, "unit": "g", "approximate": false,
         "blockIndex": 0, "intermediateIndex": 0, "optional": false, "condition": "", "alternatives": []},
        {"name": "Wasser (abgekocht)", "category": "water", "amount": 20, "amountMax": 0, "unit": "g", "approximate": false,
         "blockIndex": 0, "intermediateIndex": -1, "optional": false, "condition": "", "alternatives": []},
        {"name": "Glycerin", "category": "active", "amount": 0.5, "amountMax": 0, "unit": "ML", "approximate": false,
         "blockIndex": 1, "intermediateIndex": -1, "optional": false, "condition": "",
         "alternatives": [{"parts": [{"name": "Sorbitol", "category": "active", "amount": 0.5, "amountMax": 0, "unit": "ML", "approximate": false}]},
                          {"parts": [{"name": "Glycerin", "category": "active", "amount": 0.5, "amountMax": 0, "unit": "ML", "approximate": false}]}]},
        {"name": "Rosenduft", "category": "fragrance", "amount": 0, "amountMax": 0, "unit": "Tr", "approximate": false,
         "blockIndex": 7, "intermediateIndex": -1, "optional": true, "condition": "nach Belieben", "alternatives": []}
      ],
      "intermediates": [{"title": "Fettphase Emulsan", "shelfLifeDays": 365,
        "ingredients": [
          {"name": "Emulsan", "category": "emulsifier", "amount": 22, "amountMax": 0, "unit": "g", "approximate": false,
           "blockIndex": 0, "intermediateIndex": -1, "optional": false, "condition": "", "alternatives": []},
          {"name": "Weizenkeimöl", "category": "oil", "amount": 45, "amountMax": 0, "unit": "ml", "approximate": false,
           "blockIndex": 0, "intermediateIndex": -1, "optional": false, "condition": "", "alternatives": []}],
        "steps": [{"text": "Alles auf 70 °C aufschmelzen", "temperatureCelsius": 70, "temperatureDirection": "heatTo",
                   "waitMinMinutes": 0, "waitMaxMinutes": 0, "restMinHours": 0, "restMaxHours": 0,
                   "ingredientIndices": [0, 1], "dependsOn": [], "tips": []}]}],
      "preservations": [
        {"name": "Euxyl", "materialName": "Euxyl", "category": "preservative", "amount": 4, "amountMax": 0, "unit": "Tr",
         "approximate": false, "shelfLifeDays": 90, "storage": "room", "replacesIngredientIndex": -1, "replacesAmount": 0, "replacesUnit": ""},
        {"name": "Basiswasser", "materialName": "Kosmetisches Basiswasser", "category": "preservative", "amount": 3, "amountMax": 0,
         "unit": "ml", "approximate": false, "shelfLifeDays": 60, "storage": "room", "replacesIngredientIndex": 1,
         "replacesAmount": 3, "replacesUnit": "ml"},
        {"name": "ohne", "materialName": "", "category": "preservative", "amount": 0, "amountMax": 0, "unit": "g",
         "approximate": false, "shelfLifeDays": 7, "storage": "fridge", "replacesIngredientIndex": -1, "replacesAmount": 0, "replacesUnit": ""}
      ],
      "steps": [
        {"text": "Fettphase auf 70 °C erwärmen", "temperatureCelsius": 70, "temperatureDirection": "heatTo", "waitMinMinutes": 0,
         "waitMaxMinutes": 0, "restMinHours": 0, "restMaxHours": 0, "ingredientIndices": [0], "dependsOn": [], "tips": []},
        {"text": "Wasser aufkochen und auf 70 °C abkühlen", "temperatureCelsius": 70, "temperatureDirection": "coolTo",
         "waitMinMinutes": 0, "waitMaxMinutes": 0, "restMinHours": 0, "restMaxHours": 0, "ingredientIndices": [1], "dependsOn": [], "tips": []},
        {"text": "Wasser einrühren und kalt rühren", "temperatureCelsius": 30, "temperatureDirection": "coolTo", "waitMinMinutes": 0,
         "waitMaxMinutes": 0, "restMinHours": 0, "restMaxHours": 0, "ingredientIndices": [], "dependsOn": [0, 1, 2, 9],
         "tips": ["Zu dünn: länger rühren"]},
        {"text": "", "temperatureCelsius": 0, "temperatureDirection": "none", "waitMinMinutes": 0, "waitMaxMinutes": 0,
         "restMinHours": 0, "restMaxHours": 0, "ingredientIndices": [], "dependsOn": [], "tips": []},
        {"text": "Wirkstoffe einrühren", "temperatureCelsius": 0, "temperatureDirection": "none", "waitMinMinutes": 2,
         "waitMaxMinutes": 3, "restMinHours": 0, "restMaxHours": 0, "ingredientIndices": [2, 3, 42], "dependsOn": [3], "tips": []}
      ],
      "shelfLifeDays": 0, "targetPHMin": 5, "targetPHMax": 6, "notes": "", "warnings": ["Zutatenliste nennt Biogard, die Zubereitung Euxyl"]
    }, "model": "gemini"}
    """#

    func convert() throws -> CosmeticImportResult {
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: Data(Self.answer.utf8))
        var counter = 0
        return CosmeticImport.convert(analysis.recipe, materials: CosmeticStarterMaterials.all, source: "Hobbythek",
                                      makeID: { counter += 1; return "id\(counter)" })
    }

    @Test("The fat phase becomes its own recipe on stock, and the cream draws on it")
    func intermediate() throws {
        let result = try convert()
        #expect(result.recipes.count == 2)
        let fat = result.recipes[0], cream = try #require(result.product)
        #expect(fat.isIntermediate && fat.name == "Fettphase Emulsan für Creme für reife Haut" && fat.storageLifeDays == 365)
        #expect(fat.steps.first?.temperature == .init(70, .heatTo))
        #expect(fat.steps.first?.positionIDs.count == 2)
        #expect(cream.blocks.first?.positions.first?.content == .intermediate(recipeID: fat.id))
        #expect(cream.yield == CosmeticQuantity(35, .milliliter))
        #expect(cream.targetPH == 5...6)
        #expect(cream.source == "Hobbythek")
    }

    @Test("Raw materials are matched to the starter materials; unknown ones are added once")
    func materials() throws {
        let result = try convert()
        let fat = result.recipes[0]
        #expect(fat.blocks[0].positions.map(\.content) == [.material(id: "starter-emulsan"), .material(id: "starter-wheatgerm")])
        #expect(Set(result.newMaterials.map(\.name)) == ["Sorbitol", "Rosenduft"])
        #expect(result.newMaterials.first { $0.name == "Rosenduft" }?.category == .fragrance)
    }

    @Test("Units, alternatives, the out-of-range block, a missing amount and the replacement come over safely")
    func details() throws {
        let result = try convert()
        let cream = try #require(result.product)
        let glycerin = cream.blocks[1].positions[0]
        #expect(glycerin.quantity == CosmeticQuantity(0.5, .measuringSpoon))
        // The alternative that is Glycerin itself is dropped.
        #expect(glycerin.alternatives.count == 1)
        // blockIndex 7 lands in the last block, optional with its condition.
        let scent = cream.blocks[1].positions[1]
        #expect(scent.optional && scent.condition == "nach Belieben")
        #expect(result.missingAmounts == ["Rosenduft"])
        #expect(result.warnings == ["Zutatenliste nennt Biogard, die Zubereitung Euxyl"])
        let water = cream.blocks[0].positions[1]
        let basiswasser = try #require(cream.preservations.first { $0.name == "Basiswasser" }?.positions.first)
        #expect(basiswasser.replaces == .init(positionID: water.id, quantity: CosmeticQuantity(3, .milliliter)))
        #expect(basiswasser.content == .material(id: "starter-basewater"))
        let none = try #require(cream.preservations.first { $0.name == "ohne" })
        #expect(none.positions.isEmpty && none.storage == .fridge && none.shelfLifeDays == 7)
    }

    @Test("A preservative without an amount follows its dosing rule, an unknown one is reported, a way named twice is kept once")
    func preservationWithoutAmount() throws {
        var recipe = try JSONSerialization.jsonObject(with: Data(Self.answer.utf8)) as! [String: Any]
        var inner = recipe["recipe"] as! [String: Any]
        inner["preservations"] = [
            ["name": "Euxyl", "materialName": "Euxyl", "category": "preservative", "amount": 0, "unit": "Tr", "approximate": true,
             "shelfLifeDays": 90, "storage": "room"],
            ["name": "Rokonsal", "materialName": "Rokonsal", "category": "preservative", "amount": 0, "unit": "",
             "shelfLifeDays": 90, "storage": "room"],
            ["name": "ohne (Kühlschrank)", "materialName": "", "amount": 0, "shelfLifeDays": 7, "storage": "fridge"],
            ["name": "ohne", "materialName": "", "amount": 0, "shelfLifeDays": 7, "storage": "fridge"],
            ["name": "ohne (Einfrieren)", "materialName": "", "amount": 0, "shelfLifeDays": 7, "storage": "freezer"],
        ]
        recipe["recipe"] = inner
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: JSONSerialization.data(withJSONObject: recipe))
        let result = CosmeticImport.convert(analysis.recipe, materials: CosmeticStarterMaterials.all)
        let cream = try #require(result.product)
        #expect(cream.preservations.map(\.name) == ["Euxyl", "Rokonsal", "ohne (Kühlschrank)", "ohne (Einfrieren)"])
        // Euxyl brings "1 drop per 10 g"; a 100 g batch gets 10 drops.
        let euxyl = try #require(cream.preservations[0].positions.first)
        #expect(euxyl.followsDosingRule && euxyl.quantity == CosmeticQuantity(1, .drop))
        var selection = CosmeticSelection()
        selection.preservationID = cream.preservations[0].id
        let composition = CosmeticComposer.compose(cream, selection, materials: Dictionary(uniqueKeysWithValues: (CosmeticStarterMaterials.all + result.newMaterials).map { ($0.id, $0) }), recipes: [:])
        let drops = try #require(composition.parts.first { $0.position.id == euxyl.id })
        #expect(drops.quantity.unit == .drop && drops.quantity.amount > 0)
        // Rokonsal is new, has no rule, and is listed for checking.
        #expect(cream.preservations[1].positions.first?.quantity.amount == 0)
        #expect(result.missingAmounts.contains("Rokonsal"))
    }

    @Test("Steps keep only valid links: earlier steps, known ingredients, no empty steps")
    func steps() throws {
        let cream = try #require(try convert().product)
        #expect(cream.steps.map(\.text) == ["Fettphase auf 70 °C erwärmen", "Wasser aufkochen und auf 70 °C abkühlen",
                                            "Wasser einrühren und kalt rühren", "Wirkstoffe einrühren"])
        let join = cream.steps[2]
        #expect(join.after == [cream.steps[0].id, cream.steps[1].id])
        #expect(join.troubleshooting == ["Zu dünn: länger rühren"])
        let actives = cream.steps[3]
        #expect(actives.after.isEmpty)
        #expect(actives.positionIDs.count == 2)
        #expect(actives.waitMinutes == 2...3)
        // The stirring mode can run it: fat phase and water side by side.
        #expect(CosmeticStirPlan.stages(of: cream.steps).map(\.count) == [2, 1, 1])
    }

    @Test("An intermediate with the same formula is used instead of added, whatever its batch size")
    func reusesSameFormula() throws {
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: Data(Self.answer.utf8))
        // The same fat phase, written for twice the amount and under another name.
        let existing = CosmeticRecipe(id: "kept-fat", name: "Fettphase für Handcreme", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(name: "Fettphase", positions: [
                .material("starter-emulsan", .init(44, .gram)),
                .material("starter-wheatgerm", .init(90, .milliliter)),
            ]),
        ])
        let result = CosmeticImport.convert(analysis.recipe, materials: CosmeticStarterMaterials.all, existingRecipes: [existing])
        #expect(result.recipes.count == 1)
        #expect(result.reusedIntermediates.map(\.id) == ["kept-fat"])
        #expect(result.product?.blocks.first?.positions.first?.content == .intermediate(recipeID: "kept-fat"))
    }

    @Test("A different formula or other raw materials make a new intermediate")
    func differentFormula() throws {
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: Data(Self.answer.utf8))
        let moreEmulsan = CosmeticRecipe(id: "other", name: "Fettphase reich", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(name: "Fettphase", positions: [
                .material("starter-emulsan", .init(30, .gram)), .material("starter-wheatgerm", .init(45, .milliliter)),
            ]),
        ])
        let withJojoba = CosmeticRecipe(id: "jojoba", name: "Fettphase Jojoba", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(name: "Fettphase", positions: [
                .material("starter-emulsan", .init(22, .gram)), .material("starter-wheatgerm", .init(45, .milliliter)),
                .material("starter-jojoba", .init(5, .milliliter)),
            ]),
        ])
        let result = CosmeticImport.convert(analysis.recipe, materials: CosmeticStarterMaterials.all, existingRecipes: [moreEmulsan, withJojoba])
        #expect(result.reusedIntermediates.isEmpty)
        #expect(result.recipes.count == 2)
        let materials = Dictionary(CosmeticStarterMaterials.all.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        #expect(CosmeticImport.sameFormula(moreEmulsan, moreEmulsan, materials: materials))
        #expect(!CosmeticImport.sameFormula(moreEmulsan, withJojoba, materials: materials))
    }

    @Test("A specific intermediate name that already names the product stays as it is")
    func keepsSpecificName() throws {
        let json = #"{"recipe": {"title": "Handcreme", "intermediates": [{"title": "Fettphase für die Handcreme", "ingredients": [{"name": "Emulsan", "amount": 10, "unit": "g"}]}]}}"#
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: Data(json.utf8))
        let result = CosmeticImport.convert(analysis.recipe, materials: CosmeticStarterMaterials.all)
        #expect(result.recipes.first?.name == "Fettphase für die Handcreme")
    }

    @Test("An empty or half answer still gives a recipe to edit")
    func sparse() throws {
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: Data(#"{"recipe": {"title": "  "}}"#.utf8))
        let result = CosmeticImport.convert(analysis.recipe, materials: [])
        #expect(result.recipes.count == 1)
        #expect(result.product?.name == "Neues Rezept")
        #expect(result.product?.blocks.count == 1)
        #expect(result.product?.productType == .emulsion)
    }
}

@Suite("CarePlanner: matching raw material names on import")
struct CosmeticNameKeyTests {

    @Test("Spellings of the same material match; different materials do not")
    func keys() {
        let same = [("abgekochtes Wasser", "Wasser (abgekocht)"), ("D-Panthenol 75%", "D-Panthenol"),
                    ("Vitamin E Acetat", "Vitamin-E-Acetat"), ("Sheabutter, roh, unraffiniert", "Sheabutter"),
                    ("Liposomen Gel 20%", "Liposomen-Gel 20 %"), ("Jojobaöl", "JOJOBAÖL")]
        for (a, b) in same {
            #expect(CosmeticNameKey.key(a) == CosmeticNameKey.key(b), "\(a) / \(b)")
        }
        let different = [("Rosenwasser", "Wasser"), ("Kakaobutter", "Sheabutter"), ("Vitamin E Acetat", "Vitamin A Palmitat"),
                         ("Mandelöl", "Arganöl"), ("Vitamin B3", "Vitamin B5"),
                         ("Polyglyceryl-3 Caprate", "Polyglyceryl-10 Caprate"), ("Lamesoft PO 65", "Lamesoft PO 60")]
        for (a, b) in different {
            #expect(CosmeticNameKey.key(a) != CosmeticNameKey.key(b), "\(a) / \(b)")
        }
    }

    @Test("The names from the first real import find the starter materials, also through new synonyms on old data")
    func firstImport() throws {
        // Starter materials as seeded before they had synonyms.
        let seeded = CosmeticStarterMaterials.all.map { material -> CosmeticMaterial in
            var material = material
            material.synonyms = []
            return material
        }
        let names = ["abgekochtes Wasser", "D-Panthenol 75%", "Vitamin E Acetat", "Alkohol", "Granatapfel Kernöl"]
        let json = "{\"recipe\": {\"ingredients\": [" + names.map {
            "{\"name\": \"\($0)\", \"category\": \"other\", \"amount\": 1, \"unit\": \"g\"}"
        }.joined(separator: ",") + "]}}"
        let analysis = try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: Data(json.utf8))
        let result = CosmeticImport.convert(analysis.recipe, materials: seeded)
        #expect(result.newMaterials.map(\.name) == ["Granatapfel Kernöl"])
        let ids = result.product?.blocks.first?.positions.map(\.content)
        #expect(ids == [.material(id: "starter-water"), .material(id: "starter-panthenol"), .material(id: "starter-vitamine"),
                        .material(id: "starter-spirit"), .material(id: result.newMaterials[0].id)])
    }
}

@Suite("CarePlanner: merging a duplicate raw material")
struct CosmeticMergeTests {

    @Test("Every use of the duplicate moves to the kept material, alternatives and preservations included")
    func replace() {
        let wash = Fixture.washGel
        #expect(wash.uses(materialID: "avocado"))
        #expect(!wash.uses(materialID: "jojoba"))
        let merged = wash.replacingMaterial("avocado", with: "jojoba")
        #expect(!merged.uses(materialID: "avocado"))
        #expect(merged.uses(materialID: "jojoba"))
        // Amounts and ids stay.
        #expect(merged.blocks[0].positions.map(\.id) == wash.blocks[0].positions.map(\.id))
        #expect(merged.blocks[0].positions[4].alternatives[1][0].quantity == CosmeticQuantity(4, .milliliter))
        let cream = Fixture.showerGel.replacingMaterial("euxyl", with: "biogard")
        #expect(cream.preservations[0].positions[0].content == .material(id: "biogard"))
        #expect(Fixture.showerGel.replacingMaterial("none", with: "x") == Fixture.showerGel)
    }

    @Test("The kept material learns the duplicate's name and fills its empty values")
    func absorb() {
        let kept = CosmeticMaterial(id: "w", name: "Wasser (abgekocht)", synonyms: ["Wasser"], category: .water, density: 1)
        let duplicate = CosmeticMaterial(id: "d", name: "abgekochtes Wasser", synonyms: ["wasser"], category: .water,
                                         inci: [.init("Aqua")], density: 0.5, notes: [.init(.handling, "vorher abkochen")])
        let merged = kept.absorbing(duplicate)
        #expect(merged.id == "w" && merged.name == "Wasser (abgekocht)")
        #expect(merged.synonyms == ["Wasser", "abgekochtes Wasser"])
        #expect(merged.inci == [.init("Aqua")])
        #expect(merged.density == 1)
        #expect(merged.notes == [.init(.handling, "vorher abkochen")])
    }
}

@Suite("CarePlanner: raw material reminders and starter refresh")
struct CosmeticStockReminderTests {

    @Test("A stock item reminds at 9:00 two weeks ahead, not without a date, empty or past")
    func reminder() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Berlin"))
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 10)))
        let date = try #require(calendar.date(from: DateComponents(year: 2027, month: 3, day: 1)))
        let item = CosmeticStockItem(materialID: "m", grams: 50, bestBefore: date)
        #expect(CosmeticStockKeeping.reminderDate(for: item, now: now, calendar: calendar)
                == calendar.date(from: DateComponents(year: 2027, month: 2, day: 15, hour: 9)))
        #expect(CosmeticStockKeeping.reminderDate(for: CosmeticStockItem(materialID: "m", grams: 50), now: now, calendar: calendar) == nil)
        #expect(CosmeticStockKeeping.reminderDate(for: CosmeticStockItem(materialID: "m", grams: 0, bestBefore: date), now: now, calendar: calendar) == nil)
        let soon = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 10)))
        #expect(CosmeticStockKeeping.reminderDate(for: CosmeticStockItem(materialID: "m", grams: 5, bestBefore: soon), now: now, calendar: calendar) == nil)
    }

    @Test("Refreshing adds missing starter materials and new synonyms, and keeps what was changed")
    func refresh() {
        var water = CosmeticStarterMaterials.all.first { $0.id == "starter-water" }!
        water.name = "Leitungswasser"
        water.synonyms = []
        let refreshed = CosmeticStarterMaterials.refreshed([water])
        let updatedWater = refreshed.first { $0.id == "starter-water" }
        #expect(updatedWater?.name == "Leitungswasser")
        #expect(updatedWater?.synonyms.contains("Wasser") == true)
        #expect(refreshed.count == CosmeticStarterMaterials.all.count)
        #expect(CosmeticStarterMaterials.refreshed(CosmeticStarterMaterials.all).isEmpty)
    }
}

@Suite("CarePlanner: photos in records and backups")
struct CosmeticPhotoTests {

    @Test("Recipes and batches carry a photo id, and those kept before photos still read")
    func photoIDs() throws {
        var recipe = CosmeticStoreContract.sampleRecipe()
        recipe.photoID = "p1.jpg"
        #expect(try JSONDecoder().decode(CosmeticRecipe.self, from: JSONEncoder().encode(recipe)).photoID == "p1.jpg")
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(CosmeticStoreContract.sampleBatch())) as? [String: Any] ?? [:]
        json.removeValue(forKey: "photoID")
        let old = try JSONDecoder().decode(CosmeticBatch.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(old.photoID == nil)
    }

    @Test("A backup takes the photos of recipes and batches along")
    func backupPhotos() throws {
        let store = InMemoryCosmeticStore()
        var recipe = CosmeticStoreContract.sampleRecipe()
        recipe.photoID = "r.jpg"
        try store.save(recipe)
        var batch = CosmeticStoreContract.sampleBatch()
        batch.photoID = "b.jpg"
        try store.save(batch)
        let files = ["r.jpg": Data([1, 2, 3]), "b.jpg": Data([4, 5])]
        let backup = try CosmeticRestore.backup(of: store, photo: { files[$0] })
        let read = try CosmeticBackup.decode(backup.encoded())
        #expect(read.photos == files)
        // Without photos the field stays out of the file.
        let plain = try CosmeticRestore.backup(of: InMemoryCosmeticStore())
        #expect(plain.photos == nil)
    }
}

@Suite("CarePlanner: finding recipes")
struct CosmeticRecipeFilterTests {

    let materials = Fixture.materials

    var recipes: [CosmeticRecipe] {
        var cream = Fixture.cream
        cream.tags = ["Gesicht", "Winter"]
        cream.isFavorite = true
        var balm = Fixture.lipBalm
        balm.tags = ["Geschenk"]
        return [cream, balm, Fixture.showerGel, Fixture.washGel]
    }

    @Test("Words are found in name, tags and in the raw materials, alternatives included, regardless of case and accents")
    func query() {
        #expect(CosmeticRecipeFilter(query: "lippen").apply(to: recipes, materials: materials).map(\.id) == ["lipbalm"])
        #expect(CosmeticRecipeFilter(query: "WINTER").apply(to: recipes, materials: materials).map(\.id) == ["cream"])
        // Avocado only as an alternative in the lip balm and the wash gel.
        #expect(Set(CosmeticRecipeFilter(query: "avocado").apply(to: recipes, materials: materials).map(\.id)) == ["lipbalm", "washgel"])
        // INCI names count: Cocamidopropyl Betaine is in the shower gel's Betain.
        #expect(CosmeticRecipeFilter(query: "cocamidopropyl").apply(to: recipes, materials: materials).map(\.id) == ["showergel"])
        // All words must match.
        #expect(CosmeticRecipeFilter(query: "Duschgel Betain").apply(to: recipes, materials: materials).map(\.id) == ["showergel"])
        #expect(CosmeticRecipeFilter(query: "Duschgel Bienenwachs").apply(to: recipes, materials: materials).isEmpty)
        #expect(CosmeticRecipeFilter().apply(to: recipes, materials: materials).count == 4)
        // Weizenkeimöl is only in the fat phase; the cream that uses it is found too.
        let withFat = recipes + [Fixture.fatPhase]
        #expect(Set(CosmeticRecipeFilter(query: "weizenkeim").apply(to: withFat, materials: materials).map(\.id)) == ["cream", "fatphase"])
    }

    @Test("Favourites, product type and tag narrow the list")
    func narrowing() {
        #expect(CosmeticRecipeFilter(favoritesOnly: true).apply(to: recipes, materials: materials).map(\.id) == ["cream"])
        #expect(Set(CosmeticRecipeFilter(productType: .surfactant).apply(to: recipes, materials: materials).map(\.id)) == ["showergel", "washgel"])
        #expect(CosmeticRecipeFilter(tag: "geschenk").apply(to: recipes, materials: materials).map(\.id) == ["lipbalm"])
        #expect(!CosmeticRecipeFilter().isActive)
        #expect(CosmeticRecipeFilter(tag: "x").isActive)
    }

    @Test("Tags are listed once and parsed from a comma list; recipes kept before tags still read")
    func tags() throws {
        #expect(CosmeticRecipeFilter.tags(in: recipes) == ["Geschenk", "Gesicht", "Winter"])
        #expect(CosmeticRecipeFilter.parseTags(" Gesicht, winter ,, Gesicht ,Winter") == ["Gesicht", "winter"])
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(Fixture.cream)) as? [String: Any] ?? [:]
        json.removeValue(forKey: "storedTags")
        json.removeValue(forKey: "storedFavorite")
        let old = try JSONDecoder().decode(CosmeticRecipe.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(old.tags.isEmpty && !old.isFavorite)
        var recipe = Fixture.cream
        recipe.tags = []
        recipe.isFavorite = false
        #expect(recipe.storedTags == nil && recipe.storedFavorite == nil)
    }
}

@Suite("CarePlanner: sharing one recipe")
struct CosmeticRecipeShareTests {

    let materials = Fixture.materials

    @Test("The file takes the recipe, its fat phase, every raw material and the photos along, and reads back")
    func make() throws {
        var cream = Fixture.cream
        cream.photoID = "cream.jpg"
        let share = CosmeticRecipeShare.make(cream, recipes: Fixture.recipes, materials: materials,
                                             photo: { $0 == "cream.jpg" ? Data([7]) : nil })
        #expect(share.intermediates.map(\.id) == ["fatphase"])
        #expect(Set(share.materials.map(\.id)) == ["emulsan", "shea", "squalane", "jojoba", "wheatgerm", "water", "liposomes",
                                                    "panthenol", "vitamine", "glycerin", "seabuckthorn", "biogard"])
        #expect(share.photos == ["cream.jpg": Data([7])])
        let read = try CosmeticRecipeShare.decode(share.encoded())
        #expect(read == share)
        #expect(CosmeticRecipeShare.isRecipe(try share.encoded()))
        #expect(!CosmeticRecipeShare.isRecipe(try CosmeticRestore.backup(of: InMemoryCosmeticStore()).encoded()))
        #expect(throws: CosmeticRecipeShare.ReadError.notARecipe) { try CosmeticRecipeShare.decode(try CosmeticRestore.backup(of: InMemoryCosmeticStore()).encoded()) }
        #expect(CosmeticRecipeShare.fileName(for: CosmeticRecipe(name: "Creme 1/2", productType: .emulsion, blocks: [])) == "Creme 1-2.cremeplanner")
    }

    @Test("Someone with other ids and spellings gets their own raw materials and fat phase used, only new ones are added")
    func importElsewhere() {
        let share = CosmeticRecipeShare.make(Fixture.cream, recipes: Fixture.recipes, materials: materials)
        // The receiver: the same fat phase under other ids, and some materials spelled differently.
        let theirWater = CosmeticMaterial(id: "w2", name: "abgekochtes Wasser", category: .water)
        let theirEmulsan = CosmeticMaterial(id: "e2", name: "Emulsan", category: .emulsifier)
        let theirWheat = CosmeticMaterial(id: "wg2", name: "Weizenkeimöl kaltgepresst", category: .oil, density: 0.92)
        let theirShea = CosmeticMaterial(id: "s2", name: "Sheabutter roh", category: .butter)
        let theirSqualane = CosmeticMaterial(id: "q2", name: "Squalan", category: .oil, density: 0.81)
        let theirJojoba = CosmeticMaterial(id: "j2", name: "Jojobaöl", category: .oil, density: 0.86)
        let theirFat = CosmeticRecipe(id: "theirfat", name: "Meine Fettphase", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(name: "F", positions: [
                .material("e2", .init(44, .gram)), .material("s2", .init(20, .gram)), .material("q2", .init(6, .milliliter)),
                .material("j2", .init(18, .milliliter)), .material("wg2", .init(90, .milliliter)),
            ]),
        ])
        let plan = CosmeticShareImport.plan(share, materials: [theirWater, theirEmulsan, theirWheat, theirShea, theirSqualane, theirJojoba],
                                            recipes: [theirFat])
        #expect(!plan.alreadyThere)
        #expect(plan.reusedIntermediates.map(\.id) == ["theirfat"])
        #expect(plan.recipes.map(\.id) == ["cream"])
        let cream = plan.recipes[0]
        #expect(cream.blocks[0].positions[0].content == .intermediate(recipeID: "theirfat"))
        #expect(cream.blocks[0].positions[1].content == .material(id: "w2"))
        // Actives and Biogard are new to them; water and the fat phase's oils are not.
        #expect(Set(plan.newMaterials.map(\.id)) == ["liposomes", "panthenol", "vitamine", "glycerin", "seabuckthorn", "biogard"])
    }

    @Test("A recipe already there is left alone; a fresh receiver gets everything")
    func alreadyThereAndFresh() {
        let share = CosmeticRecipeShare.make(Fixture.cream, recipes: Fixture.recipes, materials: materials)
        #expect(CosmeticShareImport.plan(share, materials: [], recipes: [Fixture.cream]).alreadyThere)
        let fresh = CosmeticShareImport.plan(share, materials: [], recipes: [])
        #expect(fresh.recipes.map(\.id) == ["fatphase", "cream"])
        #expect(fresh.newMaterials.count == share.materials.count)
    }
}

@Suite("CarePlanner: what runs out soon")
struct CosmeticExpiryTests {

    @Test("Batches and raw materials within 14 days or over, soonest first; used up, empty and later ones left out")
    func soon() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 18))!
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: now)! }
        var usedUp = CosmeticBatch(id: "b3", recipeID: "lotion", recipeName: "Lotion", madeAt: day(-80), bestBefore: day(3))
        usedUp.remainingGrams = 0
        let batches = [
            CosmeticBatch(id: "b1", recipeID: "cream", recipeName: "Creme", madeAt: day(-80), bestBefore: day(10)),
            CosmeticBatch(id: "b2", recipeID: "deo", recipeName: "Deo", madeAt: day(-90), bestBefore: day(-2)),
            CosmeticBatch(id: "b4", recipeID: "lip", recipeName: "Lippenbalsam", madeAt: day(-1), bestBefore: day(200)),
            usedUp,
        ]
        let stock = [
            CosmeticStockItem(id: "s1", materialID: "jojoba", grams: 50, bestBefore: day(14)),
            CosmeticStockItem(id: "s2", materialID: "shea", grams: 0, bestBefore: day(1)),
            CosmeticStockItem(id: "s3", materialID: "emulsan", grams: 20),
            CosmeticStockItem(id: "s4", materialID: "squalane", grams: 20, bestBefore: day(15)),
        ]
        let entries = CosmeticExpiry.soon(batches: batches, stock: stock, materials: Fixture.materials, now: now, calendar: calendar)
        #expect(entries.map(\.id) == ["b2", "b1", "s1"])
        #expect(entries.map(\.days) == [-2, 10, 14])
        #expect(entries[0].isExpired && !entries[1].isExpired)
        #expect(entries[2].name == "Jojobaöl" && entries[2].kind == .material && entries[2].madeAt == nil)
        #expect(entries[1].madeAt == day(-80))
    }
}

@Suite("CarePlanner: the widget's snapshot")
struct CosmeticExpirySnapshotTests {

    @Test("The snapshot looks 60 days ahead, reads back, and counts the days again for each day the widget shows")
    func snapshot() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 2, hour: 18))!
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: now)! }
        let batches = [
            CosmeticBatch(id: "soon", recipeID: "cream", recipeName: "Creme", madeAt: day(-80), bestBefore: day(10)),
            CosmeticBatch(id: "later", recipeID: "deo", recipeName: "Deo", madeAt: day(-30), bestBefore: day(20)),
            CosmeticBatch(id: "far", recipeID: "lip", recipeName: "Lippenbalsam", madeAt: day(-1), bestBefore: day(200)),
        ]
        let snapshot = CosmeticExpirySnapshot.make(batches: batches, stock: [], materials: [:], now: now, calendar: calendar)
        #expect(snapshot.entries.map(\.id) == ["soon", "later"])
        let read = try CosmeticExpirySnapshot.decode(snapshot.encoded())
        #expect(read == snapshot)
        #expect(read.due(at: now, calendar: calendar).map(\.id) == ["soon"])
        // Eight days on, without the app: the Deo comes into the window, the Creme is two days off.
        let later = read.due(at: day(8), calendar: calendar)
        #expect(later.map(\.id) == ["soon", "later"])
        #expect(later.map(\.days) == [2, 12])
        // And past its date it shows as expired.
        #expect(read.due(at: day(12), calendar: calendar).first?.isExpired == true)
    }
}

@Suite("CarePlanner: robust against odd values")
struct CosmeticRobustnessTests {

    @Test("A drop size or density of 0 or below counts as not given, also when it comes from a file")
    func zeroConversions() throws {
        var lavender = CosmeticMaterial(id: "lav", name: "Lavendelöl", category: .fragrance)
        lavender.dropsPerMl = 0
        lavender.density = -1
        #expect(lavender.dropsPerMl == nil && lavender.density == nil)
        // From JSON the didSet does not run; the converter still ignores the values.
        let json = #"{"id":"lav","name":"Lavendelöl","synonyms":[],"category":"fragrance","inci":[],"dropsPerMl":0,"density":0,"makesProductSensitive":false,"notes":[]}"#
        let decoded = try JSONDecoder().decode(CosmeticMaterial.self, from: Data(json.utf8))
        let grams = try #require(CosmeticQuantityConverter.grams(of: CosmeticQuantity(5, .drop), decoded))
        #expect(grams.grams.isFinite && grams.grams > 0 && grams.estimated)
    }

    @Test("Scaling keeps small amounts and leaves missing ones at 0")
    func rounding() {
        #expect(CosmeticQuantity(0.4, .gram).scaled(by: 0.1).amount == 0.04)
        #expect(CosmeticQuantity(0.001, .gram).scaled(by: 0.5).amount == 0.01)
        #expect(CosmeticQuantity(0, .drop).scaled(by: 0.1).amount == 0)
        #expect(CosmeticQuantity(0, .measuringSpoon).scaled(by: 2).amount == 0)
        #expect(CosmeticQuantity(3, .drop).scaled(by: 0.1).amount == 1)
        #expect(CosmeticQuantity(12.34, .gram).scaled(by: 2).amount == 25)
    }

    @Test("A choice whose block was deleted falls back to the first of its group")
    func staleChoice() {
        let materials = Fixture.materials
        let recipe = CosmeticRecipe(name: "Duschgel", productType: .surfactant, blocks: [
            CosmeticBlock(name: "Basis", positions: [.material("water", .init(50, .gram))]),
            CosmeticBlock(id: "a", name: "Orange", kind: .choice(group: "Duft"), positions: [.material("orange", .init(1, .gram))]),
        ])
        var selection = CosmeticSelection()
        selection.choices["Duft"] = "deleted-block"
        let composition = CosmeticComposer.compose(recipe, selection, materials: materials)
        #expect(composition.materialIDs.contains("orange"))
    }

    @Test("A preservative rounded to nothing does not count as preserving")
    func emptyPreservative() {
        let materials = Fixture.materials
        let recipe = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Basis", positions: [.material("water", .init(100, .gram)), .material("biogard", .init(0, .gram))]),
        ])
        let composition = CosmeticComposer.compose(recipe, materials: materials)
        let findings = CosmeticPlausibility.findings(recipe, CosmeticSelection(), composition: composition, materials: materials)
        #expect(findings.contains { if case .unpreserved = $0 { return true } else { return false } })
    }
}

@Suite("CarePlanner: a selection after the recipe changed")
struct CosmeticSelectionFitTests {

    @Test("Choices, parts, alternatives and preservation the recipe no longer has are dropped")
    func fitted() {
        let recipe = Fixture.cream
        let kept = CosmeticSelection(choices: [:], included: [], alternatives: [:], preservationID: "biogard")
        var stale = kept
        stale.choices["Duft"] = "gone-block"
        stale.included.insert("gone-part")
        stale.alternatives["gone-position"] = 1
        #expect(stale.fitted(to: recipe) == kept)
        stale.preservationID = "gone-option"
        #expect(stale.fitted(to: recipe).preservationID == nil)
    }
}

@Suite("CarePlanner: products used up")
struct CosmeticUsedUpTests {

    @Test("A product marked used up leaves the expiry list and gets no reminder; older batches read as in use")
    func usedUp() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        var cream = CosmeticBatch(id: "c", recipeID: "cream", recipeName: "Creme", madeAt: now.addingTimeInterval(-100 * 86_400),
                                  bestBefore: now.addingTimeInterval(-2 * 86_400))
        #expect(!cream.isUsedUp)
        #expect(CosmeticExpiry.soon(batches: [cream], stock: [], materials: [:], now: now).map(\.id) == ["c"])
        cream.usedUpAt = now
        #expect(cream.isUsedUp)
        #expect(CosmeticExpiry.soon(batches: [cream], stock: [], materials: [:], now: now).isEmpty)
        var fresh = cream
        fresh.bestBefore = now.addingTimeInterval(30 * 86_400)
        #expect(CosmeticBatchMaking.reminderDate(for: fresh, now: now) == nil)
        // Batches written before the field existed decode as in use.
        var old = try JSONSerialization.jsonObject(with: JSONEncoder().encode(cream)) as! [String: Any]
        old["usedUpAt"] = nil
        let decoded = try JSONDecoder().decode(CosmeticBatch.self, from: JSONSerialization.data(withJSONObject: old))
        #expect(!decoded.isUsedUp)
        // An intermediate counts its grams, whatever the mark says.
        var fat = CosmeticBatch(id: "f", recipeID: "fat", recipeName: "Fettphase", madeAt: now, bestBefore: now, remainingGrams: 20)
        fat.usedUpAt = now
        #expect(!fat.isUsedUp)
    }
}

@Suite("CarePlanner: replacements, unknown weights and same formulas")
struct CosmeticRobustnessTwoTests {

    @Test("A replacement in grams shrinks a position given in millilitres, also when an alternative of it is chosen")
    func replacementUnits() {
        let materials = Fixture.materials
        let recipe = CosmeticRecipe(name: "Lotion", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Wasser", positions: [
                CosmeticPosition(id: "w", .material(id: "water"), .init(100, .milliliter),
                                 alternatives: [[CosmeticPosition(id: "alt", .material(id: "water"), .init(80, .milliliter))]]),
            ]),
        ], preservations: [
            CosmeticPreservation(id: "base", name: "Basiswasser", positions: [
                .material("basewater", .init(10, .gram), replaces: .init(positionID: "w", quantity: .init(10, .gram))),
            ], shelfLifeDays: 90),
        ])
        var selection = CosmeticSelection(preservationID: "base")
        let plain = CosmeticComposer.compose(recipe, selection, materials: materials)
        let water = plain.parts.first { $0.position.id == "w" }
        #expect(water?.quantity == CosmeticQuantity(90, .milliliter))
        #expect(plain.totalGrams == 100)
        selection.alternatives["w"] = 1
        let alternative = CosmeticComposer.compose(recipe, selection, materials: materials)
        #expect(alternative.totalGrams == 80)
        #expect(alternative.parts.first { $0.position.id == "alt" }?.quantity == CosmeticQuantity(70, .milliliter))
    }

    @Test("An intermediate without a known weight counts as unknown instead of vanishing from the total")
    func unknownIntermediate() {
        let pieces = CosmeticRecipe(id: "caps", name: "Kapseln", productType: .anhydrous, isIntermediate: true, blocks: [
            CosmeticBlock(name: "K", positions: [.material("water", .init(2, .piece))]),
        ])
        let recipe = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "B", positions: [.material("water", .init(90, .gram)),
                                                 CosmeticPosition(id: "c", .intermediate(recipeID: "caps"), .init(10, .gram))]),
        ])
        let composition = CosmeticComposer.compose(recipe, materials: Fixture.materials, recipes: ["caps": pieces])
        #expect(composition.unresolved.map(\.id) == ["c"])
    }

    @Test("Small shares must be close to count as the same formula; big ones may differ by two points")
    func sameFormulaTolerance() {
        let materials = Fixture.materials
        func fat(_ vitamin: Double, _ jojoba: Double) -> CosmeticRecipe {
            CosmeticRecipe(name: "F", productType: .emulsion, isIntermediate: true, blocks: [
                CosmeticBlock(name: "F", positions: [.material("jojoba", .init(jojoba, .gram)), .material("vitamine", .init(vitamin, .gram))]),
            ])
        }
        #expect(!CosmeticImport.sameFormula(fat(0.5, 99.5), fat(2.4, 97.6), materials: materials))
        #expect(CosmeticImport.sameFormula(fat(1.0, 99.0), fat(1.2, 98.8), materials: materials))
    }
}

@Suite("CarePlanner: data from a later version")
struct CosmeticTolerantDecodingTests {

    @Test("An unknown unit, product type, category or storage reads as a cautious known value")
    func unknownValues() throws {
        var recipe = try JSONSerialization.jsonObject(with: JSONEncoder().encode(Fixture.cream)) as! [String: Any]
        recipe["productType"] = "powder"
        var blocks = recipe["blocks"] as! [[String: Any]]
        var positions = blocks[0]["positions"] as! [[String: Any]]
        var quantity = positions[1]["quantity"] as! [String: Any]
        quantity["unit"] = "Msp"
        positions[1]["quantity"] = quantity
        blocks[0]["positions"] = positions
        recipe["blocks"] = blocks
        var preservations = recipe["preservations"] as! [[String: Any]]
        preservations[0]["storage"] = "cellar"
        recipe["preservations"] = preservations
        let decoded = try JSONDecoder().decode(CosmeticRecipe.self, from: JSONSerialization.data(withJSONObject: recipe))
        #expect(decoded.productType == .emulsion)
        #expect(decoded.blocks[0].positions[1].quantity.unit == .piece)
        #expect(decoded.preservations[0].storage == .fridge)
        var material = try JSONSerialization.jsonObject(with: JSONEncoder().encode(Fixture.jojoba)) as! [String: Any]
        material["category"] = "clay"
        #expect(try JSONDecoder().decode(CosmeticMaterial.self, from: JSONSerialization.data(withJSONObject: material)).category == .other)
        // Known values still round-trip.
        #expect(try JSONDecoder().decode(CosmeticRecipe.self, from: JSONEncoder().encode(Fixture.cream)) == Fixture.cream)
    }
}

@Suite("CarePlanner: sharing nested intermediates")
struct CosmeticRecipeShareNestedTests {

    @Test("A cream with a fat phase made from a base carries both, and an id already taken stays untouched")
    func nested() {
        let base = CosmeticRecipe(id: "base", name: "Basis", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(name: "B", positions: [.material("jojoba", .init(10, .gram))]),
        ])
        let fat = CosmeticRecipe(id: "fat", name: "Fettphase", productType: .emulsion, isIntermediate: true, blocks: [
            CosmeticBlock(name: "F", positions: [CosmeticPosition(id: "b", .intermediate(recipeID: "base"), .init(5, .gram)),
                                                 .material("shea", .init(5, .gram))]),
        ])
        let cream = CosmeticRecipe(id: "cream2", name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "C", positions: [CosmeticPosition(id: "f", .intermediate(recipeID: "fat"), .init(10, .gram)),
                                                 .material("water", .init(20, .gram))]),
        ])
        let share = CosmeticRecipeShare.make(cream, recipes: ["base": base, "fat": fat, "cream2": cream], materials: Fixture.materials)
        #expect(Set(share.intermediates.map(\.id)) == ["base", "fat"])
        #expect(Set(share.materials.map(\.id)) == ["jojoba", "shea", "water"])
        // The receiver has a product with the id "base".
        let theirs = CosmeticRecipe(id: "base", name: "Meine Lotion", productType: .emulsion, blocks: [])
        let plan = CosmeticShareImport.plan(share, materials: Array(Fixture.materials.values), recipes: [theirs])
        #expect(!plan.recipes.contains { $0.id == "base" })
        let newBase = plan.recipes.first { $0.name == "Basis" }
        let newFat = plan.recipes.first { $0.name == "Fettphase" }
        #expect(newBase != nil && newFat != nil)
        #expect(newFat?.blocks[0].positions[0].content == .intermediate(recipeID: newBase?.id ?? ""))
    }
}

@Suite("CarePlanner: a recipe made consistent before keeping")
struct CosmeticNormalizedTests {

    @Test("Negative amounts, backward ranges and a shelf life below a day are put right")
    func normalized() {
        var recipe = Fixture.cream
        recipe.blocks[0].positions[1].quantity.amount = -5
        recipe.blocks[0].positions[0].quantity.amountMax = 3
        recipe.blocks[0].positions[0].quantity.amount = 5
        recipe.preservations[0].shelfLifeDays = -4
        let fixed = recipe.normalized
        #expect(fixed.blocks[0].positions[1].quantity.amount == 0)
        #expect(fixed.blocks[0].positions[0].quantity.amountMax == nil)
        #expect(fixed.preservations[0].shelfLifeDays == 1)
        #expect(Fixture.cream.normalized == Fixture.cream)
    }
}

@Suite("CarePlanner: a stirring day")
struct CosmeticStirDayTests {

    let now = Date(timeIntervalSince1970: 1_800_000_000)
    var recipes: [String: CosmeticRecipe] { Fixture.recipes }
    let materials = Fixture.materials

    /// The fat phase weighs 22 + 10 + 3 ml squalane + 9 ml jojoba + 45 ml wheat germ.
    var fatGrams: Double { CosmeticComposer.compose(Fixture.fatPhase, materials: materials, recipes: recipes).totalGrams }

    @Test("Used-up products and empty intermediates are suggested; a product still in use is not")
    func suggestions() {
        var usedCream = CosmeticBatch(id: "c1", recipeID: "cream", recipeName: "Creme", madeAt: now.addingTimeInterval(-86_400), bestBefore: now)
        usedCream.usedUpAt = now
        let lotionInUse = CosmeticBatch(id: "l1", recipeID: "lotion", recipeName: "Lotion", madeAt: now, bestBefore: now.addingTimeInterval(9 * 86_400))
        let emptyFat = CosmeticBatch(id: "f1", recipeID: "fatphase", recipeName: "Fett", madeAt: now.addingTimeInterval(-9 * 86_400),
                                     bestBefore: now.addingTimeInterval(300 * 86_400), remainingGrams: 0)
        let suggested = CosmeticStirDayPlanning.suggestions(recipes: Array(recipes.values), batches: [usedCream, lotionInUse, emptyFat], now: now)
        #expect(suggested.map(\.id) == ["cream", "fatphase"])
        // A new entry takes the last batch's size and choices.
        var big = usedCream
        big.factor = 2
        big.selection = CosmeticSelection(preservationID: "biogard")
        let entry = CosmeticStirDayPlanning.entry(for: Fixture.cream, batches: [big])
        #expect(entry.factor == 2 && entry.selection.preservationID == "biogard")
    }

    @Test("The fat phase the creams need is added, sized in quarters, intermediates first; stock counts")
    func completed() {
        let day = CosmeticStirDay(createdAt: now, entries: [
            .init(id: "e1", recipeID: "cream", factor: 3),   // 30 g fat phase
            .init(id: "e2", recipeID: "lotion", factor: 1),  // 30 g fat phase
        ])
        let filled = CosmeticStirDayPlanning.completed(day, recipes: recipes, materials: materials, batches: [], now: now)
        #expect(filled.entries.map(\.recipeID) == ["fatphase", "cream", "lotion"])
        let fat = filled.entries[0]
        #expect(fat.isAutomatic)
        #expect(fat.factor * fatGrams >= 60 && (fat.factor - 0.25) * fatGrams < 60)
        // With 70 g of fat phase in stock nothing is added.
        let stock = CosmeticBatch(id: "s", recipeID: "fatphase", recipeName: "Fett", madeAt: now, bestBefore: now.addingTimeInterval(86_400 * 300),
                                  remainingGrams: 70)
        let covered = CosmeticStirDayPlanning.completed(day, recipes: recipes, materials: materials, batches: [stock], now: now)
        #expect(covered.entries.map(\.recipeID) == ["cream", "lotion"])
        // Completing again keeps the automatic entry's id and does not double it.
        let again = CosmeticStirDayPlanning.completed(filled, recipes: recipes, materials: materials, batches: [], now: now)
        #expect(again.entries.first?.id == fat.id && again.entries.first?.factor == fat.factor)
    }

    @Test("Raw materials add up over the day; what the shelf lacks is listed")
    func needs() {
        let day = CosmeticStirDay(createdAt: now, entries: [.init(recipeID: "cream", factor: 1), .init(recipeID: "cream", factor: 1)])
        let needs = CosmeticStirDayPlanning.needs(day, recipes: recipes, materials: materials)
        #expect(needs["water"] == 40)
        let items = [CosmeticStockItem(materialID: "water", grams: 25)]
        #expect(CosmeticStirDayPlanning.missing(day, recipes: recipes, materials: materials, items: items, now: now) == ["water": 15])
    }

    @Test("Heating steps of all recipes come together, intermediates first, then each recipe to its end")
    func pages() {
        let fat = CosmeticRecipe(id: "fat", name: "Fett", productType: .emulsion, isIntermediate: true, blocks: [], steps: [
            CosmeticStep(id: "f1", text: "schmelzen", temperature: .init(70, .heatTo)),
            CosmeticStep(id: "f2", text: "abfüllen"),
        ])
        let cream = CosmeticRecipe(id: "cr", name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "A", positions: [CosmeticPosition(id: "p", .intermediate(recipeID: "fat"), .init(10, .gram))]),
        ], steps: [
            CosmeticStep(id: "c1", text: "Fettphase erwärmen", temperature: .init(70, .heatTo)),
            CosmeticStep(id: "c2", text: "Wasser erwärmen", temperature: .init(70, .heatTo), after: []),
            CosmeticStep(id: "c3", text: "kalt rühren", temperature: .init(30, .coolTo), after: ["c1", "c2"]),
        ])
        let gel = CosmeticRecipe(id: "gel", name: "Gel", productType: .gel, blocks: [], steps: [
            CosmeticStep(id: "g1", text: "Wasser erwärmen", temperature: .init(60, .heatTo)),
            CosmeticStep(id: "g2", text: "einrühren"),
        ])
        let all = ["fat": fat, "cr": cream, "gel": gel]
        let day = CosmeticStirDay(createdAt: now, entries: [.init(id: "a", recipeID: "cr"), .init(id: "b", recipeID: "gel"), .init(id: "c", recipeID: "fat")])
        let pages = CosmeticStirDayPlanning.pages(day, recipes: all)
        // Round 1: the fat phase and the gel (which needs nothing made today), hot work together;
        // round 2: the cream, which takes from today's fat phase.
        #expect(pages.map(\.kind) == [.warmUp, .entry("c"), .entry("b"), .warmUp, .entry("a")])
        #expect(pages[0].steps.map(\.step.id) == ["f1", "g1"])
        #expect(pages[1].steps.map(\.step.id) == ["f2"])
        #expect(pages[3].steps.map(\.step.id) == ["c1", "c2"])
        #expect(pages[4].steps.map(\.step.id) == ["c3"])
        // Boiled water let down to 70 °C counts as hot work too.
        #expect(CosmeticStirDayPlanning.isHot(CosmeticStep(text: "Wasser", temperature: .init(70, .coolTo))))
        #expect(!CosmeticStirDayPlanning.isHot(CosmeticStep(text: "kalt rühren", temperature: .init(30, .coolTo))))
    }

    @Test("Making the day: the cream draws from the fat phase made just before; the shelf is booked once")
    func make() {
        let day = CosmeticStirDayPlanning.completed(CosmeticStirDay(createdAt: now, entries: [.init(recipeID: "cream", factor: 2)]),
                                                     recipes: recipes, materials: materials, batches: [], now: now)
        let items = [CosmeticStockItem(id: "w", materialID: "water", grams: 100)]
        let made = CosmeticStirDayPlanning.make(day, madeAt: now, recipes: recipes, materials: materials, batches: [], items: items)
        #expect(made.batches.map(\.recipeID) == ["fatphase", "cream"])
        let fatBatch = made.batches[0]
        let cream = made.batches[1]
        #expect(cream.usedBatches.map(\.batchID) == [fatBatch.id])
        #expect(made.missingIntermediates.isEmpty)
        let fatMade = CosmeticComposer.compose(Fixture.fatPhase, factor: day.entries[0].factor, materials: materials, recipes: recipes).totalGrams
        #expect(abs((fatBatch.remainingGrams ?? 0) - (fatMade - 20)) < 0.01)
        #expect(made.updatedItems.first?.grams == 60)
        #expect(made.drawnBatches.isEmpty)
    }

    // MARK: Jar volume

    @Test("A jar's volume follows each material's density, and the factor fills it")
    func jarVolume() {
        // 50 g water (1.0) + 23 g jojoba (0.86) → 50 + 26.74 ml
        let recipe = CosmeticRecipe(id: "jar", name: "Lotion", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Ansatz", positions: [
                .material("water", CosmeticQuantity(50, .gram)),
                .material("jojoba", CosmeticQuantity(23, .gram)),
            ]),
        ])
        let materials = ["water": Fixture.water, "jojoba": Fixture.jojoba]
        let composition = CosmeticComposer.compose(recipe, materials: materials)
        let volume = try! #require(CosmeticComposer.milliliters(of: composition, materials: materials))
        #expect(abs(volume - (50 + 23 / 0.86)) < 0.01)
        // Twice the volume wants twice the recipe.
        let factor = try! #require(CosmeticComposer.factor(toFill: volume * 2, recipe, materials: materials))
        #expect(abs(factor - 2) < 0.0001)
        // A material without a density takes its category's default (oil 0.92).
        let noDensity = ["water": Fixture.water, "jojoba": CosmeticMaterial(id: "jojoba", name: "Jojobaöl", category: .oil)]
        let assumed = try! #require(CosmeticComposer.milliliters(of: CosmeticComposer.compose(recipe, materials: noDensity), materials: noDensity))
        #expect(abs(assumed - (50 + 23 / 0.92)) < 0.01)
        // Nothing to go by: no factor.
        #expect(CosmeticComposer.factor(toFill: 0, recipe, materials: materials) == nil)
        let empty = CosmeticRecipe(id: "e", name: "Leer", productType: .emulsion, blocks: [])
        #expect(CosmeticComposer.factor(toFill: 50, empty, materials: materials) == nil)
    }
}
