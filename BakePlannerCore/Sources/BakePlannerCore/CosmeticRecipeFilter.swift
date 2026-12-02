//
//  CosmeticRecipeFilter.swift
//  BakePlannerCore
//
//  Finding a CarePlanner recipe: by words in its name, tags, notes or
//  source, and by what is in it — a raw material's name, synonym or INCI
//  name, so "Jojoba" finds every recipe with jojoba oil, alternatives and
//  preservations included. Narrowed by favourites, product type and tag.
//

import Foundation

public struct CosmeticRecipeFilter: Equatable, Sendable {
    public var query: String
    public var favoritesOnly: Bool
    public var productType: CosmeticProductType?
    public var tag: String?

    public init(query: String = "", favoritesOnly: Bool = false, productType: CosmeticProductType? = nil, tag: String? = nil) {
        self.query = query
        self.favoritesOnly = favoritesOnly
        self.productType = productType
        self.tag = tag
    }

    public var isActive: Bool {
        !query.trimmingCharacters(in: .whitespaces).isEmpty || favoritesOnly || productType != nil || tag != nil
    }

    /// The recipes that pass, in the order given. What an intermediate
    /// holds counts for the recipes using it: "Mandel" finds the cream
    /// whose fat phase has almond oil.
    public func apply(to recipes: [CosmeticRecipe], materials: [String: CosmeticMaterial]) -> [CosmeticRecipe] {
        let byID = Dictionary(recipes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return recipes.filter { matches($0, materials: materials, recipes: byID) }
    }

    public func matches(_ recipe: CosmeticRecipe, materials: [String: CosmeticMaterial],
                        recipes: [String: CosmeticRecipe] = [:]) -> Bool {
        if favoritesOnly, !recipe.isFavorite { return false }
        if let productType, recipe.productType != productType { return false }
        if let tag, !recipe.tags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) { return false }
        let words = Self.words(query)
        guard !words.isEmpty else { return true }
        var texts = Self.texts(of: recipe, materials: materials)
        for position in recipe.allPositions {
            guard case .intermediate(let id) = position.content, let intermediate = recipes[id], intermediate.id != recipe.id else { continue }
            texts += Self.texts(of: intermediate, materials: materials)
        }
        let haystack = Self.fold(texts.joined(separator: " "))
        // Every word must be found somewhere.
        return words.allSatisfy { haystack.contains($0) }
    }

    /// The tags in use, each once, as first written, sorted.
    public static func tags(in recipes: [CosmeticRecipe]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for tag in recipes.flatMap(\.tags) {
            let key = fold(tag)
            if !key.isEmpty, seen.insert(key).inserted { result.append(tag) }
        }
        return result.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// Tags from what the person typed: split at commas, trimmed, each once.
    public static func parseTags(_ text: String) -> [String] {
        var seen = Set<String>()
        return text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert(fold($0)).inserted }
    }

    // MARK: Text

    static func texts(of recipe: CosmeticRecipe, materials: [String: CosmeticMaterial]) -> [String] {
        var texts = [recipe.name, recipe.notes, recipe.source] + recipe.tags
        for position in recipe.allPositions {
            guard case .material(let id) = position.content, let material = materials[id] else { continue }
            texts.append(material.name)
            texts += material.synonyms
            texts += material.inci.map(\.name)
        }
        return texts
    }

    static func words(_ query: String) -> [String] {
        fold(query).split(separator: " ").map(String.init).filter { !$0.isEmpty }
    }

    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
    }
}
