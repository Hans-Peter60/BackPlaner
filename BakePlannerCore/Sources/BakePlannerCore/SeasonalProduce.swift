//
//  SeasonalProduce.swift
//  BakePlannerCore
//
//  When vegetables and fruit grown in Germany are in season — fresh from
//  the field or from the store — so CookPlanner can say whether a dish or
//  a component suits the month. Names in German, English and French.
//  Staples kept all year (onions, potatoes, carrots …) say nothing about
//  the season and are left neutral; produce not in the table (lemons,
//  bananas, ginger) likewise.
//

import Foundation

public enum SeasonalProduce {

    public struct Entry: Equatable, Sendable {
        /// A stable German name, for tests and logs.
        public let key: String
        /// The months, 1…12, it is in season; empty for a staple.
        public let months: Set<Int>
        let patterns: [String]
        let exceptions: [String]

        /// Kept all year, so it neither makes a dish seasonal nor keeps it
        /// from being so.
        public var isStaple: Bool { months.isEmpty }

        init(_ key: String, _ months: [Int], _ patterns: [String], except exceptions: [String] = []) {
            self.key = key
            self.months = Set(months)
            self.patterns = patterns
            self.exceptions = exceptions
        }

        func matches(_ name: String) -> Bool {
            guard patterns.contains(where: { pattern in
                pattern.contains("\\")
                    ? name.range(of: pattern, options: [.regularExpression]) != nil
                    : name.contains(pattern)
            }) else { return false }
            return !exceptions.contains { name.contains($0) }
        }
    }

    /// What a set of ingredients says about a month.
    public enum Verdict: Equatable, Sendable {
        /// At least one vegetable or fruit in season, none out of it.
        case seasonal
        /// At least one vegetable or fruit out of season.
        case outOfSeason
        /// No vegetable or fruit the table knows, or only staples.
        case neutral
    }

    /// The entry an ingredient name belongs to; the first match wins, so the
    /// specific entries come first ("Bärlauch" before "Lauch", "Kirschtomate"
    /// before "Kirsche", "pomme de terre" before "pomme").
    public static func entry(for name: String) -> Entry? {
        let key = IngredientNameNormalizer.foldedName(name)
        guard !key.isEmpty else { return nil }
        return entries.first { $0.matches(key) }
    }

    /// Whether the ingredient is in season in `month`; nil for staples and
    /// for anything the table does not know.
    public static func isInSeason(_ name: String, month: Int) -> Bool? {
        guard let entry = entry(for: name), !entry.isStaple else { return nil }
        return entry.months.contains(month)
    }

    public static func verdict(_ names: [String], month: Int) -> Verdict {
        let known = names.compactMap { isInSeason($0, month: month) }
        if known.contains(false) { return .outOfSeason }
        return known.isEmpty ? .neutral : .seasonal
    }

    public static func isSeasonal(_ ingredients: [KitchenIngredient], month: Int) -> Bool {
        verdict(ingredients.map(\.name), month: month) == .seasonal
    }

    /// The month of `date` in the user's calendar.
    public static func month(of date: Date = Date(), calendar: Calendar = .current) -> Int {
        calendar.component(.month, from: date)
    }

    private static let all = Array(1...12)
    private static let winter = [10, 11, 12, 1, 2, 3]

