//
//  CosmeticStarterMaterials.swift
//  BakePlannerCore
//
//  The raw materials CarePlanner starts with, so a first recipe needs no
//  typing of densities. Densities, loose weights and drop sizes are
//  estimates, usage ranges rough guides; INCI names are given only where
//  the name leaves no doubt — trade names (Emulsan, Tensoderm, Euxyl …)
//  stand for different products, and the person stirring fills them in
//  from the label. Every value can be changed in the app.
//

import Foundation

public enum CosmeticStarterMaterials {

    /// Ids are fixed ("starter-…"), so seeding twice adds nothing.
    public static let all: [CosmeticMaterial] = [
        // Water and watery bases
        material("water", "Wasser (abgekocht)", .water, synonyms: ["Wasser", "destilliertes Wasser", "Aqua"], inci: ["Aqua"], density: 1),
        material("rosewater", "Rosenwasser", .water, inci: ["Rosa Damascena Flower Water"], density: 1),
        // Surfactants
        material("betaine", "Betain", .surfactant, synonyms: ["Kokosbetain"]),
        material("collagen", "Collagentensid", .surfactant),
        material("mild", "Sanfttensid", .surfactant),
        material("face", "Facetensid", .surfactant),
        material("sugar", "Zuckertensid", .surfactant, synonyms: ["Plantacare"]),
        // Oils. HLB values of oils, butters and wax are the usual published
        // "required HLB" for an oil-in-water emulsion, rough guides.
        material("jojoba", "Jojobaöl", .oil, inci: ["Simmondsia Chinensis Seed Oil"], density: 0.86, hlb: 6.5),
        material("almond", "Mandelöl", .oil, inci: ["Prunus Amygdalus Dulcis Oil"], density: 0.91, hlb: 7),
        material("argan", "Arganöl", .oil, inci: ["Argania Spinosa Kernel Oil"], density: 0.91, hlb: 11),
        material("avocado", "Avocadoöl", .oil, inci: ["Persea Gratissima Oil"], density: 0.91, hlb: 7),
        material("wheatgerm", "Weizenkeimöl", .oil, inci: ["Triticum Vulgare Germ Oil"], density: 0.92, hlb: 7),
        material("rosehip", "Hagebuttenkernöl", .oil, synonyms: ["Hagebutten Kernöl", "Wildrosenöl"], inci: ["Rosa Canina Fruit Oil"], density: 0.92, hlb: 7),
        material("seabuckthorn", "Sanddornkernöl", .oil, synonyms: ["Sanddorn Kernöl", "Sanddornöl"], inci: ["Hippophae Rhamnoides Seed Oil"], density: 0.92, hlb: 7),
        material("squalane", "Squalan", .oil, inci: ["Squalane"], density: 0.81, hlb: 11),
        // Butters and waxes
        material("shea", "Sheabutter", .butter, inci: ["Butyrospermum Parkii Butter"], density: 0.91, bulkDensity: 0.8, hlb: 8),
        material("cocoa", "Kakaobutter", .butter, inci: ["Theobroma Cacao Seed Butter"], density: 0.91, bulkDensity: 0.4, hlb: 6),
        material("beeswax", "Bienenwachs", .wax, inci: ["Cera Alba"], density: 0.96, bulkDensity: 0.6,
                 usage: 0.05...0.35, notes: [.init(.effect, "bildet einen Schutzfilm; mehr Wachs macht den Stift härter")], hlb: 12),
        // Emulsifiers and thickeners
        material("emulsan", "Emulsan", .emulsifier),
        material("lecithin", "Fluidlecithin Super", .emulsifier, sensitive: true),
        material("tensoderm", "Tensoderm", .thickener, synonyms: ["Rewoderm"],
                 notes: [.init(.handling, "vor dem Einrühren im Wasserbad etwas erwärmen, nach dem Einrühren etwa 2 Minuten quellen lassen und noch einmal rühren"),
                         .init(.troubleshooting, "zu dick: mit etwas Wasser verdünnen; bleibt es zu flüssig, den pH-Wert prüfen und etwas Zitrone zugeben")]),
        material("starch", "Speisestärke", .thickener, inci: ["Zea Mays Starch"], bulkDensity: 0.55),
        // Actives
        material("panthenol", "D-Panthenol", .active, synonyms: ["Panthenol", "Provitamin B5"], inci: ["Panthenol"], density: 1.2),
        material("glycerin", "Glycerin", .active, inci: ["Glycerin"], density: 1.26),
        material("vitamine", "Vitamin-E-Acetat", .active, synonyms: ["Vitamin E"], inci: ["Tocopheryl Acetate"], density: 0.95),
        material("bisabolol", "Alpha-Bisabolol", .active, inci: ["Bisabolol"], density: 0.93),
        material("liposomes", "Liposomen-Gel 20 %", .active, synonyms: ["Liposomen Gel", "Liposomengel"]),
        material("haarsoft", "Haarsoft", .active),
        material("q10", "Coenzym Q10 Fluid", .active,
                 notes: [.init(.handling, "in die warme Fettphase rühren")]),
        material("soda", "Natron", .other, inci: ["Sodium Bicarbonate"], bulkDensity: 1.1),
        // pH and preservation
        material("citric", "Zitronensäure", .phAdjuster, inci: ["Citric Acid"]),
        material("kalkex", "Kalkex", .phAdjuster),
        // Benzyl alcohol based blends (Euxyl K 903, Biogard) carry the allergen Benzyl Alcohol
        // and work in the acid range; shares and ranges are the makers' usual figures.
        material("euxyl", "Euxyl", .preservative, usage: 0.004...0.012,
                 dosing: .init(CosmeticQuantity(1, .drop), perGrams: 10), allergens: [.init("Benzyl Alcohol", share: 0.8)], ph: 3...5.5),
        material("biogard", "Biogard", .preservative, usage: 0.002...0.01, allergens: [.init("Benzyl Alcohol", share: 0.85)], ph: 3...6),
        material("basewater", "Kosmetisches Basiswasser", .preservative, synonyms: ["Basiswasser"], ph: 3...5.5),
        material("spirit", "Weingeist", .preservative, synonyms: ["Alkohol", "Ethanol", "Primasprit"], inci: ["Alcohol"], density: 0.79),
        // Fragrance
        // Allergen shares are typical analyses of the oils; the bottle's own sheet goes first.
        material("lavender", "Lavendelöl", .fragrance, inci: ["Lavandula Angustifolia Oil"], usage: 0.001...0.01,
                 allergens: [.init("Linalool", share: 0.30), .init("Geraniol", share: 0.01), .init("Limonene", share: 0.005), .init("Coumarin", share: 0.002)]),
        material("orange", "Orangenöl", .fragrance, inci: ["Citrus Aurantium Dulcis Peel Oil"], usage: 0.001...0.01,
                 allergens: [.init("Limonene", share: 0.94), .init("Linalool", share: 0.005), .init("Citral", share: 0.002)]),
        material("mandarin", "Mandarinenöl", .fragrance, inci: ["Citrus Nobilis Peel Oil"], usage: 0.001...0.01,
                 allergens: [.init("Limonene", share: 0.72), .init("Linalool", share: 0.002), .init("Citral", share: 0.001)]),
        material("lemongrass", "Lemongrasöl", .fragrance, inci: ["Cymbopogon Flexuosus Oil"], usage: 0.001...0.006,
                 allergens: [.init("Citral", share: 0.75), .init("Geraniol", share: 0.03), .init("Limonene", share: 0.02), .init("Linalool", share: 0.01)]),
        material("litsea", "Litsea cubeba", .fragrance, inci: ["Litsea Cubeba Fruit Oil"], usage: 0.001...0.006,
                 allergens: [.init("Citral", share: 0.75), .init("Limonene", share: 0.10), .init("Linalool", share: 0.015), .init("Geraniol", share: 0.01)]),
        material("peppermint", "Pfefferminzöl", .fragrance, inci: ["Mentha Piperita Oil"], usage: 0.001...0.005,
                 allergens: [.init("Limonene", share: 0.02), .init("Linalool", share: 0.004)]),
    ]

