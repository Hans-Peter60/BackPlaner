import BakePlannerCore
import SwiftUI

/// The raw materials by category with what is on the shelf, as on the
/// iPhone, and the shopping list behind the cart; "+" for a new one.
struct MaterialListView: View {
    let library: CareLibrary
    @State var search = ""
    @State var showsShoppingList = false
    @State var showsEditor = false
    @State var editorID = UUID()
    @State var newMaterial = CosmeticMaterial(name: "", category: .oil)
    @Environment(\.colorScheme) var colorScheme

    var shown: [CosmeticMaterial] {
        let text = search.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return library.materials }
        return library.materials.filter { material in
            ([material.name] + material.synonyms + material.inci.map { $0.name }).contains { $0.localizedStandardContains(text) }
        }
    }

    var body: some View {
        // Searched and grouped once per redraw (it ran once per category
        // and section on every keystroke); the shelf's grams likewise, not
        // once per row.
        let byCategory = Dictionary(grouping: shown, by: \.category)
        let categories = CosmeticMaterial.Category.allCases.filter { byCategory[$0] != nil }
        let shelf = library.shelfGrams
        return ZStack {
            WarmBackground()
            List {
                ForEach(categories, id: \.self) { category in
                    Section(category.title) {
                        ForEach(byCategory[category] ?? [], id: \.id) { material in
                            NavigationLink {
                                MaterialDetailView(library: library, materialID: material.id)
                            } label: {
                                MaterialRow(library: library, material: material, shelfGrams: shelf[material.id] ?? 0)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .searchable(text: $search, prompt: String(localized: "Name, Synonym oder INCI", bundle: .module))
        .navigationTitle(String(localized: "Rohstoffe", bundle: .module))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    newMaterial = CosmeticMaterial(name: "", category: .oil)
                    editorID = UUID()
                    showsEditor = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(Text(String(localized: "Rohstoff anlegen", bundle: .module)))
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showsShoppingList = true
                } label: {
                    Image(systemName: library.shoppingList.isEmpty ? "cart" : "cart.fill")
                }
                .accessibilityLabel(Text(String(localized: "Einkaufsliste", bundle: .module)))
            }
        }
        .appSheet(isPresented: $showsShoppingList) {
            CareShoppingListView(library: library)
        }
        .appSheet(isPresented: $showsEditor) {
            MaterialEditorView(library: library, material: newMaterial, isNew: true)
                .id(editorID)
        }
    }
}

/// A raw material in the list: name, INCI (or that it is missing) and
/// the grams on the shelf, in the warning colour when it runs out.
struct MaterialRow: View {
    let library: CareLibrary
    let material: CosmeticMaterial
    /// What is on the shelf of it, worked out once for the whole list.
    let shelfGrams: Double
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(material.name)
                    .foregroundStyle(Palette.cardTitle(colorScheme))
                Text(material.inci.isEmpty ? String(localized: "INCI fehlt", bundle: .module)
                                           : material.inci.map { $0.name }.joined(separator: ", "))
                    .font(.footnote)
                    .foregroundStyle(material.inci.isEmpty ? Palette.warning(colorScheme) : Palette.subtitle(colorScheme))
                    .lineLimit(1)
            }
            Spacer()
            let items = library.stockItems(of: material.id)
            if !items.isEmpty {
                let grams = shelfGrams
                let runsOut = items.contains { $0.grams > 0 && PantryShelfLife.of($0.bestBefore).needsAttention }
                Text((runsOut ? "⚠ " : "") + CareFormat.grams(grams, estimated: false))
                    .font(.footnote)
                    .foregroundStyle(grams > 0 && !runsOut ? Palette.subtitle(colorScheme) : Palette.warning(colorScheme))
            }
        }
        .padding(.vertical, 2)
    }
}

