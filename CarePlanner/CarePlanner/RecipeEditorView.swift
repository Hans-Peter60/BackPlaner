//
//  RecipeEditorView.swift
//  CarePlanner
//
//  Writing a recipe down: name and product type, blocks of positions with
//  the amounts as the recipe gives them, ways to preserve, and the steps.
//  Alternatives and replacements a recipe already has are kept and shown;
//  editing them comes with a later step.
//

import BakePlannerCore
import SwiftUI

struct RecipeEditorView: View {

    let isNew: Bool

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CosmeticRecipe
    @State private var pieces: Double

    init(recipe: CosmeticRecipe, isNew: Bool) {
        self.isNew = isNew
        _draft = State(initialValue: recipe)
        _pieces = State(initialValue: recipe.yield?.unit == .piece ? recipe.yield?.amount ?? 0 : 0)
    }

    private var canSave: Bool { !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $draft.name)
                    Picker("Produkttyp", selection: $draft.productType) {
                        ForEach(CosmeticProductType.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    Toggle("Halbfertigprodukt (z. B. Fettphase auf Vorrat)", isOn: $draft.isIntermediate)
                    Stepper(value: $pieces, in: 0...100, step: 1) {
                        Text(pieces > 0 ? String(localized: "Ergibt \(Int(pieces)) Stück") : String(localized: "Ohne Stückzahl"))
                    }
                    if draft.isIntermediate {
                        Stepper(value: Binding(get: { draft.storageLifeDays ?? 365 }, set: { draft.storageLifeDays = $0 }),
                                in: 7...730, step: 7) {
                            Text("Haltbar \(draft.storageLifeDays ?? 365) Tage")
                        }
                    }
                }
                ForEach($draft.blocks) { $block in
                    blockSection($block)
                }
                Section {
                    Button("Baustein hinzufügen", systemImage: "plus.rectangle.on.rectangle") {
                        draft.blocks.append(CosmeticBlock(name: String(localized: "Baustein \(draft.blocks.count + 1)"), positions: []))
                    }
                }
                Section("Konservierung") {
                    ForEach($draft.preservations) { $preservation in
                        preservationRows($preservation)
                    }
                    .onDelete { draft.preservations.remove(atOffsets: $0) }
                    Button("Möglichkeit hinzufügen", systemImage: "plus") {
                        draft.preservations.append(CosmeticPreservation(name: String(localized: "Konservierung"), shelfLifeDays: 90))
                    }
                }
                Section("Herstellung") {
                    ForEach($draft.steps) { $step in
                        stepRows($step)
                    }
                    .onDelete { draft.steps.remove(atOffsets: $0) }
                    .onMove { draft.steps.move(fromOffsets: $0, toOffset: $1) }
                    Button("Schritt hinzufügen", systemImage: "plus") {
                        draft.steps.append(CosmeticStep(text: ""))
                    }
                }
                Section("Notizen") {
                    TextField("Quelle", text: $draft.source)
                    TextField("Notizen", text: $draft.notes, axis: .vertical)
                }
            }
            .navigationTitle(isNew ? "Neues Rezept" : "Rezept bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        draft.yield = pieces > 0 ? CosmeticQuantity(pieces, .piece) : (draft.yield?.unit == .piece ? nil : draft.yield)
                        if !draft.isIntermediate { draft.storageLifeDays = draft.isIntermediate ? draft.storageLifeDays : nil }
                        if library.save(draft) { dismiss() }
                    }
                    .disabled(!canSave)
                }
            }
        }
    }

    // MARK: Blocks

    private func blockSection(_ block: Binding<CosmeticBlock>) -> some View {
        Section {
            TextField("Name des Bausteins", text: block.name)
            Picker("Art", selection: kind(block)) {
                Text("immer").tag(0)
                Text("wahlweise").tag(1)
                Text("zur Wahl").tag(2)
            }
            if case .choice = block.wrappedValue.kind {
                TextField("Gruppe (z. B. Duft)", text: choiceGroup(block))
            }
            if block.wrappedValue.kind == .optional {
                TextField("Bedingung (z. B. bei trockener Haut)", text: block.condition)
            }
            ForEach(block.positions) { $position in
                PositionEditor(position: $position)
            }
            .onDelete { block.wrappedValue.positions.remove(atOffsets: $0) }
            Button("Zutat hinzufügen", systemImage: "plus") {
                let first = library.materials.first?.id ?? ""
                block.wrappedValue.positions.append(.material(first, CosmeticQuantity(1, .gram)))
            }
        } header: {
            HStack {
                Text(block.wrappedValue.name)
                Spacer()
                Button(role: .destructive) {
                    draft.blocks.removeAll { $0.id == block.wrappedValue.id }
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Baustein löschen")
            }
        }
    }

    private func kind(_ block: Binding<CosmeticBlock>) -> Binding<Int> {
        Binding(get: {
            switch block.wrappedValue.kind {
            case .fixed: return 0
            case .optional: return 1
            case .choice: return 2
            }
        }, set: { value in
            switch value {
            case 1: block.wrappedValue.kind = .optional
            case 2: block.wrappedValue.kind = .choice(group: String(localized: "Auswahl"))
            default: block.wrappedValue.kind = .fixed
            }
        })
    }

    private func choiceGroup(_ block: Binding<CosmeticBlock>) -> Binding<String> {
        Binding(get: {
            if case .choice(let group) = block.wrappedValue.kind { return group }
            return ""
        }, set: { block.wrappedValue.kind = .choice(group: $0) })
    }

    // MARK: Preservation

    @ViewBuilder
    private func preservationRows(_ preservation: Binding<CosmeticPreservation>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Name (z. B. Euxyl, Alkohol, ohne)", text: preservation.name)
            Stepper(value: preservation.shelfLifeDays, in: 1...365) {
                Text("Haltbar \(preservation.wrappedValue.shelfLifeDays) Tage")
            }
            Picker("Lagerung", selection: preservation.storage) {
                ForEach([CosmeticPreservation.Storage.room, .fridge, .freezer], id: \.self) { Text($0.title).tag($0) }
            }
            ForEach(preservation.positions) { $position in
                PositionEditor(position: $position)
            }
            Button(preservation.wrappedValue.positions.isEmpty ? "Konservierer hinzufügen" : "Weiteren Konservierer hinzufügen",
                   systemImage: "plus") {
                let preservative = library.materials.first { $0.category == .preservative } ?? library.materials.first
                preservation.wrappedValue.positions.append(.material(preservative?.id ?? "", CosmeticQuantity(1, .drop)))
            }
            .buttonStyle(.borderless)
        }
    }

    // MARK: Steps

    private func stepRows(_ step: Binding<CosmeticStep>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Was ist zu tun?", text: step.text, axis: .vertical)
            Picker("Temperatur", selection: temperatureDirection(step)) {
                Text("keine").tag(0)
                Text("erwärmen auf").tag(1)
                Text("abkühlen auf").tag(2)
            }
            if let temperature = step.wrappedValue.temperature {
                Stepper(value: Binding(get: { temperature.celsius },
                                       set: { step.wrappedValue.temperature?.celsius = $0 }), in: 20...90, step: 5) {
                    Text("\(CareFormat.number(temperature.celsius)) °C")
                }
            }
        }
    }

    private func temperatureDirection(_ step: Binding<CosmeticStep>) -> Binding<Int> {
        Binding(get: {
            switch step.wrappedValue.temperature?.direction {
            case .heatTo: return 1
            case .coolTo: return 2
            case nil: return 0
            }
        }, set: { value in
            switch value {
            case 1: step.wrappedValue.temperature = .init(step.wrappedValue.temperature?.celsius ?? 70, .heatTo)
            case 2: step.wrappedValue.temperature = .init(step.wrappedValue.temperature?.celsius ?? 30, .coolTo)
            default: step.wrappedValue.temperature = nil
            }
        })
    }
}

