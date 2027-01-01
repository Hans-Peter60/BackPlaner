//
//  MaterialListView.swift
//  CarePlanner
//
//  The raw materials by category with what is on the shelf, the shopping
//  list, and the editor for one: the bottles and bags on the shelf, the
//  values that turn spoons and drops into grams, the INCI names for the
//  label, the usual share for the hints, and notes shown wherever it is used.
//

import BakePlannerCore
import SwiftUI

struct MaterialListView: View {

    @Environment(CareLibrary.self) private var library
    @State private var editing: CosmeticMaterial?
    @State private var search = ""
    @State private var showsShoppingList = false
    /// A material that cannot go because recipes use it.
    @State private var inUse: CosmeticMaterial?

    private var shown: [CosmeticMaterial] {
        let text = search.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return library.materials }
        return library.materials.filter { material in
            ([material.name] + material.synonyms + material.inci.map(\.name)).contains { $0.localizedStandardContains(text) }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(CosmeticMaterial.Category.allCases, id: \.self) { category in
                    let materials = shown.filter { $0.category == category }
                    if !materials.isEmpty {
                        Section(category.title) {
                            ForEach(materials) { material in
                                Button { editing = material } label: { row(material) }
                                    .swipeActions {
                                        // Not a destructive role: a cancelled question would leave a gap.
                                        Button {
                                            if library.recipes(using: material.id).isEmpty {
                                                library.deleteMaterial(id: material.id)
                                            } else {
                                                inUse = material
                                            }
                                        } label: {
                                            Label("Löschen", systemImage: "trash")
                                        }
                                        .tint(Theme.danger)
                                    }
                            }
                        }
                    }
                }
            }
            .clearScrollBackground()
            .warmBackground()
            .navigationTitle("Rohstoffe")
            .searchable(text: $search, prompt: "Name, Synonym oder INCI")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showsShoppingList = true } label: {
                        Label("Einkaufsliste", systemImage: library.shoppingList.isEmpty ? "cart" : "cart.fill")
                    }
                    .badge(library.shoppingList.count)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button { editing = CosmeticMaterial(name: "", category: .oil) } label: {
                        Label("Rohstoff anlegen", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $editing) { material in
                MaterialEditorView(material: material)
            }
            .sheet(isPresented: $showsShoppingList) {
                ShoppingListView()
            }
            .alert("Rohstoff wird verwendet", isPresented: Binding(get: { inUse != nil }, set: { if !$0 { inUse = nil } }),
                   presenting: inUse) { material in
                Button("Zusammenführen …") { editing = material }
                Button("Abbrechen", role: .cancel) { }
            } message: { material in
                let names = library.recipes(using: material.id).map(\.name).formatted(.list(type: .and))
                Text("„\(material.name)“ steht in \(names). Führe ihn mit einem anderen Rohstoff zusammen; die Rezepte verwenden dann den anderen.")
            }
        }
    }

    private func row(_ material: CosmeticMaterial) -> some View {
        HStack(spacing: 12) {
            IconBadge(systemImage: material.category.symbol, size: 36, iconSize: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(material.name).foregroundStyle(Theme.cardTitle)
                Text(material.inci.isEmpty ? String(localized: "INCI fehlt") : material.inci.map(\.name).joined(separator: ", "))
                    .font(.footnote)
                    .foregroundStyle(material.inci.isEmpty ? Theme.warning : Theme.subtitle)
                    .lineLimit(1)
            }
            Spacer()
            let items = library.stockItems(of: material.id)
            if !items.isEmpty {
                let grams = library.shelfGrams[material.id] ?? 0
                let runsOut = items.contains { $0.grams > 0 && PantryShelfLife.of($0.bestBefore).needsAttention }
                Label {
                    Text(CareFormat.grams(grams, estimated: false))
                } icon: {
                    if runsOut { Image(systemName: "exclamationmark.triangle") }
                }
                .font(.footnote.monospacedDigit())
                .foregroundStyle(grams > 0 && !runsOut ? Theme.subtitle : Theme.warning)
            }
        }
    }
}

struct MaterialEditorView: View {

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CosmeticMaterial
    @State private var synonyms: String
    @State private var inci: String
    @State private var allergens: String
    @State private var handling: String
    /// The pack size as typed and whether it is in millilitres (kept as grams).
    @State private var packAmount: Double?
    @State private var packInMl = false
    /// The material as it came in, to tell whether a swipe down would lose something.
    private let original: CosmeticMaterial

