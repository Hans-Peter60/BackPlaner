//
//  CareIntents.swift
//  CarePlanner
//
//  What Siri can do in CarePlanner: open a recipe in the stir mode, say
//  what runs out soon (batches and raw materials), and say what the shelf
//  lacks for a recipe. The two answers run in the background and come as
//  a sentence; only stirring opens the app.
//

import AppIntents
import BakePlannerCore
import Foundation

enum CareIntentError: Error, CustomLocalizedStringResourceConvertible {
    case notReady
    case recipeGone

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .notReady: return "CremePlanner ist gerade nicht bereit. Bitte die App einmal öffnen."
        case .recipeGone: return "Das Rezept gibt es nicht mehr."
        }
    }
}

// MARK: - Stir

struct StartStirringIntent: AppIntent {

    static let title: LocalizedStringResource = "Rührmodus starten"
    static let description = IntentDescription("Öffnet ein Rezept in CremePlanner im Rührmodus.")
    static var supportedModes: IntentModes { .foreground }

    @Parameter(title: "Rezept", requestValueDialog: "Welches Rezept?")
    var recipe: RecipeEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        CareRequests.shared.open(recipeID: recipe.id, stirring: true)
        return .result()
    }
}

// MARK: - What runs out

struct ExpiringSoonIntent: AppIntent {

    static let title: LocalizedStringResource = "Was läuft bald ab"
    static let description = IntentDescription("Sagt, welche Chargen und Rohstoffe in den nächsten 14 Tagen ablaufen oder schon abgelaufen sind.")
    static var supportedModes: IntentModes { .background }

    @MainActor
    func perform() async throws -> some ReturnsValue<String> & ProvidesDialog {
        guard let library = CareLibrary.current else { throw CareIntentError.notReady }
        let text = CareSiriTexts.expiring(library.expiringSoon())
        return .result(value: text, dialog: "\(text)")
    }
}

// MARK: - What is missing

struct MissingForRecipeIntent: AppIntent {

    static let title: LocalizedStringResource = "Was fehlt für ein Rezept"
    static let description = IntentDescription("Sagt, welche Rohstoffe der Vorrat für einen Ansatz des Rezepts nicht hat.")
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Rezept", requestValueDialog: "Welches Rezept?")
    var recipe: RecipeEntity

    @MainActor
    func perform() async throws -> some ReturnsValue<String> & ProvidesDialog {
        guard let library = CareLibrary.current else { throw CareIntentError.notReady }
        guard let recipe = library.recipe(id: recipe.id) else { throw CareIntentError.recipeGone }
        let materials = library.materialsByID
        let recipes = library.recipesByID
        let composition = CosmeticComposer.compose(recipe, CosmeticSelection(), factor: 1, materials: materials, recipes: recipes)
        let missing = CosmeticStockKeeping.missing(composition, items: library.stockItems)
            .map { (name: materials[$0.key]?.name ?? $0.key, grams: $0.value) }
            .sorted { $0.name < $1.name }
        let uses = CosmeticBatchMaking.uses(of: recipe, stock: library.batches, materials: materials, recipes: recipes)
        let text = CareSiriTexts.missing(recipeName: recipe.name, materials: missing, intermediateMissing: uses == 0)
        return .result(value: text, dialog: "\(text)")
    }
}

/// The sentences Siri says.
enum CareSiriTexts {

    static func expiring(_ entries: [CosmeticExpiryEntry]) -> String {
        guard !entries.isEmpty else {
            return String(localized: "In den nächsten 14 Tagen läuft nichts ab.")
        }
        // Two jars of the same batch day read alike; say it once.
        var sentences: [String] = []
        for text in entries.map({ sentence($0) }) where !sentences.contains(text) { sentences.append(text) }
        return sentences.prefix(6).joined(separator: " ")
    }

    private static func sentence(_ entry: CosmeticExpiryEntry) -> String {
        let date = entry.bestBefore.formatted(.dateTime.day().month(.wide))
        // A batch says when it was made: the same recipe is often stirred twice.
        let made = (entry.madeAt ?? entry.bestBefore).formatted(.dateTime.day().month(.wide))
        switch (entry.kind, entry.days) {
        case (.batch, ..<0): return String(localized: "Die Charge „\(entry.name)“ vom \(made) ist seit dem \(date) abgelaufen.")
        case (.batch, 0): return String(localized: "Die Charge „\(entry.name)“ vom \(made) läuft heute ab.")
        case (.batch, _): return String(localized: "Die Charge „\(entry.name)“ vom \(made) hält bis zum \(date).")
        case (.material, ..<0): return String(localized: "Der Rohstoff „\(entry.name)“ ist seit dem \(date) abgelaufen.")
        case (.material, 0): return String(localized: "Der Rohstoff „\(entry.name)“ läuft heute ab.")
        case (.material, _): return String(localized: "Der Rohstoff „\(entry.name)“ hält bis zum \(date).")
        }
    }

    static func missing(recipeName: String, materials: [(name: String, grams: Double)], intermediateMissing: Bool) -> String {
        var parts: [String] = []
        if materials.isEmpty {
            parts.append(String(localized: "Für „\(recipeName)“ ist laut Vorrat alles da."))
        } else {
            let list = materials.map { "\($0.name) \(CareFormat.grams($0.grams, estimated: true))" }.joined(separator: ", ")
            parts.append(String(localized: "Für „\(recipeName)“ fehlen: \(list)."))
        }
        if intermediateMissing {
            parts.append(String(localized: "Ein Halbfertigprodukt muss erst angerührt werden."))
        }
        return parts.joined(separator: " ")
    }
}
