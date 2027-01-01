//
//  RecipeVariantFamily.swift
//  BakePlannerCore
//
//  A recipe and its variants as one family, for both apps: the recipe list
//  shows each variant indented under the recipe it came from (as the
//  CremePlanner list does), a variant can be made the family's main version
//  ("Zur Hauptfassung machen"), and the whole family can be laid side by
//  side in one table ("Varianten im Vergleich"). Variants may have
//  variants of their own; the list indents them a step further.
//

import Foundation

public enum RecipeVariantFamily {

    // MARK: - The list

    /// A recipe in list order and how deep it stands under its origin:
    /// 0 for a recipe of its own, 1 for its variants, 2 for theirs.
    public struct ListEntry: Equatable, Sendable {
        public let id: String
        public let depth: Int

        public init(id: String, depth: Int) {
            self.id = id
            self.depth = depth
        }
    }

    /// `ids` — already in the list's order, by name — reordered so each
    /// recipe is followed by its variants, in the same order, and theirs
    /// under them. A variant whose origin is not among `ids` (filtered out,
    /// hidden, deleted) stands where it was, as a recipe of its own.
    /// `originOf` maps a recipe's id to its origin's.
    public static func listOrder(ids: [String], originOf: [String: String]) -> [ListEntry] {
        let listed = Set(ids)
        var children = [String: [String]]()
        var roots: [String] = []
        for id in ids {
            if let origin = originOf[id], origin != id, listed.contains(origin) {
                children[origin, default: []].append(id)
            } else {
                roots.append(id)
            }
        }
        var entries: [ListEntry] = []
        var seen = Set<String>()
        func add(_ id: String, depth: Int) {
            guard seen.insert(id).inserted else { return }
            entries.append(ListEntry(id: id, depth: depth))
            for child in children[id] ?? [] { add(child, depth: depth + 1) }
        }
        for root in roots { add(root, depth: 0) }
        // A loop of origins (which no app writes) has no root; its members
        // still belong in the list.
        for id in ids where !seen.contains(id) { add(id, depth: 0) }
        return entries
    }

    // MARK: - Making a variant the main version

    /// What the family needs to know of a recipe.
    public struct Member: Equatable, Sendable {
        public let id: String
        public let originID: String?
        public let name: String
        public let note: String?

        public init(id: String, originID: String?, name: String, note: String?) {
            self.id = id
            self.originID = originID
            self.name = name
            self.note = note
        }
    }

    /// The new origin, name and note of one recipe.
    public struct Change: Equatable, Sendable {
        public let id: String
        public let originID: String?
        public let name: String
        public let note: String?
    }

    /// The changes that make `variantID` the main version in place of the
    /// recipe it is a variant of: it takes that recipe's place — its
    /// origin (if that recipe was a variant itself) and its note — and the
    /// former main version becomes its variant, noted as such. The other
    /// variants of the former main version move under the new one; the
    /// variant's own variants stay where they are. Names are swapped when
    /// both belong to the same family ("Landbrot" and "Landbrot V2"), so
    /// the main version keeps the family's plain name; a variant renamed
    /// on its own keeps its name. Nil when `variantID` is no variant of a
    /// recipe among `members`.
    public static func promotion(of variantID: String, among members: [Member], formerMainNote: String) -> [Change]? {
        guard let variant = members.first(where: { $0.id == variantID }),
              let originID = variant.originID, originID != variantID,
              let main = members.first(where: { $0.id == originID }),
              main.originID != variantID
        else { return nil }
        let swapsNames = AdjustedRecipe.familyName(of: variant.name) == AdjustedRecipe.familyName(of: main.name)
            && variant.name != main.name
        var changes = [
            Change(id: variant.id, originID: main.originID, name: swapsNames ? main.name : variant.name, note: main.note),
            Change(id: main.id, originID: variant.id, name: swapsNames ? variant.name : main.name,
                   note: formerMainNote.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty),
        ]
        for sibling in members where sibling.originID == main.id && sibling.id != variant.id {
            changes.append(Change(id: sibling.id, originID: variant.id, name: sibling.name, note: sibling.note))
        }
        return changes
    }

    /// The note the former main version gets: "Bisherige Hauptfassung".
    public static func formerMainNote(bundle: Bundle = AppSettings.localizationBundle) -> String {
        String(localized: "Bisherige Hauptfassung", bundle: bundle)
    }

    /// The recipe whose family `id` belongs to: its origin's origin, and so
    /// on, up to the recipe that is no variant.
    public static func root(of id: String, originOf: [String: String]) -> String {
        var current = id
        var seen: Set<String> = [id]
        while let origin = originOf[current], seen.insert(origin).inserted {
            current = origin
        }
        return current
    }

