import Foundation
import Testing
@testable import BakePlannerCore

/// Variants of a CarePlanner recipe: naming, grouping, differences.
struct CosmeticRecipeVariantsTests {

    static let water = CosmeticMaterial(id: "water", name: "Wasser", category: .water, density: 1)
    static let shea = CosmeticMaterial(id: "shea", name: "Sheabutter", category: .butter)
    static let jojoba = CosmeticMaterial(id: "jojoba", name: "Jojobaöl", category: .oil, density: 0.86)
    static let almond = CosmeticMaterial(id: "almond", name: "Mandelöl", category: .oil, density: 0.91)
    static let materials = Dictionary(uniqueKeysWithValues: [water, shea, jojoba, almond].map { ($0.id, $0) })

    static let cream = CosmeticRecipe(id: "cream", name: "Handcreme", productType: .emulsion, blocks: [
        CosmeticBlock(name: "Ansatz", positions: [
            .material("water", .init(60, .gram)), .material("shea", .init(15, .gram)), .material("jojoba", .init(10, .gram)),
        ]),
    ])

    @Test func variantIsNamedLikeBakePlannerAndBranchesOffTheOriginal() {
        var winter = CosmeticRecipeVariants.variant(of: Self.cream, named: CosmeticRecipeVariants.name(for: Self.cream, among: [Self.cream]))
        #expect(winter.name == "Handcreme V1")
        #expect(winter.variantOfID == "cream")
        #expect(winter.id != "cream")
        #expect(winter.blocks == Self.cream.blocks)
        winter.blocks[0].positions[1].quantity = .init(20, .gram)
        // A variant of the variant still belongs to the original, and takes the next number.
        let third = CosmeticRecipeVariants.variant(of: winter, named: CosmeticRecipeVariants.name(for: Self.cream, among: [Self.cream, winter]))
        #expect(third.name == "Handcreme V2")
        #expect(third.variantOfID == "cream")
        #expect(CosmeticRecipeVariants.variants(of: Self.cream, in: [Self.cream, winter, third]).map(\.name) == ["Handcreme V1", "Handcreme V2"])
        #expect(CosmeticRecipeVariants.original(of: winter, in: [Self.cream, winter])?.id == "cream")
        #expect(CosmeticRecipeVariants.original(of: Self.cream, in: [Self.cream, winter]) == nil)
    }

    @Test func listGroupsVariantsUnderTheirOriginal() {
        let winter = CosmeticRecipeVariants.variant(of: Self.cream, named: "Handcreme Winter", id: "winter")
        let other = CosmeticRecipe(id: "gel", name: "Duschgel", productType: .surfactant, blocks: [])
        var orphan = CosmeticRecipeVariants.variant(of: other, named: "Waise", id: "orphan")
        orphan.variantOfID = "gone"
        let rows = CosmeticRecipeVariants.grouped([winter, Self.cream, other, orphan])
        #expect(rows.map(\.recipe.id) == ["cream", "winter", "gel", "orphan"])
        #expect(rows.map(\.isVariant) == [false, true, false, false])
    }

    @Test func differencesNameWhatChangedWasAddedOrDropped() {
        var winter = CosmeticRecipeVariants.variant(of: Self.cream, named: "Winter", id: "winter")
        winter.blocks[0].positions[1].quantity = .init(20, .gram)          // more shea
        winter.blocks[0].positions.remove(at: 2)                           // no jojoba
        winter.blocks[0].positions.append(.material("almond", .init(10, .gram)))
        let differences = CosmeticRecipeVariants.differences(winter, from: Self.cream, materials: Self.materials, recipes: [:])
        #expect(differences == [
            .changed(materialID: "shea", from: 15, to: 20),
            .added(materialID: "almond", grams: 10),
            .removed(materialID: "jojoba", grams: 10),
        ])
        #expect(CosmeticRecipeVariants.differences(Self.cream, from: Self.cream, materials: Self.materials, recipes: [:]).isEmpty)
    }

    @Test func copyingKeepsTheBranchAndOldDocumentsDecode() throws {
        let winter = CosmeticRecipeVariants.variant(of: Self.cream, named: "Winter", id: "winter")
        #expect(CosmeticRecipe(copying: winter, id: "other").variantOfID == "cream")
        let data = try JSONEncoder().encode(Self.cream)
        var json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        json.removeValue(forKey: "variantOfID")
        let decoded = try JSONDecoder().decode(CosmeticRecipe.self, from: JSONSerialization.data(withJSONObject: json))
        #expect(decoded.variantOfID == nil)
    }

    @Test func chainsAndCirclesStillListEveryRecipe() {
        var b = CosmeticRecipe(id: "b", name: "B", productType: .emulsion, blocks: [])
        b.variantOfID = "cream"
        var c = CosmeticRecipe(id: "c", name: "C", productType: .emulsion, blocks: [])
        c.variantOfID = "b"
        #expect(Set(CosmeticRecipeVariants.grouped([Self.cream, b, c]).map(\.recipe.id)) == ["cream", "b", "c"])
        var x = CosmeticRecipe(id: "x", name: "X", productType: .emulsion, blocks: [])
        var y = CosmeticRecipe(id: "y", name: "Y", productType: .emulsion, blocks: [])
        x.variantOfID = "y"
        y.variantOfID = "x"
        #expect(CosmeticRecipeVariants.grouped([x, y]).map(\.recipe.id) == ["x", "y"])
    }
}
