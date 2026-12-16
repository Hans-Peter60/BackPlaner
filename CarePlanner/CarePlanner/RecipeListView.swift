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
import UniformTypeIdentifiers

struct RecipeListView: View {

    @Environment(CareLibrary.self) private var library
    @State private var editing: CosmeticRecipe?
    @State private var importingRecipe = false
    /// The recipe an import just kept, for the editor once the import sheet is gone.
    @State private var imported: CosmeticRecipe?
    @State private var editingImported: CosmeticRecipe?
    @State private var exporting = false
    @State private var backup: Data?
    @State private var importing = false
    @State private var fileReport: String?
    @State private var showsSettings = false

    @State private var filter = CosmeticRecipeFilter()
    /// An intermediate about to be deleted that other recipes use.
    @State private var inUse: CosmeticRecipe?
    /// The recipe pages open, for links from Spotlight and Siri.
    @State private var path: [String] = []
    @State private var requests = CareRequests.shared
    @Environment(\.scenePhase) private var scenePhase
    /// A page from the share sheet or a link, for the import sheet.
    @State private var webImport: WebImport?

    struct WebImport: Identifiable {
        let id = UUID()
        let url: URL
        let startsAutomatically: Bool
    }

    private var shown: [CosmeticRecipe] { filter.apply(to: library.recipes, materials: library.materialsByID) }
    private var products: [CosmeticRecipe] { shown.filter { !$0.isIntermediate && !$0.isFragranceBlend } }
    private var intermediates: [CosmeticRecipe] { shown.filter(\.isIntermediate) }
    private var blends: [CosmeticRecipe] { shown.filter(\.isFragranceBlend) }
    /// The product types the recipes use, in their order, for the chips.
    private var productTypes: [CosmeticProductType] {
        CosmeticProductType.allCases.filter { type in library.recipes.contains { $0.productType == type } }
    }

