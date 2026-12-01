//
//  MaterialListView.swift
//  CarePlanner
//
//  The raw materials by category, and the editor for one: the values that
//  turn spoons and drops into grams, the INCI names for the label, the
//  usual share for the hints, and notes shown wherever it is used.
//

import BakePlannerCore
import SwiftUI

struct MaterialListView: View {

    @Environment(CareLibrary.self) private var library
    @State private var editing: CosmeticMaterial?
    @State private var search = ""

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
                                        if library.recipes(using: material.id).isEmpty {
                                            Button(role: .destructive) { library.deleteMaterial(id: material.id) } label: {
                                                Label("Löschen", systemImage: "trash")
                                            }
                                        }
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
                ToolbarItem(placement: .primaryAction) {
                    Button { editing = CosmeticMaterial(name: "", category: .oil) } label: {
                        Label("Rohstoff anlegen", systemImage: "plus")
                    }
                }
            }
            .sheet(item: $editing) { material in
                MaterialEditorView(material: material)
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
        }
    }
}

struct MaterialEditorView: View {

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CosmeticMaterial
    @State private var synonyms: String
    @State private var inci: String
    @State private var handling: String

    init(material: CosmeticMaterial) {
        _draft = State(initialValue: material)
        _synonyms = State(initialValue: material.synonyms.joined(separator: ", "))
        _inci = State(initialValue: material.inci.map(\.name).joined(separator: ", "))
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
                } header: {
                    Text("INCI")
                } footer: {
                    Text("Wie auf dem Etikett des Rohstoffs; bei Mischungen alle Namen in der Reihenfolge des Etiketts.")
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

    private func finished() -> CosmeticMaterial {
        var material = draft
        func list(_ text: String) -> [String] {
            text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        }
        material.synonyms = list(synonyms)
        let names = list(inci)
        // Shares the starter data or an earlier edit gave stay with their names.
        material.inci = names.map { name in material.inci.first { $0.name == name } ?? .init(name) }
        let others = material.notes.filter { $0.kind != .handling }
        let text = handling.trimmingCharacters(in: .whitespacesAndNewlines)
        material.notes = (text.isEmpty ? [] : [.init(.handling, text)]) + others
        return material
    }
}