/// One raw material: its INCI names, the values that turn spoons and
/// drops into grams, the usual share, notes, the shelf (added and removed
/// right here) and the recipes that use it; "Bearbeiten" for the values.
struct MaterialDetailView: View {
    let library: CareLibrary
    let materialID: String
    @State var showsEditor = false
    @State var editorID = UUID()
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            WarmBackground()
            if let material = library.materialsByID[materialID] {
                content(material)
                    .navigationTitle(material.name)
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button(String(localized: "Bearbeiten", bundle: .module)) {
                                editorID = UUID()
                                showsEditor = true
                            }
                        }
                    }
                    .appSheet(isPresented: $showsEditor) {
                        MaterialEditorView(library: library, material: material, isNew: false) { dismiss() }
                            .id(editorID)
                    }
            } else {
                Text(String(localized: "Rohstoff nicht gefunden", bundle: .module))
                    .foregroundStyle(.secondary)
            }
        }
    }

    func content(_ material: CosmeticMaterial) -> some View {
        List {
            Section {
                row(String(localized: "Kategorie", bundle: .module), material.category.title)
                if !material.synonyms.isEmpty {
                    row(String(localized: "Andere Namen", bundle: .module), material.synonyms.joined(separator: ", "))
                }
            }
            Section(String(localized: "INCI", bundle: .module)) {
                Text(material.inci.isEmpty ? String(localized: "INCI fehlt", bundle: .module)
                                           : material.inci.map { $0.name }.joined(separator: ", "))
                    .foregroundStyle(material.inci.isEmpty ? Palette.warning(colorScheme) : Color.primary)
            }
            Section(String(localized: "Umrechnung", bundle: .module)) {
                row(String(localized: "Dichte (g/ml)", bundle: .module), material.density.map { CareFormat.number($0) } ?? "–")
                row(String(localized: "Schüttgewicht mit Löffel (g/ml)", bundle: .module), material.bulkDensity.map { CareFormat.number($0) } ?? "–")
                row(String(localized: "Tropfen je ml", bundle: .module), material.dropsPerMl.map { CareFormat.number($0) } ?? "–")
            }
            if let range = material.usageRange {
                Section(String(localized: "Üblicher Anteil im Produkt (%)", bundle: .module)) {
                    Text("\(CareFormat.share(range.lowerBound)) – \(CareFormat.share(range.upperBound))")
                }
            }
            if let allergens = material.allergens, !allergens.isEmpty {
                Section(String(localized: "Duftstoff-Allergene", bundle: .module)) {
                    Text(CosmeticAllergens.text(allergens, decimalSeparator: AppSettings.locale.decimalSeparator ?? "."))
                }
            }
            if let range = material.effectivePHRange {
                Section(String(localized: "Wirksam bei pH", bundle: .module)) {
                    Text(CareFormat.range(range))
                }
            }
            if let perGram = material.pricePerGram, let price = material.packPrice, let grams = material.packGrams {
                Section(String(localized: "Preis", bundle: .module)) {
                    row(String(localized: "Packung", bundle: .module), "\(CareFormat.grams(grams, estimated: false)) · \(CareFormat.money(price))")
                    row(String(localized: "je 100 g", bundle: .module), CareFormat.money(perGram * 100))
                }
            }
            MaterialStockSection(library: library, material: material)
            let notes = material.notes.map { $0.text }
            if !notes.isEmpty {
                Section(String(localized: "Notizen", bundle: .module)) {
                    ForEach(keyedRows(notes, "note"), id: \.key) { row in Text(row.text) }
                }
            }
            let users = library.recipes(using: material.id)
            if !users.isEmpty {
                Section(String(localized: "Verwendet in", bundle: .module)) {
                    ForEach(users, id: \.id) { recipe in
                        Text(recipe.name)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
    }

    func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }
}

/// The raw materials to buy, with what is still needed; a line goes once
/// it is bought.
struct CareShoppingListView: View {
    let library: CareLibrary
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                if library.shoppingList.isEmpty {
                    Text(String(localized: "Die Einkaufsliste ist leer.", bundle: .module))
                        .foregroundStyle(.secondary)
                }
                ForEach(library.shoppingList, id: \.id) { entry in
                    HStack {
                        Text(library.materialsByID[entry.materialID]?.name ?? entry.materialID)
                        Spacer()
                        if let grams = entry.grams {
                            Text(CareFormat.grams(grams, estimated: true))
                                .foregroundStyle(.secondary)
                        }
                        Button(String(localized: "Gekauft", bundle: .module)) {
                            library.removeFromShoppingList(materialID: entry.materialID)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Einkaufsliste", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
                if !library.shoppingList.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: CareShoppingEntry.text(library.shoppingList, materials: library.materialsByID)) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(Text(String(localized: "Teilen", bundle: .module)))
                    }
                }
            }
        }
    }
}