    init(material: CosmeticMaterial) {
        original = material
        _draft = State(initialValue: material)
        _synonyms = State(initialValue: material.synonyms.joined(separator: ", "))
        _inci = State(initialValue: material.inci.map(\.name).joined(separator: ", "))
        _allergens = State(initialValue: CosmeticAllergens.text(material.allergens ?? [], decimalSeparator: Locale.current.decimalSeparator ?? "."))
        _packAmount = State(initialValue: material.packGrams)
        _handling = State(initialValue: material.notes.filter { $0.kind == .handling }.map(\.text).joined(separator: "\n"))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $draft.name)
                    Picker("Kategorie", selection: $draft.category) {
                        ForEach(CosmeticMaterial.Category.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    TextField("Andere Namen, durch Komma getrennt", text: $synonyms)
                }
                Section {
                    TextField("INCI-Namen, durch Komma getrennt", text: $inci, axis: .vertical)
                    if inci.trimmingCharacters(in: .whitespaces).isEmpty, let known = CosmeticInciCatalog.suggestion(for: draft.name) {
                        Button {
                            takeSuggestion(known)
                        } label: {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Vorschlag übernehmen").font(.subheadline.weight(.semibold))
                                    Text(known.inci.joined(separator: ", ")).font(.footnote).foregroundStyle(Theme.subtitle)
                                }
                            } icon: {
                                Image(systemName: "text.magnifyingglass")
                            }
                        }
                    }
                } header: {
                    Text("INCI")
                } footer: {
                    Text("Wie auf dem Etikett des Rohstoffs; bei Mischungen alle Namen in der Reihenfolge des Etiketts.")
                }
                Section {
                    TextField("Allergene mit Anteil, z. B. Linalool 30 %, Limonene 0,5 %", text: $allergens, axis: .vertical)
                } header: {
                    Text("Duftstoff-Allergene")
                } footer: {
                    Text("Die 26 deklarationspflichtigen Duftstoffe der EU (Linalool, Limonene, Citral, Geraniol …) mit ihrem Anteil am Rohstoff, aus dem Datenblatt. Übersteigen sie im Produkt die Schwelle, stehen sie auf dem Etikett.")
                }
                if draft.category == .preservative {
                    Section {
                        numberRow("von", phBound(\.lowerBound))
                        numberRow("bis", phBound(\.upperBound))
                    } header: {
                        Text("Wirksam bei pH")
                    } footer: {
                        Text("Die Rezeptseite warnt, wenn der Ziel-pH eines Rezepts außerhalb liegt.")
                    }
                }
                if draft.takesHLB {
                    Section {
                        numberRow(draft.isOilPhase ? "Erforderlicher HLB" : "HLB-Wert", $draft.hlb)
                    } header: {
                        Text("HLB")
                    } footer: {
                        Text(draft.isOilPhase
                             ? "Der HLB, den eine Öl-in-Wasser-Emulsion mit diesem Rohstoff braucht (z. B. Jojobaöl 6,5). Damit prüft die Rezeptseite die Emulgatoren."
                             : "Vom Datenblatt des Emulgators. Damit prüft die Rezeptseite, ob die Emulgatoren zu den Ölen passen.")
                    }
                }
                Section {
                    numberRow("Dichte (g/ml)", $draft.density)
                    numberRow("Schüttgewicht mit Löffel (g/ml)", $draft.bulkDensity)
                    numberRow("Tropfen je ml", $draft.dropsPerMl)
                } header: {
                    Text("Umrechnung")
                } footer: {
                    Text("Leer lassen für Schätzwerte der Kategorie; dann steht ≈ vor den Gramm.")
                }
                Section("Üblicher Anteil im Produkt (%)") {
                    numberRow("von", percent(\.lowerBound))
                    numberRow("bis", percent(\.upperBound))
                }
                Section {
                    LabeledContent("Preis je Packung (\(CareFormat.currencySymbol))") {
                        TextField("Preis", value: $draft.packPrice, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .labelsHidden()
                    }
                    LabeledContent("Packungsinhalt") {
                        HStack {
                            TextField("Menge", value: $packAmount, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .labelsHidden()
                            Picker("Einheit", selection: $packInMl) {
                                Text(verbatim: "g").tag(false)
                                Text(verbatim: "ml").tag(true)
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .frame(width: 100)
                        }
                    }
                } header: {
                    Text("Preis")
                } footer: {
                    Text("Daraus rechnet die Rezeptseite, was ein Ansatz kostet. Milliliter werden über die Dichte in Gramm umgerechnet.")
                }
                MaterialStockSection(material: draft)
                if library.materialsByID[draft.id] != nil {
                    MaterialMergeSection(material: draft) { dismiss() }
                }
                Section {
                    Toggle("Macht das Produkt anfälliger (z. B. Lecithin)", isOn: $draft.makesProductSensitive)
                    TextField("Verarbeitung (z. B. vorher erwärmen)", text: $handling, axis: .vertical)
                }
            }
            .navigationTitle(draft.name.isEmpty ? String(localized: "Neuer Rohstoff") : draft.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        if library.save(finished()) { dismiss() }
                    }
                    .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .interactiveDismissDisabled(finished() != original)
        }
    }

    private func numberRow(_ title: LocalizedStringKey, _ value: Binding<Double?>) -> some View {
        LabeledContent(title) {
            TextField(title, value: value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .labelsHidden()
        }
    }

    /// One end of the usage range, in percent.
    private func percent(_ end: KeyPath<ClosedRange<Double>, Double>) -> Binding<Double?> {
        Binding(get: { draft.usageRange.map { $0[keyPath: end] * 100 } },
                set: { value in
                    let current = draft.usageRange ?? 0...0
                    var low = current.lowerBound, high = current.upperBound
                    if end == \ClosedRange<Double>.lowerBound { low = (value ?? 0) / 100 } else { high = (value ?? 0) / 100 }
                    draft.usageRange = (value == nil && (low == 0 || high == 0)) ? nil : min(low, high)...max(low, high)
                })
    }

    /// What the catalog knows about the name: INCI names, and the
    /// allergens, density and category where the draft has none yet.
    private func takeSuggestion(_ known: CosmeticInciCatalog.Entry) {
        inci = known.inci.joined(separator: ", ")
        if allergens.isEmpty, let list = known.allergens, !list.isEmpty {
            allergens = CosmeticAllergens.text(list, decimalSeparator: Locale.current.decimalSeparator ?? ".")
        }
        if draft.density == nil { draft.density = known.density }
        if draft.category == .other { draft.category = known.category }
    }

    /// One end of the preservative's pH range.
    private func phBound(_ end: KeyPath<ClosedRange<Double>, Double>) -> Binding<Double?> {
        Binding(get: { draft.effectivePHRange.map { $0[keyPath: end] } },
                set: { value in
                    let current = draft.effectivePHRange ?? 0...0
                    var low = current.lowerBound, high = current.upperBound
                    if end == \ClosedRange<Double>.lowerBound { low = value ?? 0 } else { high = value ?? 0 }
                    draft.effectivePHRange = (low == 0 && high == 0) ? nil : min(low, high)...max(low, high)
                })
    }

    private func finished() -> CosmeticMaterial {
        var material = draft
        func list(_ text: String) -> [String] {
            text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        }
        material.synonyms = list(synonyms)
        let parsedAllergens = CosmeticAllergens.parse(allergens)
        // Nil stays nil while nothing was typed, so a later build's starter values can still fill it.
        material.allergens = parsedAllergens.isEmpty ? (material.allergens == nil ? nil : []) : parsedAllergens
        if material.category != .preservative { material.effectivePHRange = nil }
        if !material.takesHLB { material.hlb = nil }
        if let amount = packAmount, amount > 0 {
            material.packGrams = packInMl ? material.grams(ofMilliliters: amount) : amount
        } else {
            material.packGrams = nil
        }
        let names = list(inci)
        // Shares the starter data or an earlier edit gave stay with their names.
        material.inci = names.map { name in material.inci.first { $0.name == name } ?? .init(name) }
        let others = material.notes.filter { $0.kind != .handling }
        let text = handling.trimmingCharacters(in: .whitespacesAndNewlines)
        material.notes = (text.isEmpty ? [] : [.init(.handling, text)]) + others
        return material
    }
}

