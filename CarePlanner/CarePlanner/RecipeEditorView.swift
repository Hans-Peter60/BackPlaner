//
//  RecipeEditorView.swift
//  CarePlanner
//
//  Writing a recipe down: name and product type, blocks of positions with
//  the amounts as the recipe gives them, ways to preserve, and the steps.
//  Each position and step is one compact row; the rest of it (alternatives,
//  conditions, dosing rule, replacement; temperature, waits, order, tips)
//  is on its own page behind the row (RecipeEditorParts.swift).
//

import BakePlannerCore
import SwiftUI

struct RecipeEditorView: View {

    let isNew: Bool

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CosmeticRecipe
    @State private var pieces: Double
    /// The recipe as it came in, to tell a photo chosen here from the kept one.
    private let original: CosmeticRecipe
    @State private var tagText: String
    /// Changed on another device while this editor was open.
    @State private var changedElsewhere = false
    @State private var proOffer: CareProOffer?

    init(recipe: CosmeticRecipe, isNew: Bool) {
        self.isNew = isNew
        self.original = recipe
        _draft = State(initialValue: recipe)
        _tagText = State(initialValue: recipe.tags.joined(separator: ", "))
        _pieces = State(initialValue: recipe.yield?.unit == .piece ? recipe.yield?.amount ?? 0 : 0)
    }

    private var canSave: Bool { !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Something typed that a swipe down would throw away.
    private var isDirty: Bool { draft != original || tagText != original.tags.joined(separator: ", ") }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            Form {
                Section {
                    TextField("Name", text: $draft.name)
                    Picker("Produkttyp", selection: $draft.productType) {
                        ForEach(CosmeticProductType.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    Toggle("Halbfertigprodukt (z. B. Fettphase auf Vorrat)", isOn: Binding(
                        get: { draft.isIntermediate },
                        set: { draft.isIntermediate = $0; if $0 { draft.isFragranceBlend = false } }))
                    Toggle("Duftmischung zum Einsetzen in andere Rezepte", isOn: Binding(
                        get: { draft.isFragranceBlend },
                        set: { on in
                            if on, !CarePro.shared.isUnlocked(.fragranceBlends) {
                                proOffer = CareProOffer(feature: .fragranceBlends)
                                return
                            }
                            draft.isFragranceBlend = on
                            // Essential oils without water: no preservation, no target pH.
                            if on { draft.isIntermediate = false; draft.productType = .anhydrous }
                        }))
                    Stepper(value: $pieces, in: 0...100, step: 1) {
                        Text(pieces > 0 ? String(localized: "Ergibt \(Int(pieces)) Stück") : String(localized: "Ohne Stückzahl"))
                    }
                    if draft.isIntermediate {
                        Stepper(value: Binding(get: { draft.storageLifeDays ?? 365 }, set: { draft.storageLifeDays = $0 }),
                                in: 7...730, step: 7) {
                            Text("Haltbar \(draft.storageLifeDays ?? 365) Tage")
                        }
                    }
                } footer: {
                    if draft.isFragranceBlend {
                        Text("Die Mengen gelten für 100 g Produkt. Im Editor eines anderen Rezepts setzt „Duftmischung einsetzen“ sie passend zu dessen Größe ein.")
                    }
                }
                percentSection
                ForEach($draft.blocks) { $block in
                    blockSection($block)
                }
                Section {
                    Button("Baustein hinzufügen", systemImage: "plus.rectangle.on.rectangle") {
                        draft.blocks.append(CosmeticBlock(name: String(localized: "Baustein \(draft.blocks.count + 1)"), positions: []))
                    }
                    let blends = CosmeticFragranceBlend.blends(in: library.recipes).filter { $0.id != draft.id }
                    if !draft.isFragranceBlend, !blends.isEmpty {
                        Menu {
                            ForEach(blends) { blend in
                                Button(blend.name) {
                                    withCarePro(.fragranceBlends, offer: $proOffer) {
                                        CosmeticFragranceBlend.insert(blend, into: &draft, materials: library.materialsByID, recipes: library.recipesByID)
                                    }
                                }
                            }
                        } label: {
                            Label("Duftmischung einsetzen", systemImage: "drop")
                        }
                    }
                }
                ForEach($draft.preservations) { $preservation in
                    preservationSection($preservation)
                }
                Section {
                    Button("Möglichkeit hinzufügen", systemImage: "plus") {
                        draft.preservations.append(CosmeticPreservation(name: String(localized: "Konservierung"), shelfLifeDays: 90))
                    }
                } header: {
                    Text("Konservierung")
                } footer: {
                    Text("Jede Möglichkeit mit eigener Haltbarkeit, z. B. Euxyl 3 Monate, Alkohol 6 Wochen, ohne 1 Woche im Kühlschrank.")
                }
                Section("Herstellung") {
                    ForEach($draft.steps) { $step in
                        NavigationLink {
                            StepEditorView(step: $step, earlierSteps: steps(before: step.id), positions: stepPositions)
                        } label: {
                            StepSummary(step: step)
                        }
                    }
                    .onDelete { draft.steps.remove(atOffsets: $0) }
                    .onMove { draft.steps.move(fromOffsets: $0, toOffset: $1) }
                    Button("Schritt hinzufügen", systemImage: "plus.circle") {
                        draft.steps.append(CosmeticStep(text: ""))
                    }
                }
                Section("Foto") {
                    PhotoField(photoID: draft.photoID) { id in
                        // A photo replaced in the editor goes when the old one is no longer kept.
                        if draft.photoID != original.photoID { CarePhotoStore.delete(draft.photoID) }
                        draft.photoID = id
                    }
                }
                Section {
                    TextField("z. B. Gesicht, Winter, Geschenk", text: $tagText)
                } header: {
                    Text("Schlagworte")
                } footer: {
                    Text("Durch Komma getrennt; die Rezeptliste filtert danach.")
                }
                Section("Notizen") {
                    TextField("Quelle", text: $draft.source)
                    TextField("Notizen", text: $draft.notes, axis: .vertical)
                }
            }
            .navigationTitle(isNew ? "Neues Rezept" : "Bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") {
                        if draft.photoID != original.photoID { CarePhotoStore.delete(draft.photoID) }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        // Changed on the iPad meanwhile: ask before writing over it.
                        if !isNew, let current = library.recipe(id: original.id), current != original {
                            changedElsewhere = true
                        } else {
                            keep()
                        }
                    }
                    .disabled(!canSave)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .careProPaywall($proOffer)
            .keyboardDoneButton()
            .interactiveDismissDisabled(isDirty)
            .onChange(of: draft) { _, recipe in
                // In percent, whatever changed (a position added, a material
                // swapped) leaves the rest to the filler again.
                guard recipe.percentBaseGrams != nil, CarePro.shared.isUnlocked(.percentFormula) else { return }
                var filled = recipe
                CosmeticPercentFormula.fill(&filled, materials: library.materialsByID, recipes: library.recipesByID)
                if filled != recipe { draft = filled }
            }
            .alert("Inzwischen geändert", isPresented: $changedElsewhere) {
                Button("Meine Fassung sichern") { keep() }
                Button("Andere Fassung behalten", role: .cancel) {
                    if draft.photoID != original.photoID { CarePhotoStore.delete(draft.photoID) }
                    dismiss()
                }
            } message: {
                Text("Das Rezept wurde auf einem anderen Gerät geändert, während du es bearbeitet hast.")
            }
            #if DEBUG
            .task {
                // The store picture of the percent formula starts at its section.
                guard CareDemoData.screen == .percent else { return }
                try? await Task.sleep(for: .milliseconds(600))
                proxy.scrollTo("percent", anchor: .top)
            }
            #endif
            }
        }
    }

