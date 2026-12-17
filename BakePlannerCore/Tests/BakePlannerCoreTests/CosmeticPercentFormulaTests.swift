import Foundation
import Testing
@testable import BakePlannerCore

struct CosmeticPercentFormulaTests {

    private let water = CosmeticMaterial(id: "water", name: "Wasser", category: .water, density: 1)
    private let oil = CosmeticMaterial(id: "oil", name: "Jojobaöl", category: .oil, density: 0.86)
    private let emulsifier = CosmeticMaterial(id: "emu", name: "Emulsan", category: .emulsifier)
    private let euxyl = CosmeticMaterial(id: "euxyl", name: "Euxyl", category: .preservative,
                                         dosingRule: .init(CosmeticQuantity(1, .drop), perGrams: 10))
    private let baseWater = CosmeticMaterial(id: "basewater", name: "Basiswasser", category: .preservative)

    private var materials: [String: CosmeticMaterial] {
        Dictionary(uniqueKeysWithValues: [water, oil, emulsifier, euxyl, baseWater].map { ($0.id, $0) })
    }

    /// 70 ml water, 20 ml oil, 2 TL emulsifier.
    private var lotion: CosmeticRecipe {
        CosmeticRecipe(id: "lotion", name: "Lotion", productType: .emulsion, blocks: [
            CosmeticBlock(id: "fat", name: "Fettphase", positions: [
                .material("oil", .init(20, .milliliter), position: "oil"),
                .material("emu", .init(2, .teaspoon), position: "emu"),
            ]),
            CosmeticBlock(id: "water", name: "Wasserphase", positions: [
                .material("water", .init(70, .milliliter), position: "water"),
            ]),
        ])
    }

    @Test func startTurnsAmountsIntoGramsAndTheTotalIntoTheBatchSize() throws {
        let recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        #expect(recipe.position(id: "oil")?.quantity == CosmeticQuantity(17.2, .gram))
        #expect(recipe.position(id: "water")?.quantity == CosmeticQuantity(70, .gram))
        let emulsifierGrams = try #require(recipe.position(id: "emu")?.quantity.amount)
        let base = try #require(recipe.percentBaseGrams)
        #expect(abs(base - (17.2 + 70 + emulsifierGrams)) < 0.01)
        let sum = try #require(CosmeticPercentFormula.sum(of: recipe, materials: materials))
        #expect(abs(sum - 100) < 0.05)
    }