/// The bottles and bags of one material on the shelf, kept as soon as they
/// are added or changed (not with the material's "Sichern").
struct MaterialStockSection: View {

    let material: CosmeticMaterial

    @Environment(CareLibrary.self) private var library
    @State private var amount: Double?
    @State private var unit: CosmeticQuantity.Unit = .gram
    @State private var hasDate = false
    @State private var bestBefore = Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now

    var body: some View {
        Section {
            ForEach(library.stockItems(of: material.id)) { item in
                HStack {
                    Text(CareFormat.grams(item.grams, estimated: false)).monospacedDigit()
                    Spacer()
                    if let date = item.bestBefore {
                        Text("bis \(date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.footnote)
                            .foregroundStyle(PantryShelfLife.of(date).needsAttention ? Theme.warning : Theme.subtitle)
                    }
                }
                .swipeActions {
                    Button(role: .destructive) { library.deleteStockItem(id: item.id) } label: {
                        Label("Löschen", systemImage: "trash")
                    }
                }
            }
            HStack {
                TextField("Menge", value: $amount, format: .number)
                    .keyboardType(.decimalPad)
                Picker("Einheit", selection: $unit) {
                    ForEach([CosmeticQuantity.Unit.gram, .milliliter], id: \.self) { Text($0.label).tag($0) }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
                .frame(maxWidth: 120)
            }
            Toggle("Mit Haltbarkeitsdatum", isOn: $hasDate)
            if hasDate {
                DatePicker("Haltbar bis", selection: $bestBefore, displayedComponents: .date)
            }
            Button("In den Vorrat", systemImage: "shippingbox") { add() }
                .disabled((amount ?? 0) <= 0 || material.name.trimmingCharacters(in: .whitespaces).isEmpty)
        } header: {
            Text("Vorrat")
        } footer: {
            Text("Nur Rohstoffe mit Vorrat werden beim Herstellen abgebucht und als fehlend gemeldet.")
        }
    }

    private func add() {
        guard let amount, amount > 0 else { return }
        // A new material is kept first, so its shelf has something to point at.
        if library.materialsByID[material.id] == nil { library.save(material) }
        let grams = CosmeticQuantityConverter.grams(of: CosmeticQuantity(amount, unit), material)?.grams ?? amount
        if library.save(CosmeticStockItem(materialID: material.id, grams: grams, bestBefore: hasDate ? bestBefore : nil)) {
            self.amount = nil
        }
    }
}

/// The raw materials to buy, to tick off or to share.
struct ShoppingListView: View {

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if library.shoppingList.isEmpty {
                    ContentUnavailableView("Nichts einzukaufen", systemImage: "cart",
                                           description: Text("Was einer Charge fehlt, kommt von der Rezeptseite hierher."))
                }
                ForEach(library.shoppingList) { entry in
                    HStack {
                        Button { library.removeFromShoppingList(materialID: entry.materialID) } label: {
                            Image(systemName: "circle")
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Erledigt")
                        Text(library.materialsByID[entry.materialID]?.name ?? entry.materialID)
                        Spacer()
                        if let grams = entry.grams {
                            Text(CareFormat.grams(grams, estimated: true)).foregroundStyle(Theme.subtitle)
                        }
                    }
                    .swipeActions {
                        Button { library.removeFromShoppingList(materialID: entry.materialID) } label: {
                            Label("Erledigt", systemImage: "checkmark")
                        }
                        .tint(Theme.good)
                    }
                }
            }
            .navigationTitle("Einkaufsliste")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
                if !library.shoppingList.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        ShareLink(item: CareShoppingEntry.text(library.shoppingList, materials: library.materialsByID)) {
                            Label("Teilen", systemImage: "square.and.arrow.up")
                        }
                    }
                }
            }
        }
    }
}

