import BakePlannerCore
import SwiftUI

/// The raw materials by category with what is on the shelf, as on the
/// iPhone, and the shopping list behind the cart. Editing a material and
/// its shelf comes in a later step (docs/careplanner/Android-CremePlanner.md).
struct MaterialListView: View {
    let library: CareLibrary
    @State var search = ""
    @State var showsShoppingList = false
    @Environment(\.colorScheme) var colorScheme

    var shown: [CosmeticMaterial] {
        let text = search.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return library.materials }
        return library.materials.filter { material in
            ([material.name] + material.synonyms + material.inci.map { $0.name }).contains { $0.localizedStandardContains(text) }
        }
    }

    var categories: [CosmeticMaterial.Category] {
        CosmeticMaterial.Category.allCases.filter { category in shown.contains { $0.category == category } }
    }

    var body: some View {
        ZStack {
            WarmBackground()
            List {
                ForEach(categories, id: \.self) { category in
                    Section(category.title) {
                        ForEach(shown.filter { $0.category == category }, id: \.id) { material in
                            NavigationLink {
                                MaterialDetailView(library: library, materialID: material.id)
                            } label: {
                                MaterialRow(library: library, material: material)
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
    }
}

/// A raw material in the list: name, INCI (or that it is missing) and
/// the grams on the shelf, in the warning colour when it runs out.
struct MaterialRow: View {
    let library: CareLibrary
    let material: CosmeticMaterial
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
                let grams = library.shelfGrams[material.id] ?? 0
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
/// drops into grams, the usual share, notes, the shelf and the recipes
/// that use it.
struct MaterialDetailView: View {
    let library: CareLibrary
    let materialID: String
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            WarmBackground()
            if let material = library.materialsByID[materialID] {
                content(material)
                    .navigationTitle(material.name)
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
            let items = library.stockItems(of: material.id)
            if !items.isEmpty {
                Section(String(localized: "Im Vorrat", bundle: .module)) {
                    ForEach(items, id: \.id) { item in
                        row(item.bestBefore.map { date in
                                let day = date.shortDay
                                return String(localized: "haltbar bis \(day /*%@*/)", bundle: .module)
                            } ?? String(localized: "ohne Datum", bundle: .module),
                            CareFormat.grams(item.grams, estimated: false))
                    }
                }
            }
            let notes = material.notes.map { $0.text }
            if !notes.isEmpty {
                Section(String(localized: "Notizen", bundle: .module)) {
                    ForEach(notes, id: \.self) { Text($0) }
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
            }
        }
    }
}
