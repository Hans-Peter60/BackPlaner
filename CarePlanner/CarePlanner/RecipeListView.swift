//
//  RecipeListView.swift
//  CarePlanner
//
//  The recipes: products first, then what is made to be kept for other
//  recipes (a fat phase). Only CarePlanner's own recipes appear here;
//  baking and cooking recipes live in their own apps.
//

import BakePlannerCore
import SwiftUI

struct RecipeListView: View {

    @Environment(CareLibrary.self) private var library
    @State private var editing: CosmeticRecipe?

    private var products: [CosmeticRecipe] { library.recipes.filter { !$0.isIntermediate } }

    var body: some View {
        NavigationStack {
            List {
                if let warning = library.storageWarning {
                    Label(warning, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(Theme.warning)
                }
                if library.recipes.isEmpty {
                    ContentUnavailableView {
                        Label("Noch keine Rezepte", systemImage: "flask")
                    } description: {
                        Text("Lege dein erstes Rezept an: Duschgel, Creme, Lotion, Deo oder Lippenpflege.")
                    } actions: {
                        Button("Rezept anlegen") { editing = newRecipe() }
                            .buttonStyle(.borderedProminent)
                    }
                    .listRowBackground(Color.clear)
                }
                if !products.isEmpty {
                    Section("Produkte") {
                        ForEach(products) { row($0) }
                    }
                }
                if !library.intermediates.isEmpty {
                    Section("Halbfertigprodukte") {
                        ForEach(library.intermediates) { row($0) }
                    }
                }
            }
            .clearScrollBackground()
            .warmBackground()
            .navigationTitle("Rezepte")
            .navigationDestination(for: String.self) { id in
                RecipeDetailView(recipeID: id)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editing = newRecipe() } label: {
                        Label("Rezept anlegen", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $editing) { recipe in
                RecipeEditorView(recipe: recipe, isNew: true)
            }
        }
    }

    private func row(_ recipe: CosmeticRecipe) -> some View {
        NavigationLink(value: recipe.id) {
            HStack(spacing: 12) {
                IconBadge(systemImage: recipe.productType.symbol, size: 40, iconSize: 18)
                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.name)
                        .font(Theme.bodyFont(17))
                        .foregroundStyle(Theme.cardTitle)
                    Text(recipe.productType.title)
                        .font(Theme.bodyFont(13))
                        .foregroundStyle(Theme.subtitle)
                }
            }
        }
        .swipeActions {
            Button(role: .destructive) { library.deleteRecipe(id: recipe.id) } label: {
                Label("Löschen", systemImage: "trash")
            }
        }
    }

    private func newRecipe() -> CosmeticRecipe {
        CosmeticRecipe(name: "", productType: .emulsion, blocks: [CosmeticBlock(name: String(localized: "Zutaten"), positions: [])])
    }
}
