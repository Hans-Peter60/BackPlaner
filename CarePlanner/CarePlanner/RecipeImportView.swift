//
//  RecipeImportView.swift
//  CarePlanner
//
//  A recipe read in instead of typed: pasted text, a web page loaded on
//  the device, or photographed pages read on the device (only their text
//  goes on). The cloud AI structures it (CareImportClient), the package
//  turns it into recipes (CosmeticImport), and what was found is shown
//  before anything is kept: the recipes, raw materials that are new, the
//  model's remarks and the ingredients without an amount.
//

import BakePlannerCore
import PhotosUI
import SwiftUI

struct RecipeImportView: View {

    enum Source: Hashable { case text, web, photo }

    /// A page handed over by the share sheet or a link, shown under "Webseite".
    var initialURL: URL? = nil
    /// Whether that page is analysed at once: only when it came from the
    /// share sheet — any web page can open cremeplanner://import-web, and
    /// then the address is only filled in.
    var startsAutomatically = false
    /// Called with the kept product, for the editor to open.
    let onImported: (CosmeticRecipe) -> Void

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var source: Source = .text
    @State private var text = ""
    @State private var address = ""
    @State private var photos: [PhotosPickerItem] = []
    @State private var scanning = false
    @State private var reading = false
    @State private var analyzing = false
    @State private var errorMessage: String?
    @State private var result: CosmeticImportResult?
    @State private var task: Task<Void, Never>?

    private static let minimumCharacters = 40

