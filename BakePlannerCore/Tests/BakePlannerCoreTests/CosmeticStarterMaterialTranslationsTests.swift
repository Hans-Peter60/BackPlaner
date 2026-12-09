import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Starter materials in English and French")
struct CosmeticStarterMaterialTranslationsTests {

    @Test("Every starter material and note has an English and a French translation")
    func everythingTranslated() {
        let ids = Set(CosmeticStarterMaterials.all.map(\.id))
        #expect(Set(CosmeticStarterMaterials.names.keys) == ids)
        let noteTexts = Set(CosmeticStarterMaterials.all.flatMap { $0.notes.map(\.text) })
        #expect(Set(CosmeticStarterMaterials.notes.keys) == noteTexts)
    }

    @Test("A translation keeps every value and adds the German name as a synonym", arguments: ["en", "fr"])
    func valuesKept(language: String) {
        let german = CosmeticStarterMaterials.all
        let translated = CosmeticStarterMaterials.all(languageCode: language)
        #expect(translated.map(\.id) == german.map(\.id))
        for (material, original) in zip(translated, german) {
            #expect(material.category == original.category)
            #expect(material.inci == original.inci)
            #expect(material.density == original.density)
            #expect(material.usageRange == original.usageRange)
            #expect(material.dosingRule == original.dosingRule)
            #expect(material.allergens == original.allergens)
            #expect(material.notes.map(\.kind) == original.notes.map(\.kind))
            if material.name.caseInsensitiveCompare(original.name) != .orderedSame {
                #expect(material.synonyms.contains(original.name))
            }
            #expect(original.synonyms.allSatisfy(material.synonyms.contains))
        }
    }

    @Test("English names read as English")
    func englishNames() {
        let english = Dictionary(uniqueKeysWithValues: CosmeticStarterMaterials.all(languageCode: "en").map { ($0.id, $0) })
        #expect(english["starter-shea"]?.name == "Shea butter")
        #expect(english["starter-water"]?.synonyms.first == "Wasser (abgekocht)")
        #expect(english["starter-q10"]?.notes.first?.text == "stir into the warm fat phase")
    }

    @Test("A new store is seeded in its language; a German one keeps its names")
    func seedingAndRefresh() {
        let missing = CosmeticStarterMaterials.missing(from: [], languageCode: "fr")
        #expect(missing.first { $0.id == "starter-shea" }?.name == "Beurre de karité")

        // A store seeded in German, refreshed on an English device: nothing
        // to change, the German name is not added as its own synonym.
        #expect(CosmeticStarterMaterials.refreshed(CosmeticStarterMaterials.all, languageCode: "en").isEmpty)
        // A deleted starter comes back in the device's language.
        let withoutShea = CosmeticStarterMaterials.all.filter { $0.id != "starter-shea" }
        let restored = CosmeticStarterMaterials.refreshed(withoutShea, languageCode: "en")
        #expect(restored.map(\.name) == ["Shea butter"])
        // An English store stays as it is.
        let english = CosmeticStarterMaterials.all(languageCode: "en")
        #expect(CosmeticStarterMaterials.refreshed(english, languageCode: "en").isEmpty)
    }

    @Test("An English store still finds German import names")
    func importMatchesGerman() {
        let english = CosmeticStarterMaterials.all(languageCode: "en")
        let shea = english.first { $0.id == "starter-shea" }
        #expect(shea?.synonyms.contains("Sheabutter") == true)
    }
}
