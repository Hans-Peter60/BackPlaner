//
//  RecipeDetailView.swift
//  CarePlanner
//
//  One recipe as a batch to stir: the choices it offers (scent, optional
//  parts, alternatives, preservation), the batch size, every position in
//  the unit to measure with its weight, and what follows — total, INCI
//  list, shelf life and hints. The steps below, with their temperatures.
//

import BakePlannerCore
import SwiftUI

struct RecipeDetailView: View {

    let recipeID: String

    @Environment(CareLibrary.self) private var library
    @State private var selection = CosmeticSelection()
    @State private var factor: Double = 1
    @State private var editing = false
    /// The batch just made, for the confirmation.
    @State private var made: CareLibrary.MadeBatch?
    @State private var stirring = false
    @State private var requests = CareRequests.shared

    var body: some View {
        if let recipe = library.recipe(id: recipeID) {
            content(recipe)
        } else {
            ContentUnavailableView("Rezept nicht gefunden", systemImage: "flask")
                .warmBackground()
        }
    }

    private func content(_ recipe: CosmeticRecipe) -> some View {
        let materials = library.materialsByID
        let recipes = library.recipesByID
        let composition = CosmeticComposer.compose(recipe, selection, factor: factor, materials: materials, recipes: recipes)
        let findings = CosmeticPlausibility.findings(recipe, selection, composition: composition, materials: materials)
        return List {
            if let image = CarePhotoStore.thumbnail(recipe.photoID, pixels: 1200) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .accessibilityHidden(true)
            }
            if hasChoices(recipe) {
                Section("Auswahl") { choices(recipe, materials: materials, recipes: recipes) }
            }
            Section("Ansatzgröße") {
                batchSize(recipe)
                if let uses = CosmeticBatchMaking.uses(of: recipe, stock: library.batches, materials: materials, recipes: recipes) {
                    Label("Halbfertigprodukte reichen für \(uses) Ansätze", systemImage: "shippingbox")
                        .foregroundStyle(uses == 0 ? Theme.warning : Theme.subtitle)
                }
                if !recipe.steps.isEmpty {
                    Button("Rühren", systemImage: "play.circle") { stirring = true }
                }
                Button("Charge herstellen", systemImage: "checkmark.seal") {
                    made = library.makeBatch(recipe, selection, factor: factor)
                }
            }
            let missing = CosmeticStockKeeping.missing(composition, items: library.stockItems)
            if !missing.isEmpty {
                Section {
                    ForEach(missing.sorted { $0.key < $1.key }, id: \.key) { id, grams in
                        LabeledContent(materials[id]?.name ?? id, value: CareFormat.grams(grams, estimated: true))
                            .foregroundStyle(Theme.warning)
                    }
                    let listed = missing.keys.allSatisfy { id in library.shoppingList.contains { $0.materialID == id } }
                    if listed {
                        Label("Auf der Einkaufsliste", systemImage: "checkmark.circle")
                            .foregroundStyle(Theme.good)
                    } else {
                        Button("Auf die Einkaufsliste", systemImage: "cart.badge.plus") {
                            library.addToShoppingList(missing)
                        }
                    }
                } header: {
                    Text("Fehlt im Vorrat")
                }
            }
            ForEach(activeBlocks(recipe)) { block in
                Section(block.name) {
                    ForEach(parts(of: block, composition), id: \.position.id) { part in
                        positionRow(part.position, part.quantity, part.grams, materials: materials, recipes: recipes)
                    }
                }
            }
            if let preservation = recipe.preservations.first(where: { $0.id == selection.preservationID }), !preservation.positions.isEmpty {
                Section("Konservierung") {
                    ForEach(preservation.positions) { position in
                        let part = composition.parts.first { $0.position.id == position.id }
                        positionRow(position, part?.quantity ?? position.quantity, part?.grams, materials: materials, recipes: recipes)
                    }
                }
            }
            Section {
                result(recipe, composition, materials: materials)
                ForEach(Array(findings.enumerated()), id: \.offset) { _, finding in
                    Label(CareFormat.finding(finding, materials: materials), systemImage: "exclamationmark.circle")
                        .foregroundStyle(Theme.warning)
                }
            } header: {
                Text("Ergebnis")
            } footer: {
                Text("Hinweise, keine Sicherheitsbewertung. CremePlanner ist für den Eigengebrauch gedacht.")
            }
            if !recipe.steps.isEmpty {
                Section("Herstellung") {
                    ForEach(Array(recipe.steps.enumerated()), id: \.element.id) { index, step in
                        stepRow(index + 1, step)
                    }
                }
            }
            if !recipe.notes.isEmpty || !recipe.source.isEmpty {
                Section("Notizen") {
                    if !recipe.notes.isEmpty { Text(recipe.notes) }
                    if !recipe.source.isEmpty {
                        LabeledContent("Quelle", value: recipe.source)
                    }
                }
            }
        }
        .clearScrollBackground()
        .warmBackground()
        .navigationTitle(recipe.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { library.toggleFavorite(recipe.id) } label: {
                    Label(recipe.isFavorite ? String(localized: "Kein Favorit") : String(localized: "Favorit"),
                          systemImage: recipe.isFavorite ? "star.fill" : "star")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: library.shareExport(of: recipe), preview: SharePreview(recipe.name)) {
                    Label("Rezept teilen", systemImage: "square.and.arrow.up")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Bearbeiten") { editing = true }
            }
        }
        .sheet(isPresented: $editing) {
            RecipeEditorView(recipe: recipe, isNew: false)
        }
        // Edited here or on another device: forget choices it no longer has.
        .onChange(of: recipe) { _, changed in
            let fitted = selection.fitted(to: changed)
            if fitted != selection { selection = fitted }
        }
        // Siri asked for the stir mode of this recipe.
        .onChange(of: requests.stirRecipeID, initial: true) { _, id in
            guard id == recipeID else { return }
            requests.stirRecipeID = nil
            stirring = true
        }
        .fullScreenCover(isPresented: $stirring) {
            StirModeView(recipe: recipe, selection: selection, factor: factor)
        }
        .alert("Charge hergestellt", isPresented: Binding(get: { made != nil }, set: { if !$0 { made = nil } })) {
            Button("OK", role: .cancel) { }
        } message: {
            if let made {
                Text(madeMessage(made, recipes: recipes))
            }
        }
    }

    private func madeMessage(_ made: CareLibrary.MadeBatch, recipes: [String: CosmeticRecipe]) -> String {
        var lines = [String(localized: "Haltbar bis \(made.batch.bestBefore.formatted(date: .abbreviated, time: .omitted)).")]
        for (recipeID, grams) in made.missingIntermediates.sorted(by: { $0.key < $1.key }) {
            let name = recipes[recipeID]?.name ?? String(localized: "Unbekanntes Rezept")
            lines.append(String(localized: "Im Vorrat fehlten \(CareFormat.grams(grams, estimated: false)) \(name)."))
        }
        let materials = library.materialsByID
        for (materialID, grams) in made.missingMaterials.sorted(by: { $0.key < $1.key }) {
            let name = materials[materialID]?.name ?? materialID
            lines.append(String(localized: "Im Vorrat fehlten \(CareFormat.grams(grams, estimated: true)) \(name)."))
        }
        if !(made.batch.stockBookings ?? []).isEmpty {
            lines.append(String(localized: "Die Rohstoffe sind aus dem Vorrat abgebucht."))
        }
        return lines.joined(separator: "\n")
    }

    // MARK: Choices

    private func hasChoices(_ recipe: CosmeticRecipe) -> Bool {
        recipe.blocks.contains { $0.kind != .fixed }
            || recipe.blocks.flatMap(\.positions).contains { $0.optional || !$0.alternatives.isEmpty }
            || !recipe.preservations.isEmpty
    }

    @ViewBuilder
    private func choices(_ recipe: CosmeticRecipe, materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) -> some View {
        ForEach(choiceGroups(recipe), id: \.self) { group in
            let blocks = recipe.blocks.filter { $0.kind == .choice(group: group) }
            Picker(group, selection: Binding(get: { selection.choices[group] ?? blocks.first?.id ?? "" },
                                             set: { selection.choices[group] = $0 })) {
                ForEach(blocks) { Text($0.name).tag($0.id) }
            }
        }
        ForEach(recipe.blocks.filter { $0.kind == .optional }) { block in
            Toggle(isOn: included(block.id)) {
                labelWithCondition(block.name, block.condition)
            }
        }
        ForEach(recipe.blocks.filter { isActive($0, recipe) }.flatMap(\.positions)) { position in
            if position.optional {
                Toggle(isOn: included(position.id)) {
                    labelWithCondition(CareFormat.name(of: position.content, materials: materials, recipes: recipes), position.condition)
                }
            }
            if !position.alternatives.isEmpty {
                Picker(CareFormat.name(of: position.content, materials: materials, recipes: recipes),
                       selection: Binding(get: { selection.alternatives[position.id] ?? 0 },
                                          set: { selection.alternatives[position.id] = $0 })) {
                    Text(CareFormat.name(of: position.content, materials: materials, recipes: recipes)).tag(0)
                    ForEach(Array(position.alternatives.enumerated()), id: \.offset) { index, group in
                        Text(group.map { CareFormat.name(of: $0.content, materials: materials, recipes: recipes) }
                            .formatted(.list(type: .and))).tag(index + 1)
                    }
                }
            }
        }
        if !recipe.preservations.isEmpty {
            Picker("Konservierung", selection: $selection.preservationID) {
                Text("keine").tag(String?.none)
                ForEach(recipe.preservations) { Text($0.name).tag(Optional($0.id)) }
            }
        }
    }

    private func labelWithCondition(_ name: String, _ condition: String) -> some View {
        VStack(alignment: .leading) {
            Text(name)
            if !condition.isEmpty {
                Text(condition).font(.footnote).foregroundStyle(Theme.subtitle)
            }
        }
    }

    private func choiceGroups(_ recipe: CosmeticRecipe) -> [String] {
        var groups: [String] = []
        for block in recipe.blocks {
            if case .choice(let group) = block.kind, !groups.contains(group) { groups.append(group) }
        }
        return groups
    }

    private func included(_ id: String) -> Binding<Bool> {
        Binding(get: { selection.included.contains(id) },
                set: { if $0 { selection.included.insert(id) } else { selection.included.remove(id) } })
    }

    // MARK: Batch size

    @ViewBuilder
    private func batchSize(_ recipe: CosmeticRecipe) -> some View {
        if let yield = recipe.yield, yield.unit == .piece, yield.amount > 0 {
            let pieces = Binding(get: { (factor * yield.amount).rounded() },
                                 set: { factor = CosmeticComposer.factor(pieces: $0, recipe) ?? 1 })
            Stepper(value: pieces, in: 1...100, step: 1) {
                Text("\(Int(pieces.wrappedValue)) Stück")
            }
        } else {
            Stepper(value: $factor, in: 0.25...10, step: 0.25) {
                Text("\(CareFormat.number(factor)) × Rezept")
            }
        }
    }

    // MARK: Positions

    private func isActive(_ block: CosmeticBlock, _ recipe: CosmeticRecipe) -> Bool {
        switch block.kind {
        case .fixed: return true
        case .optional: return selection.included.contains(block.id)
        case .choice(let group):
            let first = recipe.blocks.first { $0.kind == block.kind }?.id
            return (selection.choices[group] ?? first) == block.id
        }
    }

    private func activeBlocks(_ recipe: CosmeticRecipe) -> [CosmeticBlock] {
        recipe.blocks.filter { isActive($0, recipe) }
    }

    /// The parts of the composition that come from this block, alternatives included.
    private func parts(of block: CosmeticBlock, _ composition: CosmeticComposition) -> [CosmeticComposition.Part] {
        let ids = Set(block.positions.flatMap { [$0.id] + $0.alternatives.flatMap { $0.map(\.id) } })
        return composition.parts.filter { ids.contains($0.position.id) }
    }

    private func positionRow(_ position: CosmeticPosition, _ quantity: CosmeticQuantity, _ grams: CosmeticGrams?,
                             materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(CareFormat.name(of: position.content, materials: materials, recipes: recipes))
                    .foregroundStyle(Theme.cardTitle)
                if case .material(let id) = position.content, let note = materials[id]?.notes.first(where: { $0.kind == .handling }) {
                    Text(note.text).font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(CareFormat.quantity(quantity)).monospacedDigit()
                if let grams, quantity.unit != .gram {
                    Text(CareFormat.grams(grams.grams, estimated: grams.estimated))
                        .font(.footnote).monospacedDigit().foregroundStyle(Theme.subtitle)
                }
            }
        }
    }

    // MARK: Result

    @ViewBuilder
    private func result(_ recipe: CosmeticRecipe, _ composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> some View {
        LabeledContent("Gesamt", value: CareFormat.grams(composition.totalGrams, estimated: composition.isEstimated))
        let days = CosmeticShelfLife.days(recipe, selection)
        let until = CosmeticShelfLife.bestBefore(madeAt: .now, recipe, selection)
        LabeledContent("Haltbar") {
            Text("\(days) Tage, bis \(until.formatted(date: .abbreviated, time: .omitted))")
        }
        if let target = recipe.targetPH ?? recipe.productType.targetPH {
            LabeledContent("Ziel-pH", value: "\(CareFormat.number(target.lowerBound))–\(CareFormat.number(target.upperBound))")
        }
        let inci = CosmeticInciList.entries(composition, materials: materials)
        if !inci.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("INCI").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
                Text(CosmeticInciList.text(inci)).textSelection(.enabled)
                if inci.contains(where: { !$0.known }) {
                    Text("Für Handelsnamen ohne INCI-Angabe steht der Name; ergänzen unter Rohstoffe.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
        }
    }

    // MARK: Steps

    private func stepRow(_ number: Int, _ step: CosmeticStep) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number).").monospacedDigit().foregroundStyle(Theme.accentText)
            VStack(alignment: .leading, spacing: 4) {
                Text(step.text)
                if let temperature = step.temperature {
                    let degrees = CareFormat.number(temperature.celsius)
                    Label(temperature.direction == .heatTo ? String(localized: "auf \(degrees) °C erwärmen")
                                                           : String(localized: "auf \(degrees) °C abkühlen"),
                          systemImage: "thermometer.medium")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                if let wait = step.waitMinutes {
                    Label("\(CareFormat.number(wait.lowerBound))–\(CareFormat.number(wait.upperBound)) Minuten warten", systemImage: "timer")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                if let rest = step.restHours {
                    Label("\(CareFormat.number(rest.lowerBound))–\(CareFormat.number(rest.upperBound)) Stunden ruhen lassen", systemImage: "moon.zzz")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                ForEach(step.troubleshooting, id: \.self) { tip in
                    Label(tip, systemImage: "lightbulb").font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
        }
    }
}
