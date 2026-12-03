import Foundation
import Testing
@testable import BakePlannerCore

/// The cost of a batch and the pH over the batches of a recipe.
struct CosmeticCostTests {

    static let water = CosmeticMaterial(id: "water", name: "Wasser", category: .water, density: 1)
    static let jojoba = CosmeticMaterial(id: "jojoba", name: "Jojobaöl", category: .oil, density: 0.86, packPrice: 12.90, packGrams: 100)
    static let shea = CosmeticMaterial(id: "shea", name: "Sheabutter", category: .butter, packPrice: 8, packGrams: 250)
    static let lavender = CosmeticMaterial(id: "lavender", name: "Lavendelöl", category: .fragrance, packPrice: 6.5, packGrams: 9.2)
    static let materials: [String: CosmeticMaterial] = Dictionary(uniqueKeysWithValues: [water, jojoba, shea, lavender].map { ($0.id, $0) })

    static let fat = CosmeticRecipe(id: "fat", name: "Fettphase", productType: .anhydrous, isIntermediate: true, blocks: [
        CosmeticBlock(name: "Ansatz", positions: [.material("jojoba", .init(50, .gram)), .material("shea", .init(50, .gram))]),
    ])
    static let cream = CosmeticRecipe(id: "cream", name: "Creme", productType: .emulsion, blocks: [
        CosmeticBlock(name: "Ansatz", positions: [
            CosmeticPosition(id: "fat-use", .intermediate(recipeID: "fat"), .init(20, .gram)),
            .material("water", .init(30, .gram)),
            .material("lavender", .init(1, .gram)),
        ]),
    ])

    @Test func sumsPricedMaterialsThroughIntermediatesAndNamesTheRest() {
        let composition = CosmeticComposer.compose(Self.cream, materials: Self.materials, recipes: ["fat": Self.fat])
        let cost = CosmeticCost.of(composition, materials: Self.materials)
        // 10 g jojoba at 0.129 + 10 g shea at 0.032 + 1 g lavender at 6.5/9.2
        #expect(abs(cost.amount - (1.29 + 0.32 + 6.5 / 9.2)) < 1e-9)
        #expect(cost.unpricedMaterialIDs == ["water"])
        #expect(!cost.isComplete)
        #expect(abs(cost.pricedGrams - 21) < 1e-9)
        #expect(abs((cost.per100Grams ?? 0) - cost.amount / 21 * 100) < 1e-9)
    }

    @Test func doubleBatchCostsDouble() {
        let one = CosmeticCost.of(CosmeticComposer.compose(Self.fat, materials: Self.materials), materials: Self.materials)
        let two = CosmeticCost.of(CosmeticComposer.compose(Self.fat, factor: 2, materials: Self.materials), materials: Self.materials)
        #expect(abs(two.amount - 2 * one.amount) < 1e-9)
        #expect(one.isComplete)
        #expect(abs(one.amount - 8.05) < 1e-9)
    }

    @Test func noPriceWithoutBothPackValues() {
        #expect(CosmeticMaterial(id: "x", name: "X", category: .oil, packPrice: 5).pricePerGram == nil)
        #expect(CosmeticMaterial(id: "x", name: "X", category: .oil, packGrams: 100).pricePerGram == nil)
        #expect(CosmeticMaterial(id: "x", name: "X", category: .oil, packPrice: 5, packGrams: 0).pricePerGram == nil)
        #expect(CosmeticMaterial(id: "x", name: "X", category: .oil, packPrice: 0, packGrams: 100).pricePerGram == 0)
        let unpriced = CosmeticMaterial(id: "y", name: "Y", category: .oil)
        #expect(unpriced.absorbing(Self.jojoba).pricePerGram == Self.jojoba.pricePerGram)
        let emptyCost = CosmeticCost.of(CosmeticComposer.compose(Self.cream, materials: ["water": Self.water], recipes: [:]), materials: ["water": Self.water])
        #expect(emptyCost.isEmpty && emptyCost.per100Grams == nil)
    }

    @Test func phSeriesIsOldestFirstWithinAnAxisAroundTargetAndPoints() {
        func batch(_ id: String, daysAgo: Double, ph: Double?) -> CosmeticBatch {
            CosmeticBatch(id: id, recipeID: "cream", recipeName: "Creme", madeAt: Date(timeIntervalSinceReferenceDate: -daysAgo * 86_400),
                          factor: 1, measuredPH: ph, bestBefore: Date(timeIntervalSinceReferenceDate: 0))
        }
        let batches = [batch("a", daysAgo: 1, ph: 5.7), batch("b", daysAgo: 30, ph: 5.4), batch("c", daysAgo: 10, ph: nil), batch("d", daysAgo: 60, ph: 6.4)]
        let series = CosmeticPHSeries.of(batches, target: 5...6)
        #expect(series?.points.map(\.batchID) == ["d", "b", "a"])
        #expect(series?.axis == 4.5...7)
        #expect(CosmeticPHSeries.of([batch("c", daysAgo: 1, ph: nil)], target: 5...6) == nil)
        // At most the last twelve.
        let many = (0..<20).map { batch("m\($0)", daysAgo: Double($0), ph: 5.5) }
        #expect(CosmeticPHSeries.of(many, target: nil)?.points.count == 12)
        #expect(CosmeticPHSeries.of(many, target: nil)?.points.last?.batchID == "m0")
    }
}
