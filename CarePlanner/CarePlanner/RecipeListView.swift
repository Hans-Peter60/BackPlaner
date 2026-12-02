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
    @State private var restored: CosmeticRestoreResult?
    @State private var showsSettings = false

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
            .fileExporter(isPresented: $exporting, item: backup, contentTypes: [.json],
                          defaultFilename: CosmeticBackup.fileName(for: .now)) { _ in backup = nil }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json, .data]) { result in
                guard case .success(let url) = result else { return }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url) { restored = library.restore(data) }
            }
            .alert("Wiederhergestellt", isPresented: Binding(get: { restored != nil }, set: { if !$0 { restored = nil } })) {
                Button("OK", role: .cancel) { }
            } message: {
                if let restored {
                    Text(restored.isEmpty ? String(localized: "Alles aus der Sicherung war schon da.")
                         : String(localized: "Hinzugefügt – Rezepte: \(restored.recipes), Rohstoffe: \(restored.materials), Chargen: \(restored.batches), Vorrat: \(restored.stock)."))
                }
            }
            .sheet(item: $editing) { recipe in
                RecipeEditorView(recipe: recipe, isNew: true)
            }
            .sheet(isPresented: $importingRecipe, onDismiss: {
                if let imported { editing = nil; editingImported = imported; self.imported = nil }
            }) {
                RecipeImportView { imported = $0 }
            }
            .sheet(isPresented: $showsSettings) { SettingsView() }
            .sheet(item: $editingImported) { recipe in
                RecipeEditorView(recipe: recipe, isNew: false)
            }
        }
    }

    private func row(_ recipe: CosmeticRecipe) -> some View {
        NavigationLink(value: recipe.id) {
            HStack(spacing: 12) {
                if recipe.photoID != nil {
                    PhotoThumbnail(photoID: recipe.photoID, size: 40)
                } else {
                    IconBadge(systemImage: recipe.productType.symbol, size: 40, iconSize: 18)
                }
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
