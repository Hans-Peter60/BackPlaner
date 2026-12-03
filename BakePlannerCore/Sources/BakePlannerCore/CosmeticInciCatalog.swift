//
//  CosmeticInciCatalog.swift
//  BakePlannerCore
//
//  INCI names of raw materials people buy for home-made cosmetics, under
//  the names shops sell them by, so a new material gets its INCI line with
//  one tap instead of being typed from the bottle. Where an essential oil
//  usually carries fragrance allergens, typical shares come along; the
//  bottle's own data sheet goes first. Trade names that stand for several
//  products (Emulsan, Lamecreme, Tensoderm …) are left out on purpose.
//

import Foundation

public enum CosmeticInciCatalog {

    public struct Entry: Equatable, Sendable {
        /// The names the entry answers to; the first is the usual one.
        public var names: [String]
        public var inci: [String]
        public var category: CosmeticMaterial.Category
        public var allergens: [CosmeticAllergen]?
        public var density: Double?
    }

    /// What the catalog and the starter materials know about a name:
    /// INCI names, the category, allergens and density; nil for a name
    /// nobody knows.
    public static func suggestion(for name: String) -> Entry? {
        let key = CosmeticNameKey.key(name)
        guard !key.isEmpty else { return nil }
        if let entry = byKey[key] { return entry }
        if let starter = CosmeticStarterMaterials.all.first(where: { starter in
            ([starter.name] + starter.synonyms).contains { CosmeticNameKey.key($0) == key }
        }), !starter.inci.isEmpty {
            return Entry(names: [starter.name], inci: starter.inci.map(\.name), category: starter.category,
                         allergens: starter.allergens, density: starter.density)
        }
        return nil
    }

    private static let byKey: [String: Entry] = {
        var table: [String: Entry] = [:]
        for entry in all {
            for name in entry.names {
                let key = CosmeticNameKey.key(name)
                if !key.isEmpty, table[key] == nil { table[key] = entry }
            }
        }
        return table
    }()

    private static func entry(_ names: [String], _ inci: [String], _ category: CosmeticMaterial.Category,
                              allergens: [CosmeticAllergen]? = nil, density: Double? = nil) -> Entry {
        Entry(names: names, inci: inci, category: category, allergens: allergens, density: density)
    }

