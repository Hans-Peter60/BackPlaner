//
//  KitchenNutrition.swift
//  BakePlannerCore
//
//  An estimate of a CookPlanner dish's energy and macronutrients from its
//  ingredients: each one is matched by name to a food of KitchenFoodTable,
//  its amount turned into grams, and the food's values per 100 g added up.
//
//  Matching: the name is folded (case, accents, "ß"), split into words
//  and looked up whole, then as every shorter run of its words (longest
//  first, so "crème fraîche" wins over "crème", "Hähnchenbrust mit Haut"
//  finds "Hähnchenbrust"), then by the end of a compound word
//  ("Rapsöl" → "Öl", "Wildlachs" → "Lachs"). Plural endings are tried off.
//  What the cook assigned by hand for a name comes first; an assignment
//  may also say "not counted" (oil for deep-frying, a marinade poured off).
//
//  Amounts: grams and kilograms as they are; millilitres, litres, spoons
//  and cups by volume times the food's density; counted units (pieces,
//  cloves, bunches, cans …) by the food's own weight for that unit, or a
//  typical one. "Groß" and "klein" in the name or unit change a piece's
//  weight. An ingredient without an amount ("Salz", "Öl zum Braten") is not
//  counted, and the estimate says so.
//

import Foundation

/// Energy and macronutrients: per 100 g in the table, totals in an estimate.
public struct NutritionValues: Equatable, Sendable {
    public var kcal: Double
    public var protein: Double
    public var fat: Double
    public var carbohydrates: Double

    public init(kcal: Double, protein: Double, fat: Double, carbohydrates: Double) {
        self.kcal = kcal
        self.protein = protein
        self.fat = fat
        self.carbohydrates = carbohydrates
    }

    public static let zero = NutritionValues(kcal: 0, protein: 0, fat: 0, carbohydrates: 0)

    public static func + (lhs: NutritionValues, rhs: NutritionValues) -> NutritionValues {
        NutritionValues(kcal: lhs.kcal + rhs.kcal, protein: lhs.protein + rhs.protein,
                        fat: lhs.fat + rhs.fat, carbohydrates: lhs.carbohydrates + rhs.carbohydrates)
    }

    public func scaled(by factor: Double) -> NutritionValues {
        NutritionValues(kcal: kcal * factor, protein: protein * factor, fat: fat * factor,
                        carbohydrates: carbohydrates * factor)
    }

    /// The kcal as shown: to 10 from 100 on, to 5 below — an estimate
    /// should not look more exact than it is.
    public var roundedKcal: Int {
        let step = kcal >= 100 ? 10.0 : 5.0
        return Int((kcal / step).rounded() * step)
    }

    /// Grams as shown: whole grams from 10 on, halves below.
    public static func roundedGrams(_ grams: Double) -> Double {
        grams >= 10 ? grams.rounded() : (grams * 2).rounded() / 2
    }
}

public enum KitchenNutrition {

    /// The assignment that leaves an ingredient out of the estimate.
    public static let notCountedID = "-"

    public enum Status: Equatable, Sendable {
        /// Matched, in grams, added.
        case counted
        /// Left out on purpose by the cook's assignment.
        case notCounted
        /// No amount in the recipe ("Salz", "Öl zum Braten").
        case noAmount
        /// No food in the table for the name.
        case unknownFood
        /// The food is known, the unit cannot be turned into grams.
        case unknownUnit
    }

    /// One ingredient in the estimate.
    public struct Line: Identifiable, Equatable, Sendable {
        public let ingredient: KitchenIngredient
        /// The key the cook's assignment for this name is stored under.
        public let key: String
        public let food: KitchenFood?
        /// The food was assigned by the cook, not matched.
        public let isAssigned: Bool
        public let grams: Double?
        public let values: NutritionValues
        public let status: Status
        /// Oil for deep-frying: only `fryingShare` of it is counted.
        public var isFryingFat = false

        public var id: String { ingredient.id }
        /// Still wants the cook's help: no food, or no grams.
        public var isUnresolved: Bool { status == .unknownFood || status == .unknownUnit }
    }

    public struct Estimate: Equatable, Sendable {
        public let lines: [Line]
        public let total: NutritionValues
        /// The recipe's servings, when it says.
        public let servings: Int?

