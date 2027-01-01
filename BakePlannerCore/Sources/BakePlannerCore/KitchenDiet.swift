//
//  KitchenDiet.swift
//  BakePlannerCore
//
//  Whether a dish or one of its components is vegan, vegetarian or
//  neither — read from the ingredient names, in German, English and
//  French, so nothing has to be stored. Shared by CookPlanner on iPhone and
//  Android; titles and symbols stay with the apps.
//

import Foundation

public enum KitchenDiet: String, CaseIterable, Codable, Identifiable, Sendable {
    /// Nothing from animals.
    case vegan
    /// No meat and no fish, but milk, eggs or honey.
    case vegetarian
    /// Meat or fish.
    case omnivore

    public var id: Self { self }

    /// Whether food of this diet suits someone asking for `wanted`: a vegan
    /// dish is vegetarian too, and everything suits an omnivore.
    public func satisfies(_ wanted: KitchenDiet) -> Bool {
        switch wanted {
        case .vegan: return self == .vegan
        case .vegetarian: return self != .omnivore
        case .omnivore: return true
        }
    }

    /// The diet of a list of ingredients: the strictest one rules. Nil
    /// without any ingredient, since an empty list says nothing — a dish
    /// typed in without ingredients is not vegan just because of that.
    public static func diet(of ingredients: [KitchenIngredient]) -> KitchenDiet? {
        diet(ofNames: ingredients.map(\.name))
    }

    public static func diet(ofNames names: [String]) -> KitchenDiet? {
        let named = names.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !named.isEmpty else { return nil }
        let diets = named.map(classify)
        if diets.contains(.omnivore) { return .omnivore }
        if diets.contains(.vegetarian) { return .vegetarian }
        return .vegan
    }

    /// The diet of one ingredient by its name. Whatever is not recognised as
    /// meat, fish or an animal product counts as plant-based.
    public static func classify(_ name: String) -> KitchenDiet {
        let key = IngredientNameNormalizer.foldedName(name)
        guard !key.isEmpty else { return .vegan }
        // "Vegane Butter", "veggie burger", "Hackfleisch (vegetarisch)".
        if plantMarkers.contains(where: { key.contains($0) }) { return .vegan }
        if meat.matches(key) { return .omnivore }
        if animalProducts.matches(key) { return .vegetarian }
        return .vegan
    }

    // MARK: - Rules

    /// Patterns on the folded, lower-cased name (umlauts stripped: "Hähnchen"
    /// is "hahnchen"). Plain words match anywhere; `\b` marks a word start or
    /// end where the word is also part of something else ("Ei" in "Weizen").
    private struct Rule {
        let patterns: [String]
        /// Names with one of these are not this kind after all.
        let exceptions: [String]

        func matches(_ key: String) -> Bool {
            guard patterns.contains(where: { Self.matches(key, $0) }) else { return false }
            return !exceptions.contains { key.contains($0) }
        }

        private static func matches(_ key: String, _ pattern: String) -> Bool {
            if pattern.contains("\\") {
                return key.range(of: pattern, options: [.regularExpression]) != nil
            }
            return key.contains(pattern)
        }
    }

    private static let plantMarkers = ["vegan", "vegetar", "veggie", "pflanzlich", "plant-based", "plant based", "vegetal"]

    private static let meat = Rule(
        patterns: [
            // German
            "fleisch", "rinder", #"\brind\b"#, "rindfleisch", "schwein", "kalb", "lamm", "hammel", "wildschwein", #"\bwild\b"#,
            #"\breh"#, "hirsch", "hahnchen", "huhn", "hendl", "gefluegel", "geflugel", "pute", "truthahn", #"\bente\b"#, "enten",
            #"\bgans\b"#, "ganse", "speck", "schinken", "hackfleisch", #"\bhack\b"#, "wurst", "salami", "chorizo", "prosciutto",
            "pancetta", "guanciale", "mortadella", "leber", "steak", "schnitzel", "kotelett", "gulasch", "frikadelle", "bratwurst",
            "fisch", "lachs", "forelle", "kabeljau", "dorsch", "zander", "hering", "makrele", "sardine", "sardelle", "anchovis",
            "garnele", "scampi", "krabbe", "hummer", "muschel", "tintenfisch", "calamar", "oktopus", "krake", "gelatine",
            "worcester", "bruhe", "fond",
            // English
            "meat", "beef", "pork", "veal", "lamb", #"\bmutton"#, "venison", "chicken", "turkey", #"\bduck"#, "goose", "bacon",
            #"\bham\b"#, "sausage", "mince", "fish", "salmon", "tuna", "trout", #"\bcod\b"#, "haddock", "shrimp", "prawn",
            "anchov", "mussel", "squid", "octopus", "lobster", "crab", "gelatin", "stock", "broth",
            // French
            "viande", "boeuf", "bœuf", "porc", "veau", "agneau", "poulet", "volaille", "dinde", "canard", "lardon", "jambon",
            "saucisse", "poisson", "saumon", #"\bthon\b"#, "truite", "cabillaud", "crevette", "moule", "calmar", "anchois",
            "bouillon"
        ],
        exceptions: [
            "fleischtomate", "gemusebruhe", "gemuesebruehe", "gemusefond", "pilzfond", "pilzbruhe", "vegetable stock",
            "vegetable broth", "veggie stock", "bouillon de legumes", "bouillon legumes", "porcini", "lambrusco",
            "lettuce", "huhnerei", "fondant", "fondue", "kohlsteak", "cauliflower steak", "tofu", "seitan", "tempeh",
            "nudel", "pasta"
        ]
    )

    private static let animalProducts = Rule(
        patterns: [
            // German
            "milch", "sahne", "rahm", "schmand", "creme fraiche", "butter", "ghee", "kase", "quark", "joghurt", "jogurt",
            "parmesan", "mozzarella", "ricotta", "mascarpone", "feta", "gouda", "emmentaler", "pecorino", "grana padano",
            "burrata", "halloumi", "molke", #"\bei\b"#, "eier", "huhnerei", "eigelb", "eiweis", "eiweiß", "eidotter", "honig",
            // English
            "milk", "cream", "cheese", "yogurt", "yoghurt", #"\begg"#, "honey", "whey",
            // French
            #"\blait\b"#, "creme", "beurre", "fromage", "yaourt", "oeuf", "œuf", #"\bmiel\b"#
        ],
        exceptions: [
            "kokos", "coconut", "coco", "hafermilch", "haferdrink", "hafersahne", "oat milk", "oat cream", "avoine",
            "mandelmilch", "mandeldrink", "almond milk", "amande", "soja", "soy", "reismilch", "reisdrink", "rice milk",
            "erdnuss", "peanut", "cacahuete", "kakaobutter", "cocoa butter", "nussbutter", "cream of tartar",
            "creme de marron", "eierschwammerl", "eggplant", "butternut"
        ]
    )
}