    public static let all: [Entry] = [
        // Oils
        entry(["Kokosöl", "Kokosnussöl", "Kokosfett"], ["Cocos Nucifera Oil"], .oil, density: 0.92),
        entry(["Olivenöl"], ["Olea Europaea Fruit Oil"], .oil, density: 0.91),
        entry(["Sonnenblumenöl"], ["Helianthus Annuus Seed Oil"], .oil, density: 0.92),
        entry(["Rizinusöl"], ["Ricinus Communis Seed Oil"], .oil, density: 0.96),
        entry(["Traubenkernöl"], ["Vitis Vinifera Seed Oil"], .oil, density: 0.92),
        entry(["Aprikosenkernöl", "Marillenkernöl"], ["Prunus Armeniaca Kernel Oil"], .oil, density: 0.91),
        entry(["Macadamianussöl", "Macadamiaöl"], ["Macadamia Ternifolia Seed Oil"], .oil, density: 0.91),
        entry(["Nachtkerzenöl"], ["Oenothera Biennis Oil"], .oil, density: 0.92),
        entry(["Hanföl", "Hanfsamenöl"], ["Cannabis Sativa Seed Oil"], .oil, density: 0.92),
        entry(["Distelöl", "Safloröl"], ["Carthamus Tinctorius Seed Oil"], .oil, density: 0.92),
        entry(["Sesamöl"], ["Sesamum Indicum Seed Oil"], .oil, density: 0.92),
        entry(["Walnussöl"], ["Juglans Regia Seed Oil"], .oil, density: 0.92),
        entry(["Haselnussöl"], ["Corylus Avellana Seed Oil"], .oil, density: 0.91),
        entry(["Borretschöl", "Borretschsamenöl"], ["Borago Officinalis Seed Oil"], .oil, density: 0.92),
        entry(["Granatapfelkernöl", "Granatapfelsamenöl"], ["Punica Granatum Seed Oil"], .oil, density: 0.93),
        entry(["Marulaöl"], ["Sclerocarya Birrea Seed Oil"], .oil, density: 0.91),
        entry(["Babassuöl"], ["Orbignya Oleifera Seed Oil"], .oil, density: 0.92),
        entry(["Reiskeimöl", "Reisöl"], ["Oryza Sativa Bran Oil"], .oil, density: 0.92),
        entry(["Kameliensamenöl", "Kamelienöl"], ["Camellia Oleifera Seed Oil"], .oil, density: 0.91),
        entry(["Schwarzkümmelöl"], ["Nigella Sativa Seed Oil"], .oil, density: 0.92),
        entry(["Leinöl", "Leinsamenöl"], ["Linum Usitatissimum Seed Oil"], .oil, density: 0.93),
        entry(["Neutralöl", "MCT-Öl", "Kokosfraktion"], ["Caprylic/Capric Triglyceride"], .oil, density: 0.95),
        entry(["Johanniskrautöl", "Rotöl"], ["Hypericum Perforatum Extract", "Helianthus Annuus Seed Oil"], .oil, density: 0.92),
        entry(["Ringelblumenöl", "Calendulaöl"], ["Calendula Officinalis Flower Extract", "Helianthus Annuus Seed Oil"], .oil, density: 0.92),
        entry(["Arnikaöl"], ["Arnica Montana Flower Extract", "Helianthus Annuus Seed Oil"], .oil, density: 0.92),
        // Butters
        entry(["Mangobutter", "Mangokernbutter"], ["Mangifera Indica Seed Butter"], .butter, density: 0.90),
        entry(["Murumurubutter"], ["Astrocaryum Murumuru Seed Butter"], .butter, density: 0.90),
        entry(["Cupuaçubutter", "Cupuacubutter"], ["Theobroma Grandiflorum Seed Butter"], .butter, density: 0.90),
        // Waxes and consistency givers
        entry(["Candelillawachs"], ["Euphorbia Cerifera Wax"], .wax, density: 0.98),
        entry(["Carnaubawachs"], ["Copernicia Cerifera Wax"], .wax, density: 0.99),
        entry(["Sonnenblumenwachs"], ["Helianthus Annuus Seed Cera"], .wax, density: 0.96),
        entry(["Reiswachs", "Reiskleiewachs"], ["Oryza Sativa Cera"], .wax, density: 0.97),
        entry(["Lanolin", "Wollwachs", "Wollfett"], ["Lanolin"], .wax, density: 0.94),
        entry(["Cetylalkohol"], ["Cetyl Alcohol"], .wax, density: 0.81),
        entry(["Cetearylalkohol", "Cetylstearylalkohol"], ["Cetearyl Alcohol"], .wax, density: 0.82),
        entry(["Stearinsäure"], ["Stearic Acid"], .wax, density: 0.85),
        entry(["Sheabutter raffiniert"], ["Butyrospermum Parkii Butter"], .butter, density: 0.91),
        // Emulsifiers
        entry(["Olivem 1000"], ["Cetearyl Olivate", "Sorbitan Olivate"], .emulsifier),
        entry(["Montanov 68"], ["Cetearyl Alcohol", "Cetearyl Glucoside"], .emulsifier),
        entry(["Emulsan", "Emulsan II"], ["Methyl Glucose Sesquistearate"], .emulsifier),
        entry(["Tegomuls", "Tegomuls 90 S"], ["Glyceryl Stearate"], .emulsifier),
        entry(["Glycerinmonostearat", "GMS"], ["Glyceryl Stearate"], .emulsifier),
        entry(["Xyliance"], ["Cetearyl Wheat Straw Glycosides", "Cetearyl Alcohol"], .emulsifier),
        entry(["Lysolecithin"], ["Lysolecithin"], .emulsifier),
        entry(["Polysorbat 80", "Tween 80"], ["Polysorbate 80"], .emulsifier, density: 1.07),
        entry(["Polysorbat 20", "Tween 20"], ["Polysorbate 20"], .emulsifier, density: 1.1),
        entry(["Mulsifan", "Mulsifan CPA"], ["PEG-40 Hydrogenated Castor Oil"], .emulsifier, density: 1.05),
        entry(["Lamesoft PO 65"], ["Coco-Glucoside", "Glyceryl Oleate"], .emulsifier, density: 1.0),
        // Surfactants
        entry(["Betain", "Kokosbetain", "Cocamidopropyl Betain"], ["Cocamidopropyl Betaine", "Aqua"], .surfactant, density: 1.04),
        entry(["Zuckertensid", "Plantacare 818", "Coco Glucoside"], ["Coco-Glucoside", "Aqua"], .surfactant, density: 1.1),
        entry(["Plantacare 2000", "Decyl Glucoside"], ["Decyl Glucoside", "Aqua"], .surfactant, density: 1.1),
        entry(["Plantacare 1200", "Lauryl Glucoside"], ["Lauryl Glucoside", "Aqua"], .surfactant, density: 1.1),
        entry(["SLSA", "Sodium Lauryl Sulfoacetate"], ["Sodium Lauryl Sulfoacetate"], .surfactant),
        entry(["SCI", "Sodium Cocoyl Isethionate"], ["Sodium Cocoyl Isethionate"], .surfactant),
        // Thickeners
        entry(["Xanthan", "Xanthan Gum"], ["Xanthan Gum"], .thickener),
        entry(["Guarkernmehl", "Guar"], ["Cyamopsis Tetragonoloba Gum"], .thickener),
        entry(["Hydroxyethylcellulose", "Natrosol", "HEC"], ["Hydroxyethylcellulose"], .thickener),
        entry(["Carbomer", "Carbopol"], ["Carbomer"], .thickener),
        entry(["Kaolin", "weiße Tonerde", "Porzellanerde"], ["Kaolin"], .thickener, density: 1.0),
        entry(["Pfeilwurzelmehl", "Arrowroot"], ["Maranta Arundinacea Root Powder"], .thickener),
        // Actives
        entry(["Allantoin"], ["Allantoin"], .active),
        entry(["Harnstoff", "Urea"], ["Urea"], .active),
        entry(["Hyaluronsäure", "Hyaluron", "Natriumhyaluronat"], ["Sodium Hyaluronate"], .active),
        entry(["Aloe Vera Gel", "Aloe-Vera-Gel", "Aloe Vera Konzentrat", "Aloe Vera Saft"], ["Aloe Barbadensis Leaf Juice"], .active, density: 1.0),
        entry(["Niacinamid", "Vitamin B3"], ["Niacinamide"], .active),
        entry(["Milchsäure"], ["Lactic Acid"], .phAdjuster, density: 1.2),
        entry(["Natriumlaktat", "Natriumlactat"], ["Sodium Lactate"], .active, density: 1.3),
        entry(["Vitamin C", "Ascorbinsäure"], ["Ascorbic Acid"], .active),
        entry(["Koffein", "Coffein"], ["Caffeine"], .active),
        entry(["Salicylsäure"], ["Salicylic Acid"], .active),
        entry(["Zinkoxid"], ["Zinc Oxide"], .other, density: 1.0),
        entry(["Titandioxid"], ["Titanium Dioxide"], .other, density: 1.0),
        entry(["Honig"], ["Mel"], .active, density: 1.4),
        entry(["Propolis", "Propolistinktur"], ["Propolis Extract"], .active),
        entry(["Sorbit", "Sorbitol"], ["Sorbitol"], .active, density: 1.3),
        entry(["Pentylenglycol", "Pentylene Glycol"], ["Pentylene Glycol"], .active, density: 0.99),
        entry(["Propandiol", "Propanediol"], ["Propanediol"], .active, density: 1.05),
        entry(["Weizenprotein", "Weizenproteinhydrolysat"], ["Hydrolyzed Wheat Protein"], .active, density: 1.1),
        entry(["Seidenprotein", "Seidenproteinhydrolysat"], ["Hydrolyzed Silk"], .active, density: 1.1),
        entry(["Keratin", "Keratinhydrolysat"], ["Hydrolyzed Keratin"], .active, density: 1.1),
        entry(["Meersalz", "Totes-Meer-Salz"], ["Maris Sal"], .other),
        entry(["Magnesiumchlorid"], ["Magnesium Chloride"], .other),
        entry(["Squalan pflanzlich", "Olivensqualan"], ["Squalane"], .oil, density: 0.81),
        entry(["Tocopherol", "Vitamin E natürlich"], ["Tocopherol"], .active, density: 0.95),
        // pH and preservation
        entry(["Kaliumsorbat"], ["Potassium Sorbate"], .preservative),
        entry(["Natriumbenzoat"], ["Sodium Benzoate"], .preservative),
        entry(["Benzylalkohol"], ["Benzyl Alcohol"], .preservative, allergens: [.init("Benzyl Alcohol", share: 1)], density: 1.04),
        entry(["Dehydracetsäure"], ["Dehydroacetic Acid"], .preservative),
        entry(["Euxyl K 903"], ["Benzyl Alcohol", "Benzoic Acid", "Dehydroacetic Acid", "Tocopherol"], .preservative,
              allergens: [.init("Benzyl Alcohol", share: 0.8)], density: 1.05),
        entry(["Geogard 221", "Cosgard"], ["Dehydroacetic Acid", "Benzyl Alcohol"], .preservative,
              allergens: [.init("Benzyl Alcohol", share: 0.9)], density: 1.05),
        entry(["Natriumhydroxid", "Natronlauge", "NaOH"], ["Sodium Hydroxide"], .phAdjuster),
        entry(["Natron", "Natriumhydrogencarbonat"], ["Sodium Bicarbonate"], .other),
        // Hydrolates
        entry(["Hamameliswasser", "Hamamelishydrolat", "Zaubernusswasser"], ["Hamamelis Virginiana Water"], .water, density: 1),
        entry(["Orangenblütenwasser", "Neroliwasser", "Orangenblütenhydrolat"], ["Citrus Aurantium Amara Flower Water"], .water, density: 1),
        entry(["Lavendelwasser", "Lavendelhydrolat"], ["Lavandula Angustifolia Flower Water"], .water, density: 1),
        entry(["Kamillenwasser", "Kamillenhydrolat"], ["Chamomilla Recutita Flower Water"], .water, density: 1),
        entry(["Pfefferminzwasser", "Pfefferminzhydrolat"], ["Mentha Piperita Water"], .water, density: 1),
        entry(["Rosenhydrolat"], ["Rosa Damascena Flower Water"], .water, density: 1),
        // Essential oils with their usual allergens (typical analyses)
        entry(["Teebaumöl"], ["Melaleuca Alternifolia Leaf Oil"], .fragrance, allergens: [.init("Limonene", share: 0.01)]),
        entry(["Rosmarinöl"], ["Rosmarinus Officinalis Leaf Oil"], .fragrance, allergens: [.init("Limonene", share: 0.03), .init("Linalool", share: 0.01)]),
        entry(["Eukalyptusöl"], ["Eucalyptus Globulus Leaf Oil"], .fragrance, allergens: [.init("Limonene", share: 0.07)]),
        entry(["Zitronenöl"], ["Citrus Limon Peel Oil"], .fragrance,
              allergens: [.init("Limonene", share: 0.65), .init("Citral", share: 0.02), .init("Linalool", share: 0.002), .init("Geraniol", share: 0.001)]),
        entry(["Grapefruitöl", "Pampelmusenöl"], ["Citrus Paradisi Peel Oil"], .fragrance, allergens: [.init("Limonene", share: 0.9), .init("Citral", share: 0.002)]),
        entry(["Bergamotteöl", "Bergamottöl"], ["Citrus Aurantium Bergamia Peel Oil"], .fragrance,
              allergens: [.init("Limonene", share: 0.4), .init("Linalool", share: 0.1), .init("Citral", share: 0.002), .init("Geraniol", share: 0.001)]),
        entry(["Rosengeranienöl", "Geraniumöl", "Palmarosaöl"], ["Pelargonium Graveolens Oil"], .fragrance,
              allergens: [.init("Citronellol", share: 0.3), .init("Geraniol", share: 0.15), .init("Linalool", share: 0.06), .init("Citral", share: 0.01)]),
        entry(["Ylang-Ylang-Öl", "Ylang Ylang"], ["Cananga Odorata Flower Oil"], .fragrance,
              allergens: [.init("Linalool", share: 0.1), .init("Benzyl Benzoate", share: 0.07), .init("Geraniol", share: 0.03),
                          .init("Benzyl Salicylate", share: 0.02), .init("Farnesol", share: 0.02), .init("Isoeugenol", share: 0.005)]),
        entry(["Nelkenöl", "Gewürznelkenöl"], ["Eugenia Caryophyllus Bud Oil"], .fragrance, allergens: [.init("Eugenol", share: 0.8), .init("Isoeugenol", share: 0.001)]),
        entry(["Rosenöl"], ["Rosa Damascena Flower Oil"], .fragrance,
              allergens: [.init("Citronellol", share: 0.35), .init("Geraniol", share: 0.15), .init("Linalool", share: 0.02), .init("Eugenol", share: 0.01), .init("Farnesol", share: 0.01)]),
        entry(["Neroliöl", "Orangenblütenöl"], ["Citrus Aurantium Amara Flower Oil"], .fragrance,
              allergens: [.init("Linalool", share: 0.35), .init("Limonene", share: 0.15), .init("Geraniol", share: 0.03), .init("Farnesol", share: 0.02)]),
        entry(["Melissenöl"], ["Melissa Officinalis Leaf Oil"], .fragrance, allergens: [.init("Citral", share: 0.5), .init("Geraniol", share: 0.02)]),
        entry(["Weihrauchöl", "Olibanumöl"], ["Boswellia Carterii Oil"], .fragrance, allergens: [.init("Limonene", share: 0.1), .init("Linalool", share: 0.01)]),
        entry(["Kamillenöl blau", "Kamille blau"], ["Chamomilla Recutita Flower Oil"], .fragrance, allergens: []),
        entry(["Sandelholzöl"], ["Santalum Album Oil"], .fragrance, allergens: []),
        entry(["Zedernholzöl", "Zedernöl"], ["Cedrus Atlantica Bark Oil"], .fragrance, allergens: []),
        entry(["Patchouliöl"], ["Pogostemon Cablin Oil"], .fragrance, allergens: []),
        entry(["Vanilleextrakt", "Vanille-Extrakt"], ["Vanilla Planifolia Fruit Extract"], .fragrance, allergens: []),
        entry(["Tonkabohnenextrakt", "Tonka absolue"], ["Dipteryx Odorata Seed Extract"], .fragrance, allergens: [.init("Coumarin", share: 0.9)]),
        entry(["Thymianöl"], ["Thymus Vulgaris Oil"], .fragrance, allergens: [.init("Linalool", share: 0.05), .init("Limonene", share: 0.01)]),
        entry(["Zypressenöl"], ["Cupressus Sempervirens Oil"], .fragrance, allergens: [.init("Limonene", share: 0.03)]),
        entry(["Wacholderbeeröl", "Wacholderöl"], ["Juniperus Communis Fruit Oil"], .fragrance, allergens: [.init("Limonene", share: 0.05)]),
    ]
}