    var body: some View {
        NavigationStack {
            Form {
                if !CareImportClient.isAvailable {
                    Section {
                        Label("Der Rezept-Import ist noch nicht eingerichtet.", systemImage: "wrench.and.screwdriver")
                            .foregroundStyle(Theme.warning)
                    } footer: {
                        Text("Dafür muss CremePlanner im Firebase-Projekt angemeldet sein.")
                    }
                }
                if let result {
                    resultSections(result)
                } else {
                    inputSections
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Rezept importieren")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        task?.cancel()
                        dismiss()
                    }
                }
            }
            .task {
                guard let initialURL, address.isEmpty else { return }
                source = .web
                address = initialURL.absoluteString
                if startsAutomatically, canAnalyze { analyze() }
            }
            // Swiped away or replaced by another hand-off: the analysis stops too.
            .onDisappear { task?.cancel() }
            .sheet(isPresented: $scanning) {
                DocumentScannerView { pages in read(pages) }
                    .ignoresSafeArea()
            }
            .onChange(of: photos) { _, items in
                guard !items.isEmpty else { return }
                Task {
                    var images: [UIImage] = []
                    for item in items {
                        if let data = try? await item.loadTransferable(type: Data.self),
                           let image = PhotoTextReader.downsampled(data, maxPixels: 2000) {
                            images.append(image)
                        }
                    }
                    photos = []
                    read(images)
                }
            }
        }
    }

    // MARK: Input

    @ViewBuilder
    private var inputSections: some View {
        Section {
            Picker("Quelle", selection: $source) {
                Text("Text").tag(Source.text)
                Text("Webseite").tag(Source.web)
                Text("Foto").tag(Source.photo)
            }
            .pickerStyle(.segmented)
        }
        switch source {
        case .text:
            Section {
                TextEditor(text: $text)
                    .frame(minHeight: 220)
            } header: {
                Text("Rezepttext")
            } footer: {
                Text("Zutaten und Zubereitung einfügen, z. B. aus einer Notiz oder E-Mail. Nur dieser Text wird zur Analyse gesendet.")
            }
        case .web:
            Section {
                TextField("https://…", text: $address)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } header: {
                Text("Adresse der Rezeptseite")
            } footer: {
                Text("Die Seite wird auf dem iPhone geladen; nur ihr Text geht zur Analyse.")
            }
        case .photo:
            Section {
                PhotosPicker(selection: $photos, maxSelectionCount: 6, matching: .images) {
                    Label("Fotos auswählen", systemImage: "photo.on.rectangle")
                }
                if DocumentScannerView.isAvailable {
                    Button("Seiten scannen", systemImage: "doc.viewfinder") { scanning = true }
                }
                if reading {
                    ProgressView("Text wird erkannt …")
                }
            } footer: {
                Text("Der Text der Seiten wird auf dem iPhone erkannt und erscheint zum Prüfen unter „Text“. Die Bilder bleiben auf dem Gerät.")
            }
        }
        Section {
            if analyzing {
                HStack {
                    ProgressView()
                    Text("Wird analysiert … das dauert bis zu einer Minute.")
                }
            } else {
                Button("Analysieren", systemImage: "sparkles") { analyze() }
                    .disabled(!canAnalyze)
                    // A Form row keeps its colours when disabled; dim it so it reads as off.
                    .opacity(canAnalyze ? 1 : 0.45)
            }
            if let errorMessage {
                Text(errorMessage).foregroundStyle(Theme.danger)
            }
        }
    }

    private var canAnalyze: Bool {
        guard CareImportClient.isAvailable, !analyzing else { return false }
        switch source {
        case .text, .photo: return text.trimmingCharacters(in: .whitespacesAndNewlines).count >= Self.minimumCharacters
        case .web: return RecipeWebPageLoader.normalizedURL(from: address) != nil
        }
    }

    private func read(_ images: [UIImage]) {
        guard !images.isEmpty else { return }
        reading = true
        Task {
            let recognized = await PhotoTextReader.text(of: images)
            reading = false
            if recognized.isEmpty {
                errorMessage = String(localized: "Auf den Bildern wurde kein Text erkannt.")
            } else {
                text = text.isEmpty ? recognized : text + "\n\n" + recognized
                errorMessage = nil
                source = .text
            }
        }
    }

    private func analyze() {
        errorMessage = nil
        analyzing = true
        let source = source, text = text, address = address
        let materials = library.materials
        let existingRecipes = library.recipes
        task = Task {
            defer { analyzing = false }
            do {
                var body = text
                var url: URL?
                if source == .web, let pageURL = RecipeWebPageLoader.normalizedURL(from: address) {
                    let page = try await RecipeWebPageLoader.load(pageURL)
                    body = page.analysisText
                    url = pageURL
                }
                let analysis = try await CareImportClient.shared.analyze(body, sourceURL: url)
                try Task.checkCancellation()
                let names = CosmeticImport.Names(recipe: String(localized: "Neues Rezept"), block: String(localized: "Zutaten"),
                                                 preservation: String(localized: "Konservierung"),
                                                 intermediate: { String(localized: "Halbfertigprodukt \($0)") },
                                                 intermediateFor: { String(localized: "\($0) für \($1)") })
                result = CosmeticImport.convert(analysis.recipe, materials: materials, existingRecipes: existingRecipes,
                                                source: url?.absoluteString ?? "", names: names)
            } catch is CancellationError {
            } catch let error as CareImportError {
                errorMessage = error.errorDescription
            } catch {
                errorMessage = CareImportError.from(error).errorDescription
            }
        }
    }

    // MARK: Result

    @ViewBuilder
    private func resultSections(_ result: CosmeticImportResult) -> some View {
        Section("Gefunden") {
            ForEach(result.recipes) { recipe in
                Label {
                    VStack(alignment: .leading) {
                        Text(recipe.name).foregroundStyle(Theme.cardTitle)
                        Text(recipe.isIntermediate ? String(localized: "Halbfertigprodukt") : recipe.productType.title)
                            .font(.footnote).foregroundStyle(Theme.subtitle)
                    }
                } icon: {
                    Image(systemName: recipe.productType.symbol)
                }
            }
        }
        if !result.reusedIntermediates.isEmpty {
            Section {
                ForEach(result.reusedIntermediates) { recipe in
                    Label(recipe.name, systemImage: "shippingbox")
                }
            } header: {
                Text("Schon vorhanden")
            } footer: {
                Text("Gleiche Rezeptur wie ein Halbfertigprodukt, das du schon hast; es wird verwendet, samt Vorrat.")
            }
        }
        if !result.newMaterials.isEmpty {
            Section {
                ForEach(result.newMaterials) { material in
                    LabeledContent(material.name, value: material.category.title)
                }
            } header: {
                Text("Neue Rohstoffe")
            } footer: {
                Text("Werden angelegt; Dichte und INCI-Namen unter Rohstoffe ergänzen.")
            }
        }
        if !result.warnings.isEmpty || !result.missingAmounts.isEmpty {
            Section("Bitte prüfen") {
                ForEach(result.warnings, id: \.self) { warning in
                    Label(warning, systemImage: "exclamationmark.triangle").foregroundStyle(Theme.warning)
                }
                ForEach(result.missingAmounts, id: \.self) { name in
                    Label("Ohne Menge: \(name)", systemImage: "questionmark.circle").foregroundStyle(Theme.warning)
                }
            }
        }
        Section {
            Button("Übernehmen und bearbeiten", systemImage: "checkmark") {
                if let product = library.adopt(result) {
                    dismiss()
                    onImported(product)
                }
            }
            Button("Noch einmal", systemImage: "arrow.counterclockwise") { self.result = nil }
        }
    }
}
