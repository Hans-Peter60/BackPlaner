import Foundation
import Testing
@testable import BakePlannerCore

/// Looking an INCI line up by a shop name.
struct CosmeticInciCatalogTests {

    @Test func findsByAnyNameAndSpelling() {
        #expect(CosmeticInciCatalog.suggestion(for: "Kokosöl")?.inci == ["Cocos Nucifera Oil"])
        #expect(CosmeticInciCatalog.suggestion(for: "kokosnussöl, bio")?.inci == ["Cocos Nucifera Oil"])
        #expect(CosmeticInciCatalog.suggestion(for: "Ylang Ylang")?.allergens?.first?.name == "Linalool")
        #expect(CosmeticInciCatalog.suggestion(for: "Polysorbat 80")?.category == .emulsifier)
        #expect(CosmeticInciCatalog.suggestion(for: "Polysorbat 20")?.inci == ["Polysorbate 20"])
    }

    @Test func starterMaterialsAnswerToo() {
        let jojoba = CosmeticInciCatalog.suggestion(for: "jojobaöl kaltgepresst")
        #expect(jojoba?.inci == ["Simmondsia Chinensis Seed Oil"])
        #expect(jojoba?.density == 0.86)
        let lavender = CosmeticInciCatalog.suggestion(for: "Lavendelöl")
        #expect(lavender?.allergens?.contains { $0.name == "Linalool" } == true)
    }

    @Test func unknownAndAmbiguousNamesGiveNothing() {
        #expect(CosmeticInciCatalog.suggestion(for: "Wundermittel 3000") == nil)
        #expect(CosmeticInciCatalog.suggestion(for: "") == nil)
        // Tensoderm stands for different products; no guess.
        #expect(CosmeticInciCatalog.suggestion(for: "Tensoderm") == nil)
    }

    @Test func everyEntryIsWellFormed() {
        for entry in CosmeticInciCatalog.all {
            #expect(!entry.names.isEmpty && !entry.inci.isEmpty)
            for name in entry.inci { #expect(name.first?.isUppercase == true, "INCI names are capitalised: \(name)") }
            for allergen in entry.allergens ?? [] {
                #expect(CosmeticAllergens.known.contains(allergen.name), "\(allergen.name) is not one of the 26")
            }
        }
    }
}