    /// `id`'s family in list order: the root first, then every variant
    /// under it, depth first. `ids` gives the order among siblings.
    public static func family(of id: String, ids: [String], originOf: [String: String]) -> [ListEntry] {
        let root = root(of: id, originOf: originOf)
        var members: Set<String> = [root]
        var grew = true
        while grew {
            grew = false
            for candidate in ids where !members.contains(candidate) {
                if let origin = originOf[candidate], members.contains(origin) {
                    members.insert(candidate)
                    grew = true
                }
            }
        }
        return listOrder(ids: ids.filter { members.contains($0) }, originOf: originOf)
    }
}

// MARK: - The family side by side

/// A recipe family as a table: one column per recipe, rows for the dough
/// as a whole, the times, how the bakes went, and every ingredient by
/// component. A row marks whether its cells differ, so a view can show
/// only the differences.
public struct RecipeVariantComparison: Equatable {

    /// One recipe of the table.
    public struct Column: Equatable {
        public let content: RecipeExportData
        /// The bakes that already happened, newest first.
        public let completedBakes: [BakeHistoryFacts]
        /// When the newest of them happened.
        public let lastBakeDate: Date?

        public init(content: RecipeExportData, completedBakes: [BakeHistoryFacts], lastBakeDate: Date? = nil) {
            self.content = content
            self.completedBakes = completedBakes
            self.lastBakeDate = lastBakeDate
        }
    }

    public struct Row: Equatable, Identifiable {
        public let id: String
        public let label: String
        public let cells: [String]

        /// Whether not every recipe has the same here.
        public var differs: Bool { Set(cells).count > 1 }
    }

    public struct Section: Equatable, Identifiable {
        public let id: String
        public let title: String
        public let rows: [Row]

        /// The rows that differ.
        public var differingRows: [Row] { rows.filter(\.differs) }
    }

    /// The recipes' names, one per column.
    public let columns: [String]
    public let sections: [Section]

    /// What stands in a cell for something a recipe does not have.
    public static let missing = "–"