    private func keep() {
        draft.yield = pieces > 0 ? CosmeticQuantity(pieces, .piece) : (draft.yield?.unit == .piece ? nil : draft.yield)
        if !draft.isIntermediate { draft.storageLifeDays = nil }
        draft.tags = CosmeticRecipeFilter.parseTags(tagText)
        draft = draft.normalized
        if library.save(draft) {
            if original.photoID != draft.photoID { CarePhotoStore.delete(original.photoID) }
            dismiss()
        }
    }

    // MARK: Percent

    /// The recipe for the position rows to work in percent, nil when it is
    /// written in amounts – or when Pro is locked: then the rows show grams.
    private var formula: Binding<CosmeticRecipe>? {
        draft.percentBaseGrams == nil || !CarePro.shared.isUnlocked(.percentFormula) ? nil : $draft
    }

    @ViewBuilder private var percentSection: some View {
        if CarePro.shared.isUnlocked(.percentFormula) {
            percentControls
        } else {
            // Locked: the amounts stay as grams; a recipe written in percent
            // elsewhere keeps its batch size for when Pro comes back.
            Section {
                CareProLockedRow(feature: .percentFormula, offer: $proOffer)
            }
        }
    }

    private var percentControls: some View {
        Section {
            Toggle("Rezeptur in Prozent", isOn: Binding(
                get: { draft.percentBaseGrams != nil },
                set: { on in
                    draft = on ? CosmeticPercentFormula.start(draft, materials: library.materialsByID, recipes: library.recipesByID)
                        : CosmeticPercentFormula.stop(draft)
                }))
                .id("percent")
            if let base = draft.percentBaseGrams {
                HStack {
                    Text("Ansatzgröße in Gramm")
                    Spacer()
                    TextField("Gramm", value: Binding(
                        get: { base },
                        set: { CosmeticPercentFormula.setBase($0, in: &draft, materials: library.materialsByID, recipes: library.recipesByID) }),
                              format: .number.precision(.fractionLength(0...2)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 100)
                }
                Picker("Rest auffüllen mit", selection: Binding(
                    get: { CosmeticPercentFormula.fillerID(of: draft) ?? "" },
                    set: { CosmeticPercentFormula.setFiller($0.isEmpty ? nil : $0, in: &draft,
                                                            materials: library.materialsByID, recipes: library.recipesByID) })) {
                    Text("nichts").tag("")
                    ForEach(fillerChoices) { Text($0.name).tag($0.id) }
                }
                if let sum = CosmeticPercentFormula.sum(of: draft, materials: library.materialsByID, recipes: library.recipesByID) {
                    LabeledContent("Summe", value: CareFormat.percent(sum))
                        .foregroundStyle(abs(sum - 100) < 0.05 ? Theme.subtitle : Color.red)
                }
            }
        } footer: {
            Text("Jede Menge als Anteil der Ansatzgröße. Die Zutat für den Rest, meist Wasser, bekommt, was bis 100 % fehlt. Die Summe zählt die erste Konservierung mit; gespeichert wird in Gramm.")
        }
    }

    /// What can fill the rest: the raw materials of the blocks that are always used.
    private var fillerChoices: [PositionChoice] {
        let materials = library.materialsByID, recipes = library.recipesByID
        return draft.blocks.flatMap(\.positions).filter { CosmeticPercentFormula.canFill($0, in: draft) }
            .map { PositionChoice(id: $0.id, name: CareFormat.name(of: $0.content, materials: materials, recipes: recipes)) }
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
                PositionRow(position: $position, replaceable: [], formula: formula)
            }
            .onDelete { block.wrappedValue.positions.remove(atOffsets: $0) }
            Button("Zutat hinzufügen", systemImage: "plus.circle") {
                let first = library.materials.first?.id ?? ""
                block.wrappedValue.positions.append(.material(first, CosmeticQuantity(1, .gram)))
            }
        } header: {
            HStack {
                Text("Baustein")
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

    /// One way to preserve as its own section, one control per row.
    private func preservationSection(_ preservation: Binding<CosmeticPreservation>) -> some View {
        Section {
            TextField("Name (z. B. Euxyl, Alkohol, ohne)", text: preservation.name)
            Stepper(value: preservation.shelfLifeDays, in: 1...365) {
                Text("Haltbar \(preservation.wrappedValue.shelfLifeDays) Tage")
            }
            Picker("Lagerung", selection: preservation.storage) {
                ForEach([CosmeticPreservation.Storage.room, .fridge, .freezer], id: \.self) { Text($0.title).tag($0) }
            }
            ForEach(preservation.positions) { $position in
                PositionRow(position: $position, replaceable: basePositions, formula: formula)
            }
            .onDelete { preservation.wrappedValue.positions.remove(atOffsets: $0) }
            Button(preservation.wrappedValue.positions.isEmpty ? "Konservierer hinzufügen" : "Weiteren Konservierer hinzufügen",
                   systemImage: "plus") {
                let preservative = library.materials.first { $0.category == .preservative } ?? library.materials.first
                preservation.wrappedValue.positions.append(.material(preservative?.id ?? "", CosmeticQuantity(1, .drop)))
            }
        } header: {
            HStack {
                Text("Konservierung")
                Spacer()
                Button(role: .destructive) {
                    draft.preservations.removeAll { $0.id == preservation.wrappedValue.id }
                } label: {
                    Image(systemName: "trash")
                }
                .accessibilityLabel("Möglichkeit löschen")
            }
        }
    }

    // MARK: Helpers

    /// The positions of the blocks, alternatives included, by name: what a
    /// replacement can take from and a step can add.
    private var basePositions: [PositionChoice] {
        let materials = library.materialsByID, recipes = library.recipesByID
        return draft.blocks.flatMap { block in
            block.positions.flatMap { [$0] + $0.alternatives.flatMap { $0 } }
        }.map { PositionChoice(id: $0.id, name: CareFormat.name(of: $0.content, materials: materials, recipes: recipes)) }
    }

    /// What a step can add: the blocks' positions and the preservatives of
    /// the ways to preserve ("Zum Schluss konservieren").
    private var stepPositions: [PositionChoice] {
        let materials = library.materialsByID, recipes = library.recipesByID
        var choices = basePositions
        for preservation in draft.preservations {
            for position in preservation.positions {
                let name = CareFormat.name(of: position.content, materials: materials, recipes: recipes)
                choices.append(PositionChoice(id: position.id, name: name == preservation.name ? name : "\(name) – \(preservation.name)"))
            }
        }
        return choices
    }

    private func steps(before id: String) -> [CosmeticStep] {
        Array(draft.steps.prefix { $0.id != id })
    }
}
