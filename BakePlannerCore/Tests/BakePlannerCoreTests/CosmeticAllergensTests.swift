import Foundation
import Testing
@testable import BakePlannerCore

/// Fragrance allergens on the label and the preservation hint.
struct CosmeticAllergensTests {

    static let water = CosmeticMaterial(id: "water", name: "Wasser", category: .water, inci: [.init("Aqua")], density: 1)
    static let jojoba = CosmeticMaterial(id: "jojoba", name: "Jojobaöl", category: .oil, inci: [.init("Simmondsia Chinensis Seed Oil")], density: 0.86)
    static let lavender = CosmeticMaterial(id: "lavender", name: "Lavendelöl", category: .fragrance, inci: [.init("Lavandula Angustifolia Oil")],
                                           allergens: [.init("Linalool", share: 0.30), .init("Geraniol", share: 0.01), .init("Coumarin", share: 0.002)])
    static let orange = CosmeticMaterial(id: "orange", name: "Orangenöl", category: .fragrance, inci: [.init("Citrus Aurantium Dulcis Peel Oil")],
                                         allergens: [.init("Limonene", share: 0.94), .init("Linalool", share: 0.005)])
    static let perfume = CosmeticMaterial(id: "perfume", name: "Parfümöl Rose", category: .fragrance, allergens: [.init("Citronellol")])
    static let euxyl = CosmeticMaterial(id: "euxyl", name: "Euxyl", category: .preservative, allergens: [.init("Benzyl Alcohol", share: 0.8)],
                                        effectivePHRange: 3...5.5)
    static let spirit = CosmeticMaterial(id: "spirit", name: "Weingeist", category: .preservative, inci: [.init("Alcohol")], density: 0.79)
    static let materials: [String: CosmeticMaterial] = Dictionary(uniqueKeysWithValues:
        [water, jojoba, lavender, orange, perfume, euxyl, spirit].map { ($0.id, $0) })

    /// 100 g lotion: 1 g lavender oil (0.3 g linalool = 0.3 %, 10 mg geraniol = 0.01 %, 2 mg coumarin = 0.002 %)
    /// and 0.5 g Euxyl (0.4 g benzyl alcohol).
    static let lotion = CosmeticRecipe(id: "lotion", name: "Lotion", productType: .emulsion, blocks: [
        CosmeticBlock(name: "Ansatz", positions: [
            .material("water", .init(78.5, .gram)),
            .material("jojoba", .init(20, .gram)),
            .material("lavender", .init(1, .gram)),
            .material("euxyl", .init(0.5, .gram)),
        ]),
    ])

    @Test func leaveOnNamesEverythingAboveAThousandth() {
        let composition = CosmeticComposer.compose(Self.lotion, materials: Self.materials)
        let entries = CosmeticAllergens.declarable(composition, materials: Self.materials, productType: .emulsion)
        #expect(entries.map(\.name) == ["Benzyl Alcohol", "Linalool", "Geraniol", "Coumarin"])
        #expect(abs((entries[1].share ?? 0) - 0.003) < 1e-9)
        #expect(entries[1].materialIDs == ["lavender"])
    }

    @Test func rinseOffDropsTheSmallOnes() {
        let composition = CosmeticComposer.compose(Self.lotion, materials: Self.materials)
        let entries = CosmeticAllergens.declarable(composition, materials: Self.materials, productType: .surfactant)
        // Threshold 0.01 %: coumarin at 0.002 % falls out, geraniol at 0.01 % stays.
        #expect(entries.map(\.name) == ["Benzyl Alcohol", "Linalool", "Geraniol"])
    }

    @Test func sameAllergenFromTwoOilsIsSummedAndSourcedByContribution() {
        let recipe = CosmeticRecipe(id: "r", name: "Öl", productType: .anhydrous, blocks: [
            CosmeticBlock(name: "Ansatz", positions: [
                .material("jojoba", .init(98, .gram)),
                .material("lavender", .init(1, .gram)),
                .material("orange", .init(1, .gram)),
            ]),
        ])
        let composition = CosmeticComposer.compose(recipe, materials: Self.materials)
        let entries = CosmeticAllergens.declarable(composition, materials: Self.materials, productType: .anhydrous)
        let linalool = entries.first { $0.name == "Linalool" }
        #expect(abs((linalool?.share ?? 0) - 0.00305) < 1e-9)
        #expect(linalool?.materialIDs == ["lavender", "orange"])
        #expect(entries.first?.name == "Limonene")
    }

    @Test func unknownShareIsAlwaysDeclaredAndSortsLast() {
        let recipe = CosmeticRecipe(id: "r", name: "Öl", productType: .anhydrous, blocks: [
            CosmeticBlock(name: "Ansatz", positions: [
                .material("jojoba", .init(99, .gram)),
                .material("perfume", .init(0.001, .gram)),
                .material("lavender", .init(1, .gram)),
            ]),
        ])
        let composition = CosmeticComposer.compose(recipe, materials: Self.materials)
        let entries = CosmeticAllergens.declarable(composition, materials: Self.materials, productType: .anhydrous)
        #expect(entries.last?.name == "Citronellol")
        #expect(entries.last?.share == nil)
    }