    public static func make(_ columns: [Column], bundle: Bundle = AppSettings.localizationBundle) -> RecipeVariantComparison {
        let contents = columns.map(\.content)
        var sections: [Section] = []

        // The dough as a whole.
        let doughs = contents.map { DoughComposition.compute(DoughComposition.components(of: $0)) }
        func numberCell(_ value: Double?, unit: String, digits: Int = 0) -> String {
            guard let value, value > 0, value.isFinite else { return missing }
            let rounded = digits == 0 ? value.rounded() : (value * 10).rounded() / 10
            return RecipeDifference.number(rounded) + " " + unit
        }
        var overview: [Row] = []
        overview.append(Row(id: "weight", label: String(localized: "Teiggewicht", bundle: bundle),
                            cells: contents.map { numberCell($0.totalWeight, unit: "g") }))
        overview.append(Row(id: "ta", label: String(localized: "TA", bundle: bundle),
                            cells: doughs.map { $0.map { RecipeDifference.number($0.doughYield.rounded()) } ?? missing }))
        overview.append(Row(id: "hydration", label: String(localized: "Hydration", bundle: bundle),
                            cells: doughs.map { numberCell($0?.hydration, unit: "%", digits: 1) }))
        overview.append(Row(id: "preferment", label: String(localized: "Vorfermentiertes Mehl", bundle: bundle),
                            cells: doughs.map { numberCell($0?.prefermentedShare, unit: "%", digits: 1) }))
        overview.append(Row(id: "salt", label: String(localized: "Salz", bundle: bundle),
                            cells: doughs.map { numberCell($0?.saltShare, unit: "%", digits: 1) }))
        overview.append(Row(id: "yeast", label: String(localized: "Hefe", bundle: bundle),
                            cells: doughs.map { dough in
                                guard let dough else { return missing }
                                // Dry yeast counts three times its weight in fresh yeast.
                                let fresh = dough.freshYeastShare + 3 * dough.dryYeastShare
                                return fresh > 0 ? RecipeDifference.number((fresh * 100).rounded() / 100) + " %" : missing
                            }))
        sections.append(Section(id: "overview", title: String(localized: "Teig", bundle: bundle), rows: overview))

        // The times.
        var times: [Row] = []
        let facets = contents.map { RecipeFacets.compute($0) }
        times.append(Row(id: "total", label: String(localized: "Gesamtdauer", bundle: bundle),
                         cells: facets.map { $0.totalMinutes > 0 ? DurationInput.text(forMinutes: $0.totalMinutes) : missing }))
        times.append(Row(id: "active", label: String(localized: "Arbeitszeit", bundle: bundle),
                         cells: facets.map { $0.activeMinutes > 0 ? DurationInput.text(forMinutes: $0.activeMinutes) : missing }))
        let proofSteps = contents.map { content -> [ProofTiming.Step] in
            let steps = content.instructions.sorted { $0.step < $1.step }
            return ProofTiming.steps(instructions: steps.map(\.instruction), durations: steps.map(\.duration),
                                     stepNumbers: steps.map(\.step))
        }
        for phase in ProofTiming.Phase.allCases {
            let minutes = proofSteps.map { steps in steps.filter { $0.phase == phase }.reduce(0) { $0 + $1.minutes } }
            guard minutes.contains(where: { $0 > 0 }) else { continue }
            times.append(Row(id: "phase-\(phase.rawValue)", label: phase.title(bundle: bundle),
                             cells: minutes.map { $0 > 0 ? DurationInput.text(forMinutes: $0) : missing }))
        }
        sections.append(Section(id: "times", title: String(localized: "Zeiten", bundle: bundle), rows: times))

        // How the bakes went.
        let bakes = columns.map(\.completedBakes)
        var history: [Row] = []
        history.append(Row(id: "bakes", label: String(localized: "Gebacken", bundle: bundle),
                           cells: bakes.map { $0.isEmpty ? missing : String(localized: "\($0.count)-mal", bundle: bundle) }))
        history.append(Row(id: "rating", label: String(localized: "Bewertung", bundle: bundle),
                           cells: bakes.map { entries in
                               let ratings = entries.compactMap(\.rating).filter { $0 > 0 }
                               guard !ratings.isEmpty else { return missing }
                               let average = Int((Double(ratings.reduce(0, +)) / Double(ratings.count)).rounded())
                               return BakeHistoryFacts.starsText(average)
                           }))
        // The date of the newest bake and what was noted about it.
        history.append(Row(id: "last", label: String(localized: "Zuletzt", bundle: bundle),
                           cells: columns.map { column in
                               var parts: [String] = []
                               if let date = column.lastBakeDate { parts.append(DateFormat().calculateDate(dT: date)) }
                               if let line = column.completedBakes.first?.summaryLine(), !line.isEmpty { parts.append(line) }
                               return parts.isEmpty ? missing : parts.joined(separator: " · ")
                           }))
        sections.append(Section(id: "history", title: String(localized: "Backvorgänge", bundle: bundle), rows: history))

        // The ingredients, by component: components and ingredients in the
        // order they first appear, matched by name across the recipes.
        var componentOrder: [String] = []
        var componentTitles: [String: String] = [:]
        for content in contents {
            for component in content.components.sorted(by: { $0.number < $1.number }) {
                let key = IngredientNameNormalizer.comparisonKey(component.name)
                if componentTitles[key] == nil {
                    componentOrder.append(key)
                    componentTitles[key] = component.name
                }
            }
        }
        for key in componentOrder {
            let matching = contents.map { content in
                content.components.first { IngredientNameNormalizer.comparisonKey($0.name) == key }
            }
            var ingredientOrder: [String] = []
            var ingredientNames: [String: String] = [:]
            for component in matching.compactMap({ $0 }) {
                for ingredient in component.ingredients.sorted(by: { $0.number < $1.number }) {
                    let ingredientKey = IngredientNameNormalizer.comparisonKey(ingredient.name)
                    if ingredientNames[ingredientKey] == nil {
                        ingredientOrder.append(ingredientKey)
                        ingredientNames[ingredientKey] = ingredient.name
                    }
                }
            }
            let rows = ingredientOrder.map { ingredientKey in
                Row(id: "ingredient-\(key)-\(ingredientKey)", label: ingredientNames[ingredientKey] ?? ingredientKey,
                    cells: matching.map { component in
                        // Several lines of the same name add up.
                        let lines = component?.ingredients.filter {
                            IngredientNameNormalizer.comparisonKey($0.name) == ingredientKey
                        } ?? []
                        guard !lines.isEmpty else { return missing }
                        let text = lines.map(RecipeDifference.amountText).filter { !$0.isEmpty }.joined(separator: " + ")
                        return text.isEmpty ? "✓" : text
                    })
            }
            guard !rows.isEmpty else { continue }
            sections.append(Section(id: "component-\(key)", title: componentTitles[key] ?? key, rows: rows))
        }

        return RecipeVariantComparison(columns: contents.map(\.name), sections: sections)
    }
}

// MARK: - In a store

extension RecipeStore {
    /// Makes the variant `variantID` its family's main version, as
    /// `RecipeVariantFamily.promotion` lays out. Nothing happens for a
    /// recipe that is no variant.
    public func makeMainVersion(_ variantID: String,
                                formerMainNote: String = RecipeVariantFamily.formerMainNote()) throws {
        let all = try recipes(includingImages: false)
        let members = all.map { RecipeVariantFamily.Member(id: $0.id, originID: $0.originID,
                                                           name: $0.content.name, note: $0.variantNote) }
        guard let changes = RecipeVariantFamily.promotion(of: variantID, among: members,
                                                          formerMainNote: formerMainNote) else { return }
        for change in changes {
            guard var recipe = try recipe(id: change.id) else { continue }
            recipe.originID = change.originID
            recipe.content.name = change.name
            recipe.variantNote = change.note
            try update(recipe)
        }
    }
}
