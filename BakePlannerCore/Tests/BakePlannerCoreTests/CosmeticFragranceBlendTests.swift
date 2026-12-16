import Foundation
import Testing
@testable import BakePlannerCore

struct CosmeticFragranceBlendTests {

    private let water = CosmeticMaterial(id: "water", name: "Wasser", category: .water, density: 1)
    private let orange = CosmeticMaterial(id: "orange", name: "Orangenöl", category: .fragrance,
                                          allergens: [.init("Limonene", share: 0.94)])
    private let lavender = CosmeticMaterial(id: "lavender", name: "Lavendelöl", category: .fragrance)

    private var materials: [String: CosmeticMaterial] {
        Dictionary(uniqueKeysWithValues: [water, orange, lavender].map { ($0.id, $0) })
    }

    private var blend: CosmeticRecipe {
        var blend = CosmeticRecipe(id: "morning", name: "Guten Morgen", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Duft", role: .fragrance, positions: [
                .material("orange", .init(10, .drop)),
                .material("lavender", .init(4, .drop)),
            ]),
        ])
        blend.isFragranceBlend = true
        return blend
    }

    @Test func aBlendIsScaledFromHundredGramsToTheRecipe() throws {
        var gel = CosmeticRecipe(name: "Duschgel", productType: .surfactant, blocks: [
            CosmeticBlock(name: "Basis", positions: [.material("water", .init(200, .gram))]),
        ])
        let id = try #require(CosmeticFragranceBlend.insert(blend, into: &gel, materials: materials))
        let block = try #require(gel.block(id: id))
        #expect(block.name == "Guten Morgen")
        #expect(block.role == .fragrance)
        #expect(block.kind == .fixed)
        #expect(block.positions.map(\.quantity) == [CosmeticQuantity(20, .drop), CosmeticQuantity(8, .drop)])
        // New ids: the blend's own positions stay untouched.
        #expect(Set(block.positions.map(\.id)).isDisjoint(with: Set(blend.allPositions.map(\.id))))
        // The allergens come along like any essential oil.
        let composition = CosmeticComposer.compose(gel, materials: materials)
        #expect(CosmeticAllergens.declarable(composition, materials: materials, productType: .surfactant).contains { $0.name == "Limonene" })
    }

    @Test func aSecondScentJoinsTheChoiceAndScentsDoNotCountForTheSize() throws {
        var cream = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [
            CosmeticBlock(name: "Basis", positions: [.material("water", .init(50, .gram))]),
            CosmeticBlock(name: "Lavendel", role: .fragrance, kind: .choice(group: "Duft"), positions: [
                .material("lavender", .init(100, .drop)),
            ]),
        ])
        let id = try #require(CosmeticFragranceBlend.insert(blend, into: &cream, materials: materials))
        let block = try #require(cream.block(id: id))
        #expect(block.kind == .choice(group: "Duft"))
        #expect(block.positions.map(\.quantity) == [CosmeticQuantity(5, .drop), CosmeticQuantity(2, .drop)])
    }

    @Test func anEmptyBlendAddsNothingAndBlendsAreListedByName() {
        var empty = CosmeticRecipe(name: "Leer", productType: .emulsion, blocks: [])
        empty.isFragranceBlend = true
        var recipe = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [])
        #expect(CosmeticFragranceBlend.insert(empty, into: &recipe, materials: materials) == nil)
        #expect(recipe.blocks.isEmpty)
        let product = CosmeticRecipe(name: "Abend", productType: .emulsion, blocks: [])
        #expect(CosmeticFragranceBlend.blends(in: [blend, product, empty]).map(\.name) == ["Guten Morgen", "Leer"])
    }

    @Test func theFlagSurvivesCodingCopyingAndIsNeverAnIntermediate() throws {
        var flagged = blend
        flagged.isIntermediate = true
        let normalized = flagged.normalized
        #expect(!normalized.isIntermediate)
        let decoded = try JSONDecoder().decode(CosmeticRecipe.self, from: JSONEncoder().encode(normalized))
        #expect(decoded.isFragranceBlend)
        #expect(CosmeticRecipe(copying: decoded, id: "copy").isFragranceBlend)
    }
}
