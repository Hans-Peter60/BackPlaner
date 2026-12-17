import Foundation
import Testing
@testable import BakePlannerCore

struct CosmeticHLBTests {

    private func material(_ id: String, _ category: CosmeticMaterial.Category, hlb: Double?) -> CosmeticMaterial {
        var material = CosmeticMaterial(id: id, name: id, category: category, density: 1)
        material.hlb = hlb
        return material
    }

    private var materials: [String: CosmeticMaterial] {
        Dictionary(uniqueKeysWithValues: [
            material("water", .water, hlb: nil),
            material("jojoba", .oil, hlb: 6.5),
            material("shea", .butter, hlb: 8),
            material("argan", .oil, hlb: nil),
            material("low", .emulsifier, hlb: 4),
            material("high", .emulsifier, hlb: 15),
            material("unknown", .emulsifier, hlb: nil),
        ].map { ($0.id, $0) })
    }

    private func cream(_ positions: [CosmeticPosition]) -> CosmeticComposition {
        let recipe = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [CosmeticBlock(name: "Ansatz", positions: positions)])
        return CosmeticComposer.compose(recipe, materials: materials)
    }

    @Test func theOilPhaseNeedsTheWeightedAverage() throws {
        let check = try #require(CosmeticHLBCheck.of(cream([
            .material("water", .init(70, .gram)),
            .material("jojoba", .init(15, .gram)),
            .material("shea", .init(5, .gram)),
            .material("low", .init(4, .gram)),
        ]), materials: materials))
        // (6.5 × 15 + 8 × 5) / 20
        #expect(abs((check.requiredHLB ?? 0) - 6.875) < 0.0001)
        #expect(check.oilGrams == 20)
        #expect(check.emulsifierHLB == 4)
        #expect(check.emulsifierShareOfOils == 0.2)
        #expect(check.fits == false)
        #expect(check.blend == nil)
    }

    @Test func twoEmulsifiersAreSplitToMeetTheOils() throws {
        let check = try #require(CosmeticHLBCheck.of(cream([
            .material("water", .init(70, .gram)),
            .material("jojoba", .init(20, .gram)),
            .material("low", .init(2, .gram)),
            .material("high", .init(2, .gram)),
        ]), materials: materials))
        #expect(check.requiredHLB == 6.5)
        #expect(check.emulsifierHLB == 9.5)
        let blend = try #require(check.blend)
        // 6.5 = 4 + (15 − 4) × x → x = 2.5 / 11 of 4 g for the high one.
        #expect(blend.map(\.materialID) == ["low", "high"])
        #expect(abs(blend[1].grams - 4 * 2.5 / 11) < 0.0001)
        #expect(abs(blend[0].grams + blend[1].grams - 4) < 0.0001)
        // The blend meets the oils.
        let mixed = (blend[0].grams * 4 + blend[1].grams * 15) / 4
        #expect(abs(mixed - 6.5) < 0.0001)
    }

    @Test func materialsWithoutAValueAreNamedAndLeftOut() throws {
        let check = try #require(CosmeticHLBCheck.of(cream([
            .material("jojoba", .init(10, .gram)),
            .material("argan", .init(10, .gram)),
            .material("unknown", .init(2, .gram)),
            .material("high", .init(2, .gram)),
        ]), materials: materials))
        #expect(check.requiredHLB == 6.5)
        #expect(check.oilsWithoutValue == ["argan"])
        #expect(check.emulsifiersWithoutValue == ["unknown"])
        #expect(check.oilGrams == 20)
        #expect(check.emulsifierGrams == 4)
        #expect(check.emulsifierHLB == 15)
    }

    @Test func nothingWithoutOilsOrEmulsifiers() {
        #expect(CosmeticHLBCheck.of(cream([.material("water", .init(90, .gram)), .material("low", .init(2, .gram))]),
                                    materials: materials) == nil)
        #expect(CosmeticHLBCheck.of(cream([.material("jojoba", .init(90, .gram))]), materials: materials) == nil)
    }

    @Test func oilsNeedingMoreThanTheEmulsifiersGiveGetNoBlend() throws {
        let check = try #require(CosmeticHLBCheck.of(cream([
            .material("jojoba", .init(20, .gram)),
            .material("high", .init(2, .gram)),
            .material("high2", .init(2, .gram)),
        ]), materials: materials))
        #expect(check.blend == nil)
        #expect(check.fits == false)
    }

    @Test func startersCarryHLBAndStoredOnesLearnIt() throws {
        let jojoba = try #require(CosmeticStarterMaterials.all.first { $0.id == "starter-jojoba" })
        #expect(jojoba.hlb == 6.5)
        var stored = jojoba
        stored.hlb = nil
        let refreshed = CosmeticStarterMaterials.refreshed([stored])
        #expect(refreshed.first { $0.id == "starter-jojoba" }?.hlb == 6.5)
        var own = jojoba
        own.hlb = 7.5
        #expect(CosmeticStarterMaterials.refreshed([own]).first { $0.id == "starter-jojoba" } == nil)
        // English and French starters keep it.
        #expect(CosmeticStarterMaterials.all(languageCode: "en").first { $0.id == "starter-jojoba" }?.hlb == 6.5)
    }

    @Test func hlbSurvivesCodingAndMerging() throws {
        var material = material("x", .oil, hlb: 7)
        let decoded = try JSONDecoder().decode(CosmeticMaterial.self, from: JSONEncoder().encode(material))
        #expect(decoded.hlb == 7)
        material.hlb = nil
        #expect(material.absorbing(self.material("y", .oil, hlb: 9)).hlb == 9)
    }

    @Test func noSplitWithAThirdEmulsifier() throws {
        var materials = materials
        var middle = material("middle", .emulsifier, hlb: 10)
        middle.density = 1
        materials["middle"] = middle
        let recipe = CosmeticRecipe(name: "Creme", productType: .emulsion, blocks: [CosmeticBlock(name: "Ansatz", positions: [
            .material("jojoba", .init(20, .gram)), .material("low", .init(2, .gram)),
            .material("high", .init(1, .gram)), .material("middle", .init(3, .gram)),
        ])])
        let check = try #require(CosmeticHLBCheck.of(CosmeticComposer.compose(recipe, materials: materials), materials: materials))
        #expect(check.blend == nil)
        // Nor when one of two has no value: its grams would be left out.
        let unknown = try #require(CosmeticHLBCheck.of(cream([.material("jojoba", .init(20, .gram)), .material("low", .init(2, .gram)),
                                                         .material("high", .init(1, .gram)), .material("unknown", .init(1, .gram))]),
                                                  materials: self.materials))
        #expect(unknown.blend == nil)
    }
}
