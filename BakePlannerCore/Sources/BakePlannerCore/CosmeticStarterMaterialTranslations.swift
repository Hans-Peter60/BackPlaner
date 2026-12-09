//
//  CosmeticStarterMaterialTranslations.swift
//  BakePlannerCore
//
//  The starter materials in English and French. The materials are written
//  in German (CosmeticStarterMaterials); a new store gets them in the app's
//  language, with the German name kept as a synonym, so a German recipe
//  still finds its materials on import. A store seeded before keeps the
//  names it has — they are the person's data from then on.
//

import Foundation

extension CosmeticStarterMaterials {

    /// The starter materials in `languageCode` ("en", "fr"); German for any
    /// other or nil.
    public static func all(languageCode: String?) -> [CosmeticMaterial] {
        switch languageCode {
        case "en": return english
        case "fr": return french
        default: return all
        }
    }

    private static let english = all.map { translated($0, into: \.en) }
    private static let french = all.map { translated($0, into: \.fr) }

    static func translated(_ material: CosmeticMaterial, into language: KeyPath<Translation, String>) -> CosmeticMaterial {
        var copy = material
        if let name = names[material.id]?[keyPath: language] {
            copy.name = name
            if name.caseInsensitiveCompare(material.name) != .orderedSame,
               !copy.synonyms.contains(where: { $0.caseInsensitiveCompare(material.name) == .orderedSame }) {
                copy.synonyms.insert(material.name, at: 0)
            }
        }
        copy.notes = material.notes.map { note in
            CosmeticMaterial.Note(note.kind, notes[note.text]?[keyPath: language] ?? note.text)
        }
        return copy
    }

    struct Translation: Sendable {
        let en: String
        let fr: String
        init(_ en: String, _ fr: String) {
            self.en = en
            self.fr = fr
        }
    }

    /// Names by material id.
    static let names: [String: Translation] = [
        "starter-water": Translation("Water (boiled)", "Eau (bouillie)"),
        "starter-rosewater": Translation("Rose water", "Eau de rose"),
        "starter-betaine": Translation("Betaine", "Bétaïne"),
        "starter-collagen": Translation("Collagen surfactant", "Tensioactif au collagène"),
        "starter-mild": Translation("Mild surfactant", "Tensioactif doux"),
        "starter-face": Translation("Face surfactant", "Tensioactif visage"),
        "starter-sugar": Translation("Sugar surfactant", "Tensioactif au sucre"),
        "starter-jojoba": Translation("Jojoba oil", "Huile de jojoba"),
        "starter-almond": Translation("Sweet almond oil", "Huile d’amande douce"),
        "starter-argan": Translation("Argan oil", "Huile d’argan"),
        "starter-avocado": Translation("Avocado oil", "Huile d’avocat"),
        "starter-wheatgerm": Translation("Wheat germ oil", "Huile de germe de blé"),
        "starter-rosehip": Translation("Rosehip seed oil", "Huile de rose musquée"),
        "starter-seabuckthorn": Translation("Sea buckthorn seed oil", "Huile de pépins d’argousier"),
        "starter-squalane": Translation("Squalane", "Squalane"),
        "starter-shea": Translation("Shea butter", "Beurre de karité"),
        "starter-cocoa": Translation("Cocoa butter", "Beurre de cacao"),
        "starter-beeswax": Translation("Beeswax", "Cire d’abeille"),
        "starter-emulsan": Translation("Emulsan", "Emulsan"),
        "starter-lecithin": Translation("Fluid lecithin Super", "Lécithine fluide Super"),
        "starter-tensoderm": Translation("Tensoderm", "Tensoderm"),
        "starter-starch": Translation("Corn starch", "Amidon de maïs"),
        "starter-panthenol": Translation("D-Panthenol", "D-Panthénol"),
        "starter-glycerin": Translation("Glycerin", "Glycérine"),
        "starter-vitamine": Translation("Vitamin E acetate", "Acétate de vitamine E"),
        "starter-bisabolol": Translation("Alpha-bisabolol", "Alpha-bisabolol"),
        "starter-liposomes": Translation("Liposome gel 20 %", "Gel de liposomes 20 %"),
        "starter-haarsoft": Translation("Haarsoft", "Haarsoft"),
        "starter-q10": Translation("Coenzyme Q10 fluid", "Coenzyme Q10 fluide"),
        "starter-soda": Translation("Baking soda", "Bicarbonate de soude"),
        "starter-citric": Translation("Citric acid", "Acide citrique"),
        "starter-kalkex": Translation("Kalkex", "Kalkex"),
        "starter-euxyl": Translation("Euxyl", "Euxyl"),
        "starter-biogard": Translation("Biogard", "Biogard"),
        "starter-basewater": Translation("Cosmetic base water", "Eau de base cosmétique"),
        "starter-spirit": Translation("Ethanol", "Alcool éthylique"),
        "starter-lavender": Translation("Lavender oil", "Huile essentielle de lavande"),
        "starter-orange": Translation("Orange oil", "Huile essentielle d’orange"),
        "starter-mandarin": Translation("Mandarin oil", "Huile essentielle de mandarine"),
        "starter-lemongrass": Translation("Lemongrass oil", "Huile essentielle de lemongrass"),
        "starter-litsea": Translation("Litsea cubeba", "Litsea cubeba"),
        "starter-peppermint": Translation("Peppermint oil", "Huile essentielle de menthe poivrée"),
    ]

    /// Notes by their German text.
    static let notes: [String: Translation] = [
        "bildet einen Schutzfilm; mehr Wachs macht den Stift härter":
            Translation("forms a protective film; more wax makes a stick harder",
                        "forme un film protecteur ; plus de cire rend le stick plus dur"),
        "vor dem Einrühren im Wasserbad etwas erwärmen, nach dem Einrühren etwa 2 Minuten quellen lassen und noch einmal rühren":
            Translation("warm slightly in a water bath before stirring it in; afterwards let it swell for about 2 minutes and stir again",
                        "tiédir au bain-marie avant de l’incorporer, puis laisser gonfler environ 2 minutes et remuer à nouveau"),
        "zu dick: mit etwas Wasser verdünnen; bleibt es zu flüssig, den pH-Wert prüfen und etwas Zitrone zugeben":
            Translation("too thick: thin with a little water; if it stays too runny, check the pH and add a little lemon",
                        "trop épais : diluer avec un peu d’eau ; s’il reste trop liquide, vérifier le pH et ajouter un peu de citron"),
        "in die warme Fettphase rühren":
            Translation("stir into the warm fat phase", "incorporer à la phase grasse chaude"),
    ]
}
