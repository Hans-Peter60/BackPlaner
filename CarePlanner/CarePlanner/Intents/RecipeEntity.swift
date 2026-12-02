//
//  RecipeEntity.swift
//  CarePlanner
//
//  The recipes as App Intents entities, so Spotlight finds them by name,
//  product type, tag or raw material and opens the app on the recipe, and
//  so Siri can be told which recipe to stir or check. Indexed by
//  CareSpotlightIndexer; the query answers the system's lookups;
//  OpenRecipeIntent is what Spotlight runs on a tap. The intents open the
//  recipe through CareRequests, not through the careplanner:// link: the
//  system refuses OpenURLIntent for the app's own scheme. The id is the
//  recipe's own id, which travels with it through iCloud.
//

import AppIntents
import BakePlannerCore
import CoreSpotlight
import Foundation
import UIKit

struct RecipeEntity: IndexedEntity {

    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Rezept")
    static let defaultQuery = RecipeQuery()

    let id: String

    @Property(title: "Name")
    var name: String

    @Property(title: "Produkt")
    var productType: String

    @Property(title: "Schlagworte")
    var tags: [String]

    @Property(title: "Rohstoffe")
    var materials: [String]

    /// A small JPEG of the recipe's photo, for the search result.
    var thumbnail: Data?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(name)",
            subtitle: "\(([productType] + tags).joined(separator: " · "))",
            image: thumbnail.map { DisplayRepresentation.Image(data: $0) }
        )
    }

    /// What Spotlight indexes: the name, product type, tags and raw materials.
    var attributeSet: CSSearchableItemAttributeSet {
        let attributes = CSSearchableItemAttributeSet(contentType: .content)
        attributes.title = name
        attributes.displayName = name
        attributes.contentDescription = ([productType] + tags).joined(separator: " · ")
        attributes.keywords = [productType] + tags + materials
        attributes.thumbnailData = thumbnail
        return attributes
    }

    /// The recipe with the names of the raw materials it and its
    /// intermediates use; `withThumbnail` for the index, not for lookups.
    @MainActor
    init(recipe: CosmeticRecipe, library: CareLibrary, withThumbnail: Bool = false) {
        id = recipe.id
        name = recipe.name
        productType = recipe.productType.title
        tags = recipe.tags
        let byID = library.materialsByID
        let recipes = library.recipesByID
        var names: Set<String> = []
        for position in recipe.allPositions {
            switch position.content {
            case .material(let id):
                if let material = byID[id] { names.insert(material.name) }
            case .intermediate(let id):
                for inner in recipes[id]?.allPositions ?? [] {
                    if case .material(let id) = inner.content, let material = byID[id] { names.insert(material.name) }
                }
            }
        }
        materials = names.sorted()
        thumbnail = withThumbnail ? Self.thumbnail(recipe.photoID) : nil
    }

    private static func thumbnail(_ photoID: String?) -> Data? {
        guard let photoID, let data = CarePhotoStore.data(photoID) else { return nil }
        return PhotoTextReader.downsampled(data, maxPixels: 240)?.jpegData(compressionQuality: 0.7)
    }
}

/// Lookups for Spotlight, Siri and Shortcuts: the products first, then the
/// intermediates, by name, tag or raw material as in the recipe list.
struct RecipeQuery: EntityStringQuery {

    @MainActor
    func entities(for identifiers: [String]) async throws -> [RecipeEntity] {
        guard let library = CareLibrary.current else { return [] }
        return library.recipes.filter { identifiers.contains($0.id) }.map { RecipeEntity(recipe: $0, library: library) }
    }

    @MainActor
    func entities(matching string: String) async throws -> [RecipeEntity] {
        guard let library = CareLibrary.current else { return [] }
        let filter = CosmeticRecipeFilter(query: string)
        return Self.ordered(filter.apply(to: library.recipes, materials: library.materialsByID))
            .map { RecipeEntity(recipe: $0, library: library) }
    }

    @MainActor
    func suggestedEntities() async throws -> [RecipeEntity] {
        guard let library = CareLibrary.current else { return [] }
        return Self.ordered(library.recipes).prefix(20).map { RecipeEntity(recipe: $0, library: library) }
    }

    private static func ordered(_ recipes: [CosmeticRecipe]) -> [CosmeticRecipe] {
        recipes.filter { !$0.isIntermediate } + recipes.filter(\.isIntermediate)
    }
}

/// What Spotlight runs when a recipe is tapped: the app opens on it.
struct OpenRecipeIntent: OpenIntent {

    static let title: LocalizedStringResource = "Rezept öffnen"
    static let description = IntentDescription("Öffnet ein Rezept in CremePlanner.")
    static var supportedModes: IntentModes { .foreground }

    @Parameter(title: "Rezept", requestValueDialog: "Welches Rezept?")
    var target: RecipeEntity

    @MainActor
    func perform() async throws -> some IntentResult {
        CareRequests.shared.open(recipeID: target.id, stirring: false)
        return .result()
    }
}

/// `cremeplanner://recipe/<id>`, with `?stir=1` to open the stir mode at
/// once: the app's own link to a recipe, taken by RecipeListView.onOpenURL.
/// `careplanner://`, from before the app was named CremePlanner, still works.
enum CareDeepLink {
    static let host = "recipe"
    static let scheme = "cremeplanner"
    private static let schemes: Set<String> = [scheme, "careplanner"]

    static func url(recipeID: String, startsStirring: Bool = false) -> URL {
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.path = "/" + recipeID
        if startsStirring { components.queryItems = [URLQueryItem(name: "stir", value: "1")] }
        return components.url ?? URL(string: "\(scheme)://\(host)")!
    }

    /// The recipe id and whether the stir mode should open, or nil for any other link.
    static func parse(_ url: URL) -> (recipeID: String, startsStirring: Bool)? {
        guard let scheme = url.scheme?.lowercased(), schemes.contains(scheme), url.host()?.lowercased() == host else { return nil }
        let id = url.path().trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard !id.isEmpty else { return nil }
        let stir = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?
            .contains { $0.name == "stir" && $0.value == "1" } ?? false
        return (id, stir)
    }
}

/// The app's tabs, so a link can bring the recipes forward.
enum CareTab: Hashable {
    case recipes, batches, materials
}

/// What a link or Siri asked the app to do once it is in front.
/// Observable, so the screens act on it whenever they appear — right after
/// a cold launch as well as when they are already open.
@Observable @MainActor
final class CareRequests {
    static let shared = CareRequests()
    var tab: CareTab = .recipes
    /// The recipe page to show; cleared once the list pushed it.
    var openRecipeID: String?
    /// The recipe whose stir mode should open; cleared once it did.
    var stirRecipeID: String?

    /// Brings the recipes forward on `recipeID`, with its stir mode on top.
    func open(recipeID: String, stirring: Bool) {
        tab = .recipes
        stirRecipeID = stirring ? recipeID : nil
        openRecipeID = recipeID
    }
}