    /// Months after the regional calendars of the Bundeszentrum für
    /// Ernährung and the consumer centres, field and store together.
    public static let entries: [Entry] = [
        // Specific names first.
        Entry("Bärlauch", [3, 4, 5], ["barlauch", "wild garlic", "ail des ours"]),
        Entry("Frühlingszwiebel", [4, 5, 6, 7, 8, 9, 10],
              ["fruhlingszwiebel", "lauchzwiebel", "spring onion", "scallion", "green onion", "oignon nouveau", "cebette"]),
        Entry("Süßkartoffel", [], ["sußkartoffel", "susskartoffel", "sweet potato", "patate douce"]),
        Entry("Kartoffel", [], ["kartoffel", "potato", "pomme de terre", "pommes de terre"]),
        Entry("Tomate", [7, 8, 9, 10], ["tomate", "tomato"], except: ["mark", "paste", "concentre", "getrocknet", "dried", "sechee", "ketchup"]),
        Entry("Spargel", [4, 5, 6], ["spargel", "asparagus", "asperge"]),
        Entry("Rhabarber", [4, 5, 6], ["rhabarber", "rhubarb", "rhubarbe"]),
        Entry("Erdbeere", [5, 6, 7, 8], ["erdbeer", "strawberr", "fraise"], except: ["marmelade", "konfitüre", "konfiture", "jam", "confiture"]),
        Entry("Kirsche", [6, 7, 8], ["kirsch", "cherr", "cerise"], except: ["kirschwasser", "getrocknet", "dried", "marmelade", "jam", "confiture"]),
        Entry("Johannisbeere", [6, 7, 8], ["johannisbeer", "redcurrant", "blackcurrant", "red currant", "black currant", "groseille", "cassis"]),
        Entry("Stachelbeere", [6, 7, 8], ["stachelbeer", "gooseberr"]),
        Entry("Himbeere", [6, 7, 8, 9], ["himbeer", "raspberr", "framboise"], except: ["marmelade", "jam", "confiture"]),
        Entry("Heidelbeere", [7, 8, 9], ["heidelbeer", "blaubeer", "blueberr", "myrtille"]),
        Entry("Brombeere", [7, 8, 9, 10], ["brombeer", "blackberr", #"\bmures?\b"#]),
        Entry("Aprikose", [7, 8], ["aprikos", "marille", "apricot", "abricot"], except: ["getrocknet", "dried", "sec", "marmelade", "jam", "confiture"]),
        Entry("Pfirsich", [7, 8, 9], ["pfirsich", "nektarine", "peach", "nectarine", #"\bpeches?\b"#, "brugnon"]),
        Entry("Mirabelle", [8, 9], ["mirabell"]),
        Entry("Pflaume", [7, 8, 9, 10], ["pflaum", "zwetsch", "zwetschg", #"\bplums?\b"#, #"\bprunes?\b"#],
              except: ["getrocknet", "trocken", "dried", "pruneau", "mus"]),
        Entry("Holunder", [6, 7, 8, 9], ["holunder", "elderberr", "elderflower", "sureau"]),
        Entry("Weintraube", [8, 9, 10], ["weintraub", #"\btrauben\b"#, "grape", #"\braisins? frais\b"#], except: ["saft", "juice", "jus", "grapefruit"]),
        Entry("Quitte", [9, 10, 11], ["quitte", "quince", "coing"]),
        Entry("Birne", [8, 9, 10, 11, 12, 1, 2], ["birne", #"\bpears?\b"#, "poire"]),
        Entry("Apfel", [8, 9, 10, 11, 12, 1, 2, 3, 4, 5], ["apfel", "apple", "pomme"],
              except: ["essig", "vinegar", "vinaigre", "saft", "juice", "jus", "wein", "cidre", "cider"]),
        Entry("Gurke", [6, 7, 8, 9], ["gurke", "cucumber", "concombre"],
              except: ["gewurzgurke", "essiggurke", "salzgurke", "pickle", "cornichon"]),
        Entry("Zucchini", [6, 7, 8, 9], ["zucchini", "zucchetti", "courgette"]),
        Entry("Paprika", [7, 8, 9, 10], ["paprika", "bell pepper", "poivron"],
              except: ["pulver", "powder", "gewurz", "edelsus", "edelsuß", "rosenscharf", "geraucht", "smoked", "paste"]),
        Entry("Aubergine", [7, 8, 9], ["aubergine", "eggplant"]),
        Entry("Zuckermais", [8, 9, 10], ["zuckermais", "maiskolben", "sweetcorn", "sweet corn", "corn on the cob", #"\bmais\b"#],
              except: ["mehl", "griess", "grieß", "starke", "polenta", "flour", "farine", "dose", "tin"]),
        Entry("Grüne Bohnen", [7, 8, 9],
              ["grune bohnen", "brechbohnen", "buschbohnen", "stangenbohnen", "prinzessbohnen", "keniabohnen", "green beans",
               "runner beans", "haricots verts", "haricot vert"]),
        Entry("Erbsen", [6, 7, 8], ["erbse", "zuckerschote", "kaiserschote", #"\bpeas\b"#, "snow pea", "sugar snap", "petits pois", #"\bpois\b"#],
              except: ["kicher", "chick", "chiche", "getrocknet", "split", "casses"]),
        Entry("Kohlrabi", [5, 6, 7, 8, 9, 10], ["kohlrabi", "chou-rave", "chou rave"]),
        Entry("Radieschen", [4, 5, 6, 7, 8, 9], ["radieschen", "radish", "radis"]),
        Entry("Blumenkohl", [6, 7, 8, 9, 10], ["blumenkohl", "karfiol", "cauliflower", "chou-fleur", "chou fleur"]),
        Entry("Brokkoli", [6, 7, 8, 9, 10], ["brokkoli", "broccoli", "brocoli"]),
        Entry("Spitzkohl", [5, 6, 7, 8, 9, 10], ["spitzkohl", "pointed cabbage", "chou pointu"]),
        Entry("Rosenkohl", [10, 11, 12, 1, 2], ["rosenkohl", "brussels sprout", "chou de bruxelles", "choux de bruxelles"]),
        Entry("Grünkohl", [11, 12, 1, 2], ["grunkohl", #"\bkale\b"#, "chou kale"]),
        Entry("Rotkohl", [8, 9, 10, 11, 12, 1, 2, 3], ["rotkohl", "blaukraut", "rotkraut", "red cabbage", "chou rouge"]),
        Entry("Weißkohl", [8, 9, 10, 11, 12, 1, 2, 3], ["weißkohl", "weisskohl", "weißkraut", "weisskraut", "white cabbage", "chou blanc"],
              except: ["sauerkraut"]),
        Entry("Wirsing", [6, 7, 8, 9, 10, 11, 12, 1, 2, 3], ["wirsing", "savoy", "chou frise", "chou de milan"]),
        Entry("Spinat", [3, 4, 5, 9, 10, 11], ["spinat", "spinach", "epinard"], except: ["tiefgekuhlt", "frozen", "surgele"]),
        Entry("Mangold", [6, 7, 8, 9, 10], ["mangold", "chard", "blette"], except: ["chardonnay"]),
        Entry("Feldsalat", winter, ["feldsalat", "rapunzel", "lamb's lettuce", "lambs lettuce", "corn salad", #"\bmache\b"#]),
        Entry("Kopfsalat", [5, 6, 7, 8, 9, 10],
              ["kopfsalat", "eisbergsalat", "romanasalat", "romana", "lollo", "pflucksalat", "salatherz", "lettuce", "laitue", "batavia"]),
        Entry("Rucola", [5, 6, 7, 8, 9, 10], ["rucola", "rauke", "arugula", "rocket", "roquette"]),
        Entry("Chicorée", winter, ["chicoree", "radicchio", "endivie", "endive"]),
        Entry("Fenchel", [6, 7, 8, 9, 10], ["fenchel", "fennel", "fenouil"],
              except: ["samen", "saat", "seed", "graine", "gemahlen", "ground", "tee", "tea"]),
        Entry("Kürbis", [8, 9, 10, 11, 12, 1, 2], ["kurbis", "pumpkin", "butternut", "hokkaido", "squash", "courge", "potiron", "potimarron"],
              except: ["kerne", "kernol", "seed", "graine", "pepita"]),
        Entry("Pastinake", winter, ["pastinake", "parsnip", "panais"]),
        Entry("Rote Bete", [7, 8, 9, 10, 11, 12, 1, 2, 3], ["rote bete", "rote beete", "rote rube", "beetroot", #"\bbeets?\b"#, "betterave"]),
        Entry("Schwarzwurzel", winter, ["schwarzwurzel", "salsify", "salsifis"]),
        Entry("Topinambur", winter, ["topinambur", "jerusalem artichoke", "topinambour"]),
        Entry("Steckrübe", winter, ["steckrube", "kohlrube", "swede", "rutabaga"]),
        Entry("Pfifferling", [6, 7, 8, 9, 10], ["pfifferling", "eierschwammerl", "chanterelle", "girolle"]),
        Entry("Steinpilz", [8, 9, 10], ["steinpilz", "porcini", #"\bcepes?\b"#], except: ["getrocknet", "dried", "seche"]),
        Entry("Lauch", [8, 9, 10, 11, 12, 1, 2, 3, 4], ["lauch", "porree", #"\bleeks?\b"#, "poireau"], except: ["schnittlauch", "chive", "ciboulette"]),
        // Kept all year: neutral.
        Entry("Zwiebel", [], ["zwiebel", "schalotte", "onion", "shallot", "oignon", "echalote"]),
        Entry("Knoblauch", [], ["knoblauch", "garlic", #"\bail\b"#]),
        Entry("Möhre", [], ["mohre", "mohren", "karotte", "rubli", "carrot", "carotte"]),
        Entry("Sellerie", [], ["sellerie", "celery", "celeri"]),
        Entry("Champignon", [], ["champignon", "mushroom"])
    ]
}