        public var perServing: NutritionValues? {
            guard let servings, servings > 0 else { return nil }
            return total.scaled(by: 1 / Double(servings))
        }
        /// Ingredients with an amount: what the estimate is about.
        public var measuredCount: Int { lines.filter { $0.status != .noAmount }.count }
        /// Of those, the ones in the sum (left out on purpose included).
        public var countedCount: Int { lines.filter { $0.status == .counted || $0.status == .notCounted }.count }
        public var unresolved: [Line] { lines.filter(\.isUnresolved) }
        public var withoutAmount: [Line] { lines.filter { $0.status == .noAmount } }
        /// Their names, each once ("Salz" for three components).
        public var withoutAmountNames: [String] {
            var seen = Set<String>()
            return withoutAmount.map(\.ingredient.name).filter { seen.insert(key($0)).inserted }
        }
        /// Something to show: at least one ingredient counted with energy.
        public var hasValue: Bool { total.kcal > 0 }
    }

    /// The estimate for `dish` as it stands (scale it first for other
    /// portions); `assignments` maps a name key to a food id or `notCountedID`.
    public static func estimate(_ dish: KitchenDish, assignments: [String: String] = [:]) -> Estimate {
        let lines = dish.ingredients.map { line(for: $0, assignments: assignments) }
        let total = lines.reduce(NutritionValues.zero) { $0 + $1.values }
        return Estimate(lines: lines, total: total, servings: dish.servings)
    }

    public static func line(for ingredient: KitchenIngredient, assignments: [String: String] = [:]) -> Line {
        let key = key(ingredient.name)
        let assignedID = assignments[key]
        if assignedID == notCountedID {
            return Line(ingredient: ingredient, key: key, food: nil, isAssigned: true, grams: nil,
                        values: .zero, status: .notCounted)
        }
        let assigned = assignedID.flatMap(KitchenFoodTable.food(id:))
        let food = assigned ?? self.food(matching: ingredient.name)
        guard let amount = ingredient.amount, amount > 0 else {
            return Line(ingredient: ingredient, key: key, food: food, isAssigned: assigned != nil, grams: nil,
                        values: .zero, status: .noAmount)
        }
        guard let food else {
            return Line(ingredient: ingredient, key: key, food: nil, isAssigned: false, grams: nil,
                        values: .zero, status: .unknownFood)
        }
        let sizeWords = tokens(ingredient.name + " " + ingredient.unit + " " + ingredient.note)
        guard let grams = grams(amount: amount, unit: ingredient.unit, food: food, sizeWords: sizeWords) else {
            // Salt or water in any unit is nothing; no grams needed.
            let status: Status = food.per100g.kcal == 0 ? .counted : .unknownUnit
            return Line(ingredient: ingredient, key: key, food: food, isAssigned: assigned != nil, grams: nil,
                        values: .zero, status: status)
        }
        // Fat for deep-frying stays mostly in the pan; what the food takes
        // up is about a tenth.
        let frying = isFryingFat(food: food, ingredient: ingredient)
        let counted = frying ? grams * fryingShare : grams
        var line = Line(ingredient: ingredient, key: key, food: food, isAssigned: assigned != nil, grams: grams,
                        values: food.per100g.scaled(by: counted / 100), status: .counted)
        line.isFryingFat = frying
        return line
    }

    /// The share of deep-frying fat that is counted.
    public static let fryingShare = 0.1

    private static let fryingWords = ["frittier", "ausback", "fritteuse", "deep fry", "deep frying", "deep-fry",
                                      "for frying", "friture", "frire", "frit "]

    static func isFryingFat(food: KitchenFood, ingredient: KitchenIngredient) -> Bool {
        guard ["oil", "lard", "ghee"].contains(food.id) else { return false }
        let text = folded(ingredient.name + " " + ingredient.note + " ")
        return fryingWords.contains { text.contains($0) }
    }

    // MARK: - Names