    @Test func labelAppendsAllergensTheListDoesNotName() {
        let batch = CosmeticBatch(recipeID: "lotion", recipeName: "Lotion", madeAt: Date(timeIntervalSinceReferenceDate: 0),
                                  factor: 1, bestBefore: Date(timeIntervalSinceReferenceDate: 86_400 * 90))
        let label = CosmeticLabel.of(batch, recipe: Self.lotion, materials: Self.materials, recipes: [:])
        #expect(label.allergens == ["Benzyl Alcohol", "Linalool", "Geraniol", "Coumarin"])
        #expect(label.inciText == "Aqua, Simmondsia Chinensis Seed Oil, Lavandula Angustifolia Oil, Euxyl, Benzyl Alcohol, Linalool, Geraniol, Coumarin")
        // An allergen the INCI list already names (alcohol as a preservative's INCI) is not repeated.
        var named = label
        named.inci = ["Aqua", "Linalool"]
        #expect(named.inciText == "Aqua, Linalool, Benzyl Alcohol, Geraniol, Coumarin")
    }

    @Test func editorTextRoundTrips() {
        let parsed = CosmeticAllergens.parse("Linalool 30 %, Limonene 0,5%; Geraniol 1.5 %\nCitronellol")
        #expect(parsed == [.init("Linalool", share: 0.30), .init("Limonene", share: 0.005), .init("Geraniol", share: 0.015), .init("Citronellol")])
        #expect(CosmeticAllergens.text(parsed, decimalSeparator: ",") == "Linalool 30 %, Limonene 0,5 %, Geraniol 1,5 %, Citronellol")
        #expect(CosmeticAllergens.parse(CosmeticAllergens.text(parsed)) == parsed)
        #expect(CosmeticAllergens.parse("") == [])
        #expect(CosmeticAllergens.percent(0.00305) == "0.305")
    }

    @Test func starterOilsCarryAllergensAndOldStoresGetThemOnce() {
        let lavender = CosmeticStarterMaterials.all.first { $0.id == "starter-lavender" }
        #expect(lavender?.allergens?.contains { $0.name == "Linalool" } == true)
        // A stored copy from before: gets the allergens; one the user already filled keeps its own.
        var old = lavender!
        old.allergens = nil
        var own = lavender!
        own.allergens = [.init("Linalool", share: 0.35)]
        let refreshed = CosmeticStarterMaterials.refreshed([old, own] + CosmeticStarterMaterials.all.filter { $0.id != "starter-lavender" })
        #expect(refreshed.count == 1)
        #expect(refreshed.first?.allergens == lavender?.allergens)
    }

    @Test func mergingKeepsAllergensOfEitherSide() {
        var bare = Self.lavender
        bare.allergens = nil
        #expect(bare.absorbing(Self.lavender).allergens == Self.lavender.allergens)
        #expect(Self.lavender.absorbing(bare).allergens == Self.lavender.allergens)
        #expect(CosmeticMaterial(id: "x", name: "X", category: .preservative).absorbing(Self.euxyl).effectivePHRange == 3...5.5)
    }

    @Test func oldDocumentsDecodeWithoutTheNewFields() throws {
        let data = try JSONEncoder().encode(Self.jojoba)
        var json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        json.removeValue(forKey: "allergens")
        json.removeValue(forKey: "effectivePHRange")
        let decoded = try JSONDecoder().decode(CosmeticMaterial.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.allergens == nil)
        #expect(decoded == Self.jojoba)
    }

    // MARK: Preservation

    @Test func anhydrousNeedsNoPreservative() {
        let balm = CosmeticRecipe(id: "balm", name: "Balsam", productType: .anhydrous, blocks: [
            CosmeticBlock(name: "Ansatz", positions: [.material("jojoba", .init(50, .gram))]),
        ])
        let composition = CosmeticComposer.compose(balm, materials: Self.materials)
        #expect(CosmeticPreservationAdvice.of(balm, composition: composition, materials: Self.materials) == .anhydrous)
    }

    @Test func preservedByAPreservativeLineOrByAnOption() {
        let composition = CosmeticComposer.compose(Self.lotion, materials: Self.materials)
        #expect(CosmeticPreservationAdvice.of(Self.lotion, composition: composition, materials: Self.materials) == .preserved(materialIDs: ["euxyl"]))

        var bare = Self.lotion
        bare.blocks[0].positions.removeLast()
        bare.preservations = [CosmeticPreservation(id: "spirit", name: "Alkohol", positions: [.material("spirit", .init(10, .milliliter))], shelfLifeDays: 60)]
        let none = CosmeticComposer.compose(bare, materials: Self.materials)
        #expect(CosmeticPreservationAdvice.of(bare, composition: none, materials: Self.materials) == .unpreserved)
        let chosen = CosmeticSelection(preservationID: "spirit")
        let withSpirit = CosmeticComposer.compose(bare, chosen, materials: Self.materials)
        #expect(CosmeticPreservationAdvice.of(bare, chosen, composition: withSpirit, materials: Self.materials) == .preserved(materialIDs: ["spirit"]))
    }

    @Test func preservativeOutsideTheTargetPHIsAFinding() {
        // Emulsion aims at 5…6, Euxyl works at 3…5.5: overlapping, no finding.
        let composition = CosmeticComposer.compose(Self.lotion, materials: Self.materials)
        let fine = CosmeticPlausibility.findings(Self.lotion, composition: composition, materials: Self.materials)
        #expect(!fine.contains { if case .preservativeOutsidePH = $0 { return true } else { return false } })
        // A recipe that aims at pH 7…8 with the same preservative.
        var alkaline = Self.lotion
        alkaline.targetPH = 7...8
        let findings = CosmeticPlausibility.findings(alkaline, composition: composition, materials: Self.materials)
        #expect(findings.contains(.preservativeOutsidePH(materialID: "euxyl", range: 3...5.5, targetPH: 7...8)))
    }

    @Test func notANumberIsNoShare() {
        #expect(CosmeticAllergens.parse("Linalool nan, Citral inf") == [.init("Linalool"), .init("Citral")])
    }
}