    var body: some View {
        NavigationStack(path: $path) {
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
                if !library.recipes.isEmpty {
                    chips
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }
                if !library.recipes.isEmpty, shown.isEmpty {
                    ContentUnavailableView.search(text: filter.query)
                        .listRowBackground(Color.clear)
                }
                if !products.isEmpty {
                    Section("Produkte") {
                        ForEach(CosmeticRecipeVariants.grouped(products), id: \.recipe.id) { row($0.recipe, isVariant: $0.isVariant) }
                    }
                }
                if !intermediates.isEmpty {
                    Section("Halbfertigprodukte") {
                        ForEach(CosmeticRecipeVariants.grouped(intermediates), id: \.recipe.id) { row($0.recipe, isVariant: $0.isVariant) }
                    }
                }
                if !blends.isEmpty {
                    Section("Duftmischungen") {
                        ForEach(CosmeticRecipeVariants.grouped(blends), id: \.recipe.id) { row($0.recipe, isVariant: $0.isVariant) }
                    }
                }
            }
            .clearScrollBackground()
            .warmBackground()
            .navigationTitle("Rezepte")
            .searchable(text: $filter.query, prompt: "Name, Schlagwort oder Rohstoff")
            .navigationDestination(for: String.self) { id in
                // A fresh page per recipe: a link to another recipe must not
                // keep the choices and batch size of the one shown before.
                RecipeDetailView(recipeID: id)
                    .id(id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button("Sichern", systemImage: "square.and.arrow.up") {
                            backup = library.backupData()
                            exporting = backup != nil
                        }
                        Button("Wiederherstellen", systemImage: "square.and.arrow.down") { importing = true }
                        Divider()
                        Button("Einstellungen", systemImage: "gearshape") { showsSettings = true }
                    } label: {
                        Label("Mehr", systemImage: "ellipsis.circle")
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Rezept anlegen", systemImage: "square.and.pencil") { editing = newRecipe() }
                        Button("Rezept importieren", systemImage: "sparkles") { importingRecipe = true }
                    } label: {
                        Label("Neues Rezept", systemImage: "plus")
                    }
                }
            }
            .fileExporter(isPresented: $exporting, item: backup, contentTypes: [.carePlannerFile],
                          defaultFilename: CosmeticBackup.fileName(for: .now)) { _ in backup = nil }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.carePlannerFile, .json, .data]) { result in
                guard case .success(let url) = result else { return }
                fileReport = library.openFile(at: url)
            }
            .onOpenURL { url in
                // A .cremeplanner file tapped in Mail, Messages or Files.
                if url.isFileURL {
                    showsSettings = false
                    CareRequests.shared.tab = .recipes
                    fileReport = library.openFile(at: url)
                    return
                }
                // The share extension: a page to import.
                if let pageURL = PendingCareImport.url(fromDeepLink: url) {
                    beginWebImport(of: pageURL, startsAutomatically: PendingCareImport.takePending() == pageURL)
                    return
                }
                // The widget: the tab its row belongs to.
                if url == CareWidgetShared.batchesURL { CareRequests.shared.tab = .batches; return }
                if url == CareWidgetShared.materialsURL { CareRequests.shared.tab = .materials; return }
                // Spotlight or Siri: a recipe, perhaps straight into the stir mode.
                guard let link = CareDeepLink.parse(url) else { return }
                requests.open(recipeID: link.recipeID, stirring: link.startsStirring)
            }
            // The extension may have been unable to open the app; the
            // address it parked is collected when the app comes forward.
            .onChange(of: scenePhase, initial: true) { _, phase in
                if phase == .active, let pageURL = PendingCareImport.takePending() {
                    beginWebImport(of: pageURL, startsAutomatically: true)
                }
            }
            .onChange(of: requests.openRecipeID, initial: true) { _, id in
                guard let id else { return }
                requests.openRecipeID = nil
                // An editor stays open (its draft would be lost); the page opens beneath it.
                showsSettings = false
                path = [id]
            }
            .alert("CremePlanner-Datei", isPresented: Binding(get: { fileReport != nil }, set: { if !$0 { fileReport = nil } })) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(fileReport ?? "")
            }
            .alert("Halbfertigprodukt wird verwendet", isPresented: Binding(get: { inUse != nil }, set: { if !$0 { inUse = nil } }),
                   presenting: inUse) { recipe in
                Button("Trotzdem löschen", role: .destructive) { library.deleteRecipe(id: recipe.id) }
                Button("Abbrechen", role: .cancel) { }
            } message: { recipe in
                let names = library.recipes(usingIntermediate: recipe.id).map(\.name).formatted(.list(type: .and))
                Text("„\(recipe.name)“ steht in \(names). Ohne es fehlt diesen Rezepten eine Zutat.")
            }
            .sheet(item: $editing) { recipe in
                RecipeEditorView(recipe: recipe, isNew: true)
            }
            .sheet(isPresented: $importingRecipe, onDismiss: {
                if let imported { editing = nil; editingImported = imported; self.imported = nil }
            }) {
                RecipeImportView { imported = $0 }
            }
            .sheet(item: $webImport, onDismiss: {
                if let imported { editing = nil; editingImported = imported; self.imported = nil }
            }) { request in
                RecipeImportView(initialURL: request.url, startsAutomatically: request.startsAutomatically) { imported = $0 }
            }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .sheet(item: $editingImported) { recipe in
                RecipeEditorView(recipe: recipe, isNew: false)
            }
        }
    }

    private func row(_ recipe: CosmeticRecipe, isVariant: Bool = false) -> some View {
        NavigationLink(value: recipe.id) {
            HStack(spacing: 12) {
                if isVariant {
                    Image(systemName: "arrow.turn.down.right")
                        .foregroundStyle(Theme.subtitle)
                        .accessibilityLabel("Variante")
                }
                if recipe.photoID != nil {
                    PhotoThumbnail(photoID: recipe.photoID, size: 40)
                } else {
                    IconBadge(systemImage: recipe.productType.symbol, size: 40, iconSize: 18)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.name)
                        .font(Theme.bodyFont(17))
                        .foregroundStyle(Theme.cardTitle)
                    Text(([recipe.productType.title] + recipe.tags).joined(separator: " · "))
                        .font(Theme.bodyFont(13))
                        .foregroundStyle(Theme.subtitle)
                        .lineLimit(1)
                }
                Spacer()
                if recipe.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(Theme.warning)
                        .accessibilityLabel("Favorit")
                }
            }
        }
        .swipeActions(edge: .leading) {
            Button { library.toggleFavorite(recipe.id) } label: {
                Label(recipe.isFavorite ? String(localized: "Kein Favorit") : String(localized: "Favorit"),
                      systemImage: recipe.isFavorite ? "star.slash" : "star")
            }
            .tint(Theme.warning)
        }
        .swipeActions {
            // Not a destructive role: a cancelled question would leave a gap in the list.
            Button {
                if library.recipes(usingIntermediate: recipe.id).isEmpty {
                    library.deleteRecipe(id: recipe.id)
                } else {
                    inUse = recipe
                }
            } label: {
                Label("Löschen", systemImage: "trash")
            }
            .tint(Theme.danger)
        }
    }

    /// Favourites, product types and tags as chips above the list.
    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: String(localized: "Favoriten"), systemImage: "star.fill", isOn: filter.favoritesOnly) {
                    filter.favoritesOnly.toggle()
                }
                ForEach(productTypes, id: \.self) { type in
                    FilterChip(title: type.title, systemImage: type.symbol, isOn: filter.productType == type) {
                        filter.productType = filter.productType == type ? nil : type
                    }
                }
                ForEach(CosmeticRecipeFilter.tags(in: library.recipes), id: \.self) { tag in
                    FilterChip(title: tag, systemImage: "tag", isOn: filter.tag == tag) {
                        filter.tag = filter.tag == tag ? nil : tag
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    /// Opens the import on a shared page, in front of whatever was open.
    private func beginWebImport(of pageURL: URL, startsAutomatically: Bool) {
        // The same hand-off arrives by link and by the parked address; once is enough.
        if webImport?.url == pageURL { return }
        requests.tab = .recipes
        showsSettings = false
        editing = nil
        importingRecipe = false
        webImport = WebImport(url: pageURL, startsAutomatically: startsAutomatically)
    }

    private func newRecipe() -> CosmeticRecipe {
        CosmeticRecipe(name: "", productType: .emulsion, blocks: [CosmeticBlock(name: String(localized: "Zutaten"), positions: [])])
    }
}

/// A toggle chip for the filter row.
struct FilterChip: View {
    let title: String
    let systemImage: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.bodyFont(14))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(isOn ? AnyShapeStyle(Theme.accent) : AnyShapeStyle(Theme.card)))
                .foregroundStyle(isOn ? Color.white : Theme.cardTitle)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