/// One position: what goes in (a raw material or an intermediate), how
/// much, in which unit, and whether only when chosen.
struct PositionEditor: View {

    @Binding var position: CosmeticPosition
    @Environment(CareLibrary.self) private var library

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Picker("Zutat", selection: content) {
                ForEach(library.materials) { Text($0.name).tag("m:" + $0.id) }
                if !library.intermediates.isEmpty {
                    Divider()
                    ForEach(library.intermediates) { Text($0.name).tag("r:" + $0.id) }
                }
            }
            HStack {
                TextField("Menge", value: $position.quantity.amount, format: .number)
                    .keyboardType(.decimalPad)
                    .frame(maxWidth: 80)
                Text(verbatim: "–").foregroundStyle(Theme.subtitle)
                TextField("bis", value: $position.quantity.amountMax, format: .number)
                    .keyboardType(.decimalPad)
                    .frame(maxWidth: 80)
                Picker("Einheit", selection: $position.quantity.unit) {
                    ForEach(CosmeticQuantity.Unit.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                .labelsHidden()
            }
            Toggle("ca.", isOn: $position.quantity.approximate)
            Toggle("nur wenn gewählt", isOn: $position.optional)
            if position.optional {
                TextField("Bedingung", text: $position.condition)
            }
            if !position.alternatives.isEmpty {
                Text("\(position.alternatives.count) Alternativen")
                    .font(.footnote).foregroundStyle(Theme.subtitle)
            }
        }
    }

    private var content: Binding<String> {
        Binding(get: {
            switch position.content {
            case .material(let id): return "m:" + id
            case .intermediate(let id): return "r:" + id
            }
        }, set: { tag in
            let id = String(tag.dropFirst(2))
            position.content = tag.hasPrefix("r:") ? .intermediate(recipeID: id) : .material(id: id)
        })
    }
}