/// Lets this material go up in another one: for duplicates such as
/// "abgekochtes Wasser" next to "Wasser (abgekocht)" after an import.
struct MaterialMergeSection: View {

    let material: CosmeticMaterial
    let onMerged: () -> Void

    @Environment(CareLibrary.self) private var library
    @State private var targetID = ""
    @State private var confirming = false

    /// The other materials, those of the same category first.
    private var candidates: [CosmeticMaterial] {
        let others = library.materials.filter { $0.id != material.id }
        return others.filter { $0.category == material.category } + others.filter { $0.category != material.category }
    }

    var body: some View {
        Section {
            Picker("Mit", selection: $targetID) {
                Text("bitte wählen").tag("")
                ForEach(candidates) { Text($0.name).tag($0.id) }
            }
            Button("Zusammenführen", systemImage: "arrow.triangle.merge") { confirming = true }
                .disabled(targetID.isEmpty)
                .opacity(targetID.isEmpty ? 0.45 : 1)
                .confirmationDialog("Zusammenführen?", isPresented: $confirming, titleVisibility: .visible) {
                    Button("Zusammenführen") {
                        if library.mergeMaterial(material.id, into: targetID) { onMerged() }
                    }
                } message: {
                    Text("„\(material.name)“ geht in „\(library.materialsByID[targetID]?.name ?? "")“ auf: Rezepte und Vorrat werden übernommen, der Name bleibt als Synonym.")
                }
        } header: {
            Text("Zusammenführen")
        } footer: {
            let count = library.recipes(using: material.id).count
            Text(count == 0 ? String(localized: "Für doppelte Rohstoffe, z. B. nach einem Import.")
                            : String(localized: "Für doppelte Rohstoffe, z. B. nach einem Import. Verwendet in \(count) Rezepten."))
        }
    }
}
