import BakePlannerCore
import SwiftUI

/// The recipes: products first, then what is made to be kept for other
/// recipes (a fat phase), with search and chips for favourites, product
/// types and tags – as on the iPhone. Only CremePlanner's own recipes
/// appear here; baking and cooking recipes live in their own apps.
struct RecipeListView: View {
    let library: CareLibrary
    @State var filter = CosmeticRecipeFilter()
    @State var showsSettings = false
    /// The recipe in the editor; kept apart from the sheet's visibility.
    @State var editing = RecipeListView.newRecipe()
    @State var showsEditor = false
    /// New for every opening: Skip keeps a sheet's state between openings.
    @State var editorID = UUID()
    @State var showsImport = false
    /// An imported recipe is kept already; the editor then edits it.
    @State var editingIsNew = true
    @State var importSource = RecipeImportView.Source.text
    /// New for every import: Skip keeps a sheet's state between openings.
    @State var importID = UUID()
    @State var exportsBackup = false
    @State var importsFile = false
    /// The recipe a swipe in the list asked to delete, for the question.
    @State var recipeToDelete: CosmeticRecipe?
    @State var asksDelete = false
    @Environment(\.colorScheme) var colorScheme

    var shown: [CosmeticRecipe] { filter.apply(to: library.recipes, materials: library.materialsByID) }
    /// The product types the recipes use, in their order, for the chips.
    var productTypes: [CosmeticProductType] {
        CosmeticProductType.allCases.filter { type in library.recipes.contains { $0.productType == type } }
    }