    @Test func theFillerTakesWhatIsLeft() throws {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setBase(200, in: &recipe, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        CosmeticPercentFormula.setPercent(15, ofPosition: "oil", in: &recipe, materials: materials)
        CosmeticPercentFormula.setPercent(5, ofPosition: "emu", in: &recipe, materials: materials)
        #expect(recipe.position(id: "oil")?.quantity == CosmeticQuantity(30, .gram))
        #expect(recipe.position(id: "emu")?.quantity == CosmeticQuantity(10, .gram))
        #expect(recipe.position(id: "water")?.quantity == CosmeticQuantity(160, .gram))
        let water = try #require(CosmeticPercentFormula.percent(ofPosition: "water", in: recipe, materials: materials))
        #expect(abs(water - 80) < 0.01)
        // The filler itself is not set by hand.
        CosmeticPercentFormula.setPercent(10, ofPosition: "water", in: &recipe, materials: materials)
        #expect(recipe.position(id: "water")?.quantity == CosmeticQuantity(160, .gram))
    }

    @Test func aNewBatchSizeKeepsThePercentages() throws {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        CosmeticPercentFormula.setPercent(20, ofPosition: "oil", in: &recipe, materials: materials)
        CosmeticPercentFormula.setBase(50, in: &recipe, materials: materials)
        #expect(recipe.position(id: "oil")?.quantity == CosmeticQuantity(10, .gram))
        let oil = try #require(CosmeticPercentFormula.percent(ofPosition: "oil", in: recipe, materials: materials))
        #expect(abs(oil - 20) < 0.01)
        let sum = try #require(CosmeticPercentFormula.sum(of: recipe, materials: materials))
        #expect(abs(sum - 100) < 0.05)
    }

    @Test func aPreservativeByDosingRuleIsPartOfTheHundred() throws {
        var recipe = lotion
        recipe.preservations = [CosmeticPreservation(id: "eux", name: "Euxyl", positions: [
            CosmeticPosition(id: "eux-drops", .material(id: "euxyl"), CosmeticQuantity(10, .drop), followsDosingRule: true),
        ], shelfLifeDays: 90)]
        recipe = CosmeticPercentFormula.start(recipe, materials: materials)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        let sum = try #require(CosmeticPercentFormula.sum(of: recipe, materials: materials))
        // Whole drops: within one drop (0.05 g) of 100 g.
        #expect(abs(sum - 100) < 0.1)
        #expect(CosmeticPercentFormula.percent(ofPosition: "eux-drops", in: recipe, materials: materials) != nil)
    }

    @Test func aReplacementComesOffTheFillerAndTheSumStays() throws {
        var recipe = lotion
        recipe.preservations = [CosmeticPreservation(id: "bw", name: "Basiswasser", positions: [
            CosmeticPosition(id: "bw-pos", .material(id: "basewater"), CosmeticQuantity(11, .milliliter),
                             replaces: .init(positionID: "water", quantity: CosmeticQuantity(11, .milliliter))),
        ], shelfLifeDays: 90)]
        recipe = CosmeticPercentFormula.start(recipe, materials: materials)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        let sum = try #require(CosmeticPercentFormula.sum(of: recipe, materials: materials))
        #expect(abs(sum - 100) < 0.05)
        // Water as it goes in: what is left after oil, emulsifier and Basiswasser.
        let water = try #require(CosmeticPercentFormula.percent(ofPosition: "water", in: recipe, materials: materials))
        let others = ["oil", "emu", "bw-pos"].compactMap { CosmeticPercentFormula.percent(ofPosition: $0, in: recipe, materials: materials) }
        #expect(abs(water + others.reduce(0, +) - 100) < 0.05)
    }

    @Test func aShareStaysAsTypedAndABatchSizeTypedDigitByDigitLosesNothing() throws {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        CosmeticPercentFormula.setPercent(5, ofPosition: "emu", in: &recipe, materials: materials)
        let typed = try #require(CosmeticPercentFormula.percent(ofPosition: "emu", in: recipe, materials: materials))
        #expect(abs(typed - 5) < 0.0001)
        let oil = try #require(CosmeticPercentFormula.percent(ofPosition: "oil", in: recipe, materials: materials))
        for grams in [2.0, 20, 200] { CosmeticPercentFormula.setBase(grams, in: &recipe, materials: materials) }
        let emuAfter = try #require(CosmeticPercentFormula.percent(ofPosition: "emu", in: recipe, materials: materials))
        let oilAfter = try #require(CosmeticPercentFormula.percent(ofPosition: "oil", in: recipe, materials: materials))
        #expect(abs(emuAfter - 5) < 0.001)
        #expect(abs(oilAfter - oil) < 0.001)
    }

    @Test func theFillerNeverGoesBelowNothing() {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        CosmeticPercentFormula.setPercent(120, ofPosition: "oil", in: &recipe, materials: materials)
        #expect(recipe.position(id: "water")?.quantity == CosmeticQuantity(0, .gram))
        #expect((CosmeticPercentFormula.sum(of: recipe, materials: materials) ?? 0) > 100)
    }

    @Test func onlyAFixedMaterialCanFill() {
        var recipe = lotion
        recipe.blocks.append(CosmeticBlock(id: "scent", name: "Duft", kind: .optional, positions: [
            .material("oil", .init(1, .gram), position: "scent-oil"),
        ]))
        recipe = CosmeticPercentFormula.start(recipe, materials: materials)
        CosmeticPercentFormula.setFiller("scent-oil", in: &recipe, materials: materials)
        #expect(CosmeticPercentFormula.fillerID(of: recipe) == nil)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        #expect(CosmeticPercentFormula.fillerID(of: recipe) == "water")
        CosmeticPercentFormula.setFiller(nil, in: &recipe, materials: materials)
        #expect(CosmeticPercentFormula.fillerID(of: recipe) == nil)
    }

    @Test func stoppingKeepsTheGramsAndForgetsTheFiller() {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        let grams = recipe.position(id: "water")?.quantity
        let stopped = CosmeticPercentFormula.stop(recipe)
        #expect(stopped.percentBaseGrams == nil)
        #expect(CosmeticPercentFormula.fillerID(of: stopped) == nil)
        #expect(stopped.position(id: "water")?.quantity == grams)
    }

    @Test func theNewFieldsSurviveCodingAndOlderRecipesRead() throws {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        let data = try JSONEncoder().encode(recipe)
        let decoded = try JSONDecoder().decode(CosmeticRecipe.self, from: data)
        #expect(decoded == recipe)
        #expect(CosmeticPercentFormula.fillerID(of: decoded) == "water")
        let older = try JSONDecoder().decode(CosmeticRecipe.self, from: JSONEncoder().encode(lotion))
        #expect(older.percentBaseGrams == nil)
        #expect(older.blocks[1].positions[0].storedFillsRest == nil)
        #expect(CosmeticRecipe(copying: recipe, id: "copy").percentBaseGrams == recipe.percentBaseGrams)
    }

    @Test func aFillerThatNoLongerCountsStaysAsItIs() throws {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials)
        CosmeticPercentFormula.setFiller("water", in: &recipe, materials: materials)
        let water = try #require(recipe.position(id: "water")?.quantity)
        // Made optional in the editor: the sum no longer moves with it.
        recipe.updatePosition(id: "water") { $0.optional = true }
        #expect(CosmeticPercentFormula.fillerID(of: recipe) == nil)
        for _ in 0..<20 { CosmeticPercentFormula.fill(&recipe, materials: materials) }
        #expect(recipe.position(id: "water")?.quantity == water)
        // Kept, the stale mark goes.
        #expect(recipe.normalized.position(id: "water")?.fillsRest == false)
        // A filler without a raw material (weight unknown) does not grow either.
        recipe.updatePosition(id: "water") { $0.optional = false; $0.content = .material(id: "gone") }
        for _ in 0..<20 { CosmeticPercentFormula.fill(&recipe, materials: materials) }
        #expect(recipe.position(id: "water")?.quantity == water)
    }

    @Test func aNewBatchSizeAlsoScalesDropsOfABlend() throws {
        var recipe = CosmeticPercentFormula.start(lotion, materials: materials)
        CosmeticPercentFormula.setBase(100, in: &recipe, materials: materials)
        recipe.blocks.append(CosmeticBlock(id: "scent", name: "Duft", positions: [.material("euxyl", .init(20, .drop), position: "drops")]))
        let before = try #require(CosmeticPercentFormula.percent(ofPosition: "drops", in: recipe, materials: materials))
        CosmeticPercentFormula.setBase(500, in: &recipe, materials: materials)
        #expect(recipe.position(id: "drops")?.quantity == CosmeticQuantity(100, .drop))
        let after = try #require(CosmeticPercentFormula.percent(ofPosition: "drops", in: recipe, materials: materials))
        #expect(abs(after - before) < 0.001)
    }
}