    /// Lowercased, without accents, "ß" as "ss", "œ" as "oe".
    static func folded(_ text: String) -> String {
        text.lowercased()
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "æ", with: "ae")
            .folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    }

    /// The words of `text`, folded; anything that is not a letter or digit
    /// separates them.
    static func tokens(_ text: String) -> [String] {
        folded(text).split { !($0.isLetter || $0.isNumber) }.map(String.init)
    }

    /// The key a name's assignment is stored under: its folded words,
    /// without what only describes the temperature or an option.
    public static func key(_ name: String) -> String {
        tokens(IngredientNameNormalizer.displayName(name)).joined(separator: " ")
    }

    /// Every name of the table by its key; the first food to use a name keeps it.
    private static let index: [String: String] = {
        var result = [String: String]()
        for food in KitchenFoodTable.foods {
            for name in food.allNames {
                let key = tokens(name).joined(separator: " ")
                if !key.isEmpty, result[key] == nil { result[key] = food.id }
            }
        }
        return result
    }()

    /// One-word names that may end a compound ("Rapsöl" → "öl"), longest
    /// first. Two letters only for "öl": "ei" would find "Brei".
    private static let compoundEnds: [(key: String, id: String)] = index
        .filter { !$0.key.contains(" ") && ($0.key.count >= 3 || $0.key == "ol") }
        .map { (key: $0.key, id: $0.value) }
        .sorted { $0.key.count != $1.key.count ? $0.key.count > $1.key.count : $0.key < $1.key }

    /// The word, then without a plural ending.
    private static func variants(_ phrase: String) -> [String] {
        var result = [phrase]
        for ending in ["en", "es", "n", "s", "e", "x"] where phrase.hasSuffix(ending) && phrase.count - ending.count >= 3 {
            result.append(String(phrase.dropLast(ending.count)))
        }
        return result
    }

    /// The food a recipe's name stands for, nil when none is known.
    public static func food(matching name: String) -> KitchenFood? {
        let words = tokens(IngredientNameNormalizer.displayName(name))
        guard !words.isEmpty else { return nil }
        // Whole runs of words, longest first, leftmost first.
        for length in stride(from: words.count, through: 1, by: -1) {
            for start in 0...(words.count - length) {
                let phrase = words[start..<(start + length)].joined(separator: " ")
                for variant in variants(phrase) {
                    if let id = index[variant] { return KitchenFoodTable.food(id: id) }
                }
            }
        }
        // The end of a compound word: the longest known one wins.
        var best: (length: Int, id: String)?
        for word in words {
            for variant in variants(word) {
                if let end = compoundEnds.first(where: { $0.key.count < variant.count && variant.hasSuffix($0.key) }),
                   end.key.count > (best?.length ?? 0) {
                    best = (end.key.count, end.id)
                }
            }
        }
        return best.flatMap { KitchenFoodTable.food(id: $0.id) }
    }

    // MARK: - Units

    /// What a unit measures.
    enum UnitKind: Equatable {
        case grams(Double)
        case milliliters(Double)
        /// A counted unit by its canonical key ("stück", "bund").
        case counted(String)
    }

    private static let unitKinds: [String: UnitKind] = {
        var result = [String: UnitKind]()
        func add(_ kind: UnitKind, _ names: String) {
            for name in names.split(separator: ",") { result[String(name)] = kind }
        }
        add(.grams(1), "g,gr,gramm,gram,grams,gramme,grammes")
        add(.grams(1000), "kg,kilo,kilogramm,kilogram,kilos")
        add(.grams(0.001), "mg")
        add(.grams(28.35), "oz,ounce,ounces")
        add(.grams(453.6), "lb,lbs,pound,pounds")
        add(.grams(500), "pfund")
        add(.grams(0.5), "msp,messerspitze,messerspitzen")
        add(.grams(0.4), "prise,prisen,pinch,pinches,pincee,pincees")
        add(.milliliters(1), "ml,milliliter,millilitre,millilitres,milliliters")
        add(.milliliters(10), "cl")
        add(.milliliters(100), "dl")
        add(.milliliters(1000), "l,liter,litre,litres,liters,ltr")
        add(.milliliters(15), "el,essl,essloffel,tbsp,tbs,tablespoon,tablespoons,cs,cas,c a s,cuillere a soupe,cuilleres a soupe,cuil a soupe")
        add(.milliliters(5), "tl,teel,teeloffel,tsp,teaspoon,teaspoons,cc,cac,c a c,cuillere a cafe,cuilleres a cafe,cuil a cafe")
        add(.milliliters(240), "tasse,tassen,cup,cups")
        add(.milliliters(29.6), "fl oz")
        add(.milliliters(10), "schuss,spritzer,dash,splash,trait,filet")
        add(.milliliters(0.05), "tropfen,tr,drop,drops,goutte,gouttes")
        add(.counted("stück"), "stuck,stk,st,piece,pieces,pc,pcs,ganze,ganzer,ganzes")
        add(.counted("zehe"), "zehe,zehen,clove,cloves,gousse,gousses")
        add(.counted("bund"), "bund,bunde,bunch,bunches,botte,bottes,bouquet")
        add(.counted("zweig"), "zweig,zweige,zweiglein,sprig,sprigs,brin,brins,stiel,stiele,stangel")
        add(.counted("blatt"), "blatt,blatter,leaf,leaves,feuille,feuilles")
        add(.counted("scheibe"), "scheibe,scheiben,slice,slices,tranche,tranches")
        add(.counted("dose"), "dose,dosen,can,cans,tin,tins,boite,boites,konserve")
        add(.counted("glas"), "glas,glaser,jar,jars,bocal,bocaux,verre")
        add(.counted("becher"), "becher,pot,pots,tub,tubs")
        add(.counted("packung"), "pck,pckg,pkg,pkt,pk,packung,packungen,packchen,pack,packs,package,packages,paquet,paquets,sachet,sachets,tute,tuten,beutel")
        add(.counted("würfel"), "wurfel,cube,cubes")
        add(.counted("stange"), "stange,stangen,stalk,stalks,stick,sticks,branche,branches,baton,batons")
        add(.counted("knolle"), "knolle,knollen,bulb,bulbs,tete,tetes")
        add(.counted("kopf"), "kopf,kopfe,head,heads")
        add(.counted("kugel"), "kugel,kugeln,ball,balls,boule,boules")
        add(.counted("tube"), "tube,tuben")
        add(.counted("rolle"), "rolle,rollen,roll,rolls,rouleau,rouleaux")
        add(.counted("handvoll"), "handvoll,handful,handfuls,poignee,poignees")
        add(.counted("flasche"), "flasche,flaschen,bottle,bottles,bouteille,bouteilles")
        add(.counted("schale"), "schale,schalen,punnet,barquette,barquettes")
        add(.counted("tafel"), "tafel,tafeln,bar,bars,tablette,tablettes")
        add(.counted("topf"), "topf,topfe")
        return result
    }()

    /// Typical grams of a counted unit when the food names none.
    private static let typicalGrams: [String: Double] = [
        "zehe": 4, "bund": 30, "zweig": 1, "blatt": 0.5, "scheibe": 25, "dose": 400, "glas": 350,
        "becher": 200, "handvoll": 30, "kugel": 125, "flasche": 700, "schale": 250, "tafel": 100, "topf": 30,
    ]

    /// Words that make a piece bigger or smaller, and by how much.
    private static let sizeFactors: [String: Double] = [
        "gross": 1.4, "grosse": 1.4, "grosser": 1.4, "grosses": 1.4, "large": 1.4, "big": 1.4, "gros": 1.4, "grande": 1.4,
        "klein": 0.65, "kleine": 0.65, "kleiner": 0.65, "kleines": 0.65, "small": 0.65, "petit": 0.65, "petite": 0.65,
        "petits": 0.65, "petites": 0.65,
    ]

    /// The unit's kind, size words ("große Dose") set aside.
    static func unitKind(_ unit: String) -> UnitKind? {
        let words = tokens(unit).filter { sizeFactors[$0] == nil && $0 != "mittelgross" && $0 != "medium" }
        let joined = words.joined(separator: " ")
        if joined.isEmpty { return .counted("stück") }
        if let kind = unitKinds[joined] { return kind }
        // "EL gehäuft", "TL gestrichen": the spoon counts.
        if let first = words.first, let kind = unitKinds[first] { return kind }
        return nil
    }

    /// `amount` of `unit` of `food` in grams, nil when the unit cannot be
    /// weighed for it.
    public static func grams(amount: Double, unit: String, food: KitchenFood) -> Double? {
        grams(amount: amount, unit: unit, food: food, sizeWords: tokens(unit))
    }

    static func grams(amount: Double, unit: String, food: KitchenFood, sizeWords: [String]) -> Double? {
        switch unitKind(unit) {
        case .grams(let factor):
            return amount * factor
        case .milliliters(let factor):
            return amount * factor * food.density
        case .counted(let key):
            var weight = food.unitGrams[key] ?? typicalGrams[key]
            // A clove, stalk, bulb or head of something without its own
            // weight for it is taken as a piece of it.
            if weight == nil, ["zehe", "stange", "knolle", "kopf"].contains(key) { weight = food.unitGrams["stück"] }
            guard let weight else { return nil }
            let size = sizeWords.compactMap { sizeFactors[$0] }.first ?? 1
            return amount * weight * size
        case nil:
            return nil
        }
    }
}

/// The cook's own matches, name key → food id (or `KitchenNutrition.notCountedID`),
/// as one JSON text for the settings.
public enum KitchenNutritionAssignments {
    public static func decode(_ text: String?) -> [String: String] {
        guard let data = text?.data(using: .utf8),
              let map = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return map
    }

    public static func encode(_ map: [String: String]) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(map) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }
}