    private static func material(_ key: String, _ name: String, _ category: CosmeticMaterial.Category,
                                 synonyms: [String] = [], inci: [String] = [], density: Double? = nil,
                                 bulkDensity: Double? = nil, usage: ClosedRange<Double>? = nil,
                                 dosing: CosmeticMaterial.DosingRule? = nil, sensitive: Bool = false,
                                 notes: [CosmeticMaterial.Note] = [], allergens: [CosmeticAllergen]? = nil,
                                 ph: ClosedRange<Double>? = nil, hlb: Double? = nil) -> CosmeticMaterial {
        var material = CosmeticMaterial(id: "starter-\(key)", name: name, synonyms: synonyms, category: category,
                         inci: inci.map { CosmeticMaterial.InciPart($0) }, density: density, bulkDensity: bulkDensity,
                         usageRange: usage, dosingRule: dosing, makesProductSensitive: sensitive, notes: notes,
                         allergens: allergens, effectivePHRange: ph)
        material.hlb = hlb
        return material
    }

    /// The starter materials a store does not have yet, by id, in
    /// `languageCode` (German without one).
    public static func missing(from existing: [CosmeticMaterial], languageCode: String? = nil) -> [CosmeticMaterial] {
        let known = Set(existing.map(\.id))
        return all(languageCode: languageCode).filter { !known.contains($0.id) }
    }
}
