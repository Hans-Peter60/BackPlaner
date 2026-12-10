//
//  IngredientMentions.swift
//  BakePlannerCore
//
//  Which ingredients a step names in its text. A recipe with a single
//  component used to show its whole list at the first working step only,
//  so "Nacheinander die Eier, den Käse und die Sahne unterrühren" showed
//  nothing although it is where those are weighed out.
//

import Foundation

public enum IngredientMentions {

    /// Whether `text` names the ingredient `name`: "Eier" names "Ei(er)",
    /// "Käse" names "Käse, (Greyerzer oder Bergkäse), gewürfelt", "Mehl"
    /// names "Weizenmehl 550" and "Meersalz" names "Salz". Words such as
    /// "oder", "fein" or "gewürfelt" in the ingredient's name count for
    /// nothing.
    public static func mentions(_ name: String, in text: String) -> Bool {
        let words = Set(words(in: text))
        return keywords(of: name).contains { keyword in
            words.contains { matches(word: $0, keyword: keyword) }
        }
    }

    /// The ingredients (by index into `ingredientNames`) that belong to
    /// `step` of a recipe with a single component.
    ///
    /// Each ingredient goes to the first working step that names it; the
    /// ones no step names stay at the first working step, where the dough is
    /// mixed. Nil when the first working step names none of them — "Alle
    /// Zutaten verkneten" — so a later "mit Mehl bestäuben" does not pull
    /// the flour away from the mixing; then the whole list stays at the
    /// first working step as before.
    public static func ingredientIndices(forStep step: Double,
                                         steps: [(step: Double, instruction: String)],
                                         ingredientNames: [String]) -> [Int]? {
        let working = steps
            .sorted { $0.step < $1.step }
            .filter {
                !BakePlanValidator.isPreheatInstruction($0.instruction)
                    && !BakePlanValidator.isBakingStartInstruction($0.instruction)
            }
        guard let first = working.first else { return nil }

        let firstNames = ingredientNames.indices.filter { mentions(ingredientNames[$0], in: first.instruction) }
        guard !firstNames.isEmpty else { return nil }

        return ingredientNames.indices.filter { index in
            let home = working.first { mentions(ingredientNames[index], in: $0.instruction) } ?? first
            return home.step == step
        }
    }

    // MARK: Words

    /// Words that describe an ingredient rather than name it, folded.
    private static let fillerWords: Set<String> = [
        "oder", "und", "mit", "ohne", "fur", "zum", "zur", "nach", "etwa", "ca", "etwas",
        "fein", "grob", "frisch", "frische", "frischer", "gewurfelt", "gehackt", "gemahlen",
        "gerieben", "geschmolzen", "kalt", "kaltes", "warm", "warmes", "lauwarm", "lauwarmes",
        "zimmerwarm", "weich", "weiche", "flussig", "gross", "grosse", "klein", "kleine",
        "bedarf", "belieben", "geschalt", "gesiebt",
        "and", "or", "with", "fresh", "chopped", "diced", "ground", "grated", "melted",
        "cold", "warm", "soft", "softened", "large", "small", "taste",
        "et", "ou", "avec", "frais", "fraiche", "hache", "rape", "fondu", "froid", "tiede",
        "de", "du", "des", "la", "le", "les"
    ]

    /// Endings a word may add to the name it stands for: "Eier", "Zwiebeln",
    /// "Nüsse", "eggs", "noix".
    private static let endings = ["e", "en", "er", "n", "s", "es", "x"]

    /// The text's words, folded: "Käse" → "kase".
    static func words(in text: String) -> [String] {
        fold(text)
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
    }

    /// The words that name the ingredient: the part before the first comma,
    /// without what stands in brackets, filler words dropped. A bracketed
    /// ending glued to the word counts as its plural: "Ei(er)" gives "ei" and
    /// "eier".
    static func keywords(of name: String) -> [String] {
        let head = name.split(separator: ",", maxSplits: 1).first.map(String.init) ?? name
        var plurals: [String] = []
        var stripped = ""
        var depth = 0
        var bracket = ""
        var lastWord = ""
        for character in head {
            switch character {
            case "(":
                if depth == 0 { bracket = "" }
                depth += 1
            case ")":
                depth = max(0, depth - 1)
                if depth == 0, !lastWord.isEmpty, bracket.count <= 3, bracket.allSatisfy(\.isLetter) {
                    plurals.append(lastWord + bracket)
                }
            default:
                if depth > 0 {
                    bracket.append(character)
                } else {
                    stripped.append(character)
                    lastWord = character.isLetter ? lastWord + String(character) : ""
                }
            }
        }

        let candidates = (words(in: stripped) + plurals.flatMap { words(in: $0) })
            .filter { !fillerWords.contains($0) }
        let long = candidates.filter { $0.count >= 3 }
        // A short name such as "Ei" or "Öl" is the ingredient itself; in a
        // longer name a two-letter word is noise.
        let short = candidates.filter { $0.count == 2 }
        return long.count <= 1 ? long + short : long
    }

    /// Whether a word of the step stands for the keyword: the same word,
    /// the word with a plural ending, or one of the two ending in the other
    /// ("Meersalz" for "Salz", "Mehl" for "Weizenmehl").
    static func matches(word: String, keyword: String) -> Bool {
        if word == keyword { return true }
        // "Ei" takes only "Eier": with the other endings it would be "ein".
        if keyword.count < 3 { return word == keyword + "er" }
        if word.hasPrefix(keyword) {
            let ending = String(word.dropFirst(keyword.count))
            if endings.contains(ending) { return true }
        }
        if keyword.count >= 4, word.hasSuffix(keyword) { return true }
        if word.count >= 4, keyword.hasSuffix(word) { return true }
        return false
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .replacingOccurrences(of: "ß", with: "ss")
    }
}