    var body: some View {
        ZStack {
            // Not into the safe area: the search field sits above the list,
            // and a background reaching there covered it (BakePlanner's finding).
            WarmBackground()
            list
        }
        .searchable(text: $filter.query, prompt: String(localized: "Name, Schlagwort oder Rohstoff", bundle: .module))
        .navigationTitle(String(localized: "Rezepte", bundle: .module))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(String(localized: "Rezept anlegen", bundle: .module)) {
                        editing = RecipeListView.newRecipe()
                        editingIsNew = true
                        editorID = UUID()
                        showsEditor = true
                    }
                    Button(String(localized: "Aus Text importieren", bundle: .module)) { startImport(.text) }
                    Button(String(localized: "Aus Fotos importieren", bundle: .module)) { startImport(.photo) }
                    Button(String(localized: "Aus Webseite importieren", bundle: .module)) { startImport(.web) }
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(Text(String(localized: "Neues Rezept", bundle: .module)))
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(String(localized: "Sichern", bundle: .module)) { exportsBackup = true }
                    Button(String(localized: "Wiederherstellen", bundle: .module)) { importsFile = true }
                    Button(String(localized: "Einstellungen", bundle: .module)) { showsSettings = true }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel(Text(String(localized: "Mehr", bundle: .module)))
            }
        }
        .appSheet(isPresented: $showsSettings) {
            CareSettingsView(library: library)
        }
        .careFileActions(library: library, exports: $exportsBackup, imports: $importsFile)
        .appSheet(isPresented: $showsImport) {
            RecipeImportView(library: library, source: importSource) { product in
                editing = product
                editingIsNew = false
                // The editor opens once the import sheet has gone.
                Task {
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    editorID = UUID()
                    showsEditor = true
                }
            }
            .id(importID)
        }
        .appSheet(isPresented: $showsEditor) {
            RecipeEditorView(library: library, recipe: editing, isNew: editingIsNew)
                .id(editorID)
        }
    }

    func startImport(_ source: RecipeImportView.Source) {
        importSource = source
        importID = UUID()
        showsImport = true
    }

    static func newRecipe() -> CosmeticRecipe {
        CosmeticRecipe(name: "", productType: .emulsion,
                       blocks: [CosmeticBlock(name: String(localized: "Zutaten", bundle: .module), positions: [])])
    }

    var list: some View {
        // The filter once per redraw: it folds every recipe's materials,
        // and the list asked for it five times.
        let shown = self.shown
        let products = shown.filter { !$0.isIntermediate && !$0.isFragranceBlend }
        let intermediates = shown.filter { $0.isIntermediate }
        let blends = shown.filter { $0.isFragranceBlend }
        return List {
            if let warning = library.storageWarning {
                Section {
                    Text(warning)
                        .foregroundStyle(Palette.warning(colorScheme))
                }
            }
            if library.recipes.isEmpty {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(String(localized: "Noch keine Rezepte", bundle: .module))
                            .font(.headline)
                        Text(String(localized: "Lege dein erstes Rezept an: Duschgel, Creme, Lotion, Deo oder Lippenpflege.", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                }
            } else {
                Section {
                    chips
                }
                if shown.isEmpty {
                    Section {
                        Text(String(localized: "Keine passenden Rezepte", bundle: .module))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            if !products.isEmpty {
                Section(String(localized: "Produkte", bundle: .module)) {
                    let rows = CosmeticRecipeVariants.grouped(products)
                    ForEach(rows, id: \.recipe.id) { row in
                        NavigationLink {
                            RecipeDetailView(library: library, recipeID: row.recipe.id)
                        } label: {
                            RecipeRow(recipe: row.recipe, isVariant: row.isVariant)
                        }
                    }
                    // Swiped away: asked first, as on the recipe page.
                    .onDelete { offsets in askToDelete(offsets.first.flatMap { rows.indices.contains($0) ? rows[$0].recipe : nil }) }
                }
            }
            if !intermediates.isEmpty {
                Section(String(localized: "Halbfertigprodukte", bundle: .module)) {
                    let rows = CosmeticRecipeVariants.grouped(intermediates)
                    ForEach(rows, id: \.recipe.id) { row in
                        NavigationLink {
                            RecipeDetailView(library: library, recipeID: row.recipe.id)
                        } label: {
                            RecipeRow(recipe: row.recipe, isVariant: row.isVariant)
                        }
                    }
                    // Swiped away: asked first, as on the recipe page.
                    .onDelete { offsets in askToDelete(offsets.first.flatMap { rows.indices.contains($0) ? rows[$0].recipe : nil }) }
                }
            }
            if !blends.isEmpty {
                Section(String(localized: "Duftmischungen", bundle: .module)) {
                    let rows = CosmeticRecipeVariants.grouped(blends)
                    ForEach(rows, id: \.recipe.id) { row in
                        NavigationLink {
                            RecipeDetailView(library: library, recipeID: row.recipe.id)
                        } label: {
                            RecipeRow(recipe: row.recipe, isVariant: row.isVariant)
                        }
                    }
                    // Swiped away: asked first, as on the recipe page.
                    .onDelete { offsets in askToDelete(offsets.first.flatMap { rows.indices.contains($0) ? rows[$0].recipe : nil }) }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .confirmationDialog(String(localized: "Rezept löschen?", bundle: .module), isPresented: $asksDelete, titleVisibility: .visible) {
            Button(String(localized: "Löschen", bundle: .module), role: .destructive) {
                if let recipe = recipeToDelete { library.deleteRecipe(id: recipe.id) }
                recipeToDelete = nil
            }
            Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { recipeToDelete = nil }
        } message: {
            if let recipe = recipeToDelete {
                let users = library.recipes(usingIntermediate: recipe.id).map { $0.name }
                if users.isEmpty {
                    Text(String(localized: "Die Chargen des Rezepts bleiben.", bundle: .module))
                } else {
                    let name = recipe.name
                    let names = users.joined(separator: ", ")
                    Text(String(localized: "„\(name /*%@*/)“ steht in \(names /*%@*/). Ohne es fehlt diesen Rezepten eine Zutat.", bundle: .module))
                }
            }
        }
    }

    func askToDelete(_ recipe: CosmeticRecipe?) {
        recipeToDelete = recipe
        asksDelete = recipe != nil
    }

    /// Favourites, product types and tags as chips above the list.
    var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "★ " + String(localized: "Favoriten", bundle: .module), isOn: filter.favoritesOnly) {
                    filter.favoritesOnly.toggle()
                }
                ForEach(productTypes, id: \.self) { type in
                    FilterChip(title: type.title, isOn: filter.productType == type) {
                        filter.productType = filter.productType == type ? nil : type
                    }
                }
                ForEach(CosmeticRecipeFilter.tags(in: library.recipes), id: \.self) { tag in
                    FilterChip(title: "#" + tag, isOn: filter.tag == tag) {
                        filter.tag = filter.tag == tag ? nil : tag
                    }
                }
            }
        }
    }
}

/// A recipe in the list: badge, name, product type and tags, the star.
struct RecipeRow: View {
    let recipe: CosmeticRecipe
    var isVariant = false
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            if isVariant {
                // No arrow.turn.down.right symbol on Android: a glyph instead.
                Text(verbatim: "↳")
                    .font(.title3)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
            if recipe.photoID != nil {
                PhotoThumbnail(photoID: recipe.photoID, size: 40)
            } else {
                IconBadge(systemImage: "flask", size: 40, iconSize: 18)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.name)
                    .font(.body)
                    .foregroundStyle(Palette.cardTitle(colorScheme))
                Text(([recipe.productType.title] + recipe.tags).joined(separator: " · "))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
                    .lineLimit(1)
            }
            Spacer()
            if recipe.isFavorite {
                Text(verbatim: "★")
                    .foregroundStyle(Palette.warning(colorScheme))
                    .accessibilityLabel(Text(String(localized: "Favorit", bundle: .module)))
            }
        }
        .padding(.vertical, 2)
    }
}
