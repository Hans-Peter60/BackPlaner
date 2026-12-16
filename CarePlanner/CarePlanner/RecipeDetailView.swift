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
    /// A jar to fill, in millilitres; the factor follows it.
    @State private var jarMilliliters: Double?
    @State private var editing = false
    @State private var proOffer: CareProOffer?
    /// A variant just branched off, in the editor until it is kept.
    @State private var variantDraft: CosmeticRecipe?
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
        return ScrollViewReader { proxy in List {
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
            if let original = CosmeticRecipeVariants.original(of: recipe, in: library.recipes) {
                Section {
                    NavigationLink(value: original.id) {
                        LabeledContent("Variante von", value: original.name)
                    }
                    let differences = CosmeticRecipeVariants.differences(recipe, from: original, materials: materials, recipes: recipes)
                    if differences.isEmpty {
                        Text("Gleiche Rezeptur wie das Original.").foregroundStyle(Theme.subtitle)
                    } else {
                        ForEach(Array(differences.enumerated()), id: \.offset) { _, difference in
                            Text(CareFormat.difference(difference, materials: materials))
                        }
                    }
                } header: {
                    Text("Variante")
                } footer: {
                    Text("Unterschiede der Rezeptur zum Original bei 1 × Rezept.")
                }
            }
            let variants = CosmeticRecipeVariants.variants(of: recipe, in: library.recipes)
            if !variants.isEmpty {
                Section("Varianten") {
                    ForEach(variants) { variant in
                        NavigationLink(value: variant.id) {
                            Label(variant.name, systemImage: "arrow.triangle.branch")
                        }
                    }
                }
            }
            if SelectionFields.hasChoices(recipe) {
                Section("Auswahl") { SelectionFields(recipe: recipe, selection: $selection) }
            }
            Section("Ansatzgröße") {
                batchSize(recipe)
                if recipe.yield?.unit != .piece,
                   let volume = CosmeticComposer.milliliters(of: composition, materials: materials) {
                    LabeledContent("Gefäß füllen (ml)") {
                        TextField("ml", value: $jarMilliliters, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 90)
                            .onSubmit { fitJar(recipe, materials: materials, recipes: recipes) }
                            .onChange(of: jarMilliliters) { fitJar(recipe, materials: materials, recipes: recipes) }
                    }
                    Text("Dieser Ansatz ergibt etwa \(CareFormat.number(volume.rounded())) ml.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                if let uses = CosmeticBatchMaking.uses(of: recipe, stock: library.batches, materials: materials, recipes: recipes) {
                    Label("Halbfertigprodukte reichen für \(uses) Ansätze", systemImage: "shippingbox")
                        .foregroundStyle(uses == 0 ? Theme.warning : Theme.subtitle)
                }
                if recipe.isFragranceBlend {
                    Text("Eine Duftmischung für 100 g Produkt. Im Editor eines Rezepts setzt „Duftmischung einsetzen“ sie passend zu dessen Größe ein.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                } else {
                    if !recipe.steps.isEmpty {
                        Button("Rühren", systemImage: "play.circle") { stirring = true }
                    }
                    Button("Charge herstellen", systemImage: "checkmark.seal") {
                        made = library.makeBatch(recipe, selection, factor: factor)
                    }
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
                    .id("result")
                ForEach(Array(findings.enumerated()), id: \.offset) { _, finding in
                    Label(CareFormat.finding(finding, materials: materials), systemImage: "exclamationmark.circle")
                        .foregroundStyle(Theme.warning)
                }
            } header: {
                Text("Ergebnis")
            } footer: {
                Text("Hinweise, keine Sicherheitsbewertung. CremePlanner ist für den Eigengebrauch gedacht.")
            }
            if let series = CosmeticPHSeries.of(library.batches.filter { $0.recipeID == recipe.id },
                                                target: recipe.targetPH ?? recipe.productType.targetPH) {
                Section {
                    PHSeriesChart(series: series)
                        .frame(height: 140)
                        .padding(.vertical, 4)
                } header: {
                    Text("pH-Verlauf")
                } footer: {
                    Text("Die gemessenen pH-Werte der letzten Chargen, die älteste links; der Streifen ist der Ziel-pH.")
                }
            }
            if let comparison = CosmeticBatchComparison.of(recipeID: recipe.id, batches: library.batches, recipe: recipe) {
                Section {
                    if CarePro.shared.isUnlocked(.batchComparison) {
                        NavigationLink {
                            BatchComparisonView(comparison: comparison, recipe: recipe)
                        } label: {
                            Label("Chargen vergleichen (\(comparison.batches.count))", systemImage: "tablecells")
                        }
                    } else {
                        Button {
                            proOffer = CareProOffer(feature: .batchComparison)
                        } label: {
                            HStack {
                                Label("Chargen vergleichen (\(comparison.batches.count))", systemImage: "tablecells")
                                Spacer()
                                CareProBadge()
                            }
                        }
                    }
                } footer: {
                    Text("Die letzten Chargen nebeneinander: Größe, Auswahl, abweichende Mengen, pH, Bewertung und was beim Nachsehen auffiel.")
                }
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
        #if DEBUG
        // The store picture of the result: scrolled down to it.
        .task {
            guard CareDemoData.screen == .recipe || CareDemoData.screen == .result else { return }
            selection.preservationID = recipe.preservations.first { !$0.positions.isEmpty }?.id
            if CareDemoData.screen == .result {
                try? await Task.sleep(for: .milliseconds(800))
                proxy.scrollTo("result", anchor: .center)
            }
        }
        #endif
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
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Variante anlegen", systemImage: "arrow.triangle.branch") {
                        variantDraft = CosmeticRecipeVariants.variant(of: recipe, named: CosmeticRecipeVariants.name(for: recipe, among: library.recipes))
                    }
                } label: {
                    Label("Mehr", systemImage: "ellipsis.circle")
                }
            }
        }
        .careProPaywall($proOffer)
        .sheet(isPresented: $editing) {
            RecipeEditorView(recipe: recipe, isNew: false)
        }
        .sheet(item: $variantDraft) { draft in
            RecipeEditorView(recipe: draft, isNew: true)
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

    // MARK: Batch size

    /// Sets the factor so the batch fills the jar typed in, in quarters
    /// of the recipe up to the stepper's range.
    private func fitJar(_ recipe: CosmeticRecipe, materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) {
        guard let milliliters = jarMilliliters,
              let fitted = CosmeticComposer.factor(toFill: milliliters, recipe, selection, materials: materials, recipes: recipes)
        else { return }
        factor = min(10, max(0.25, (fitted * 4).rounded(.up) / 4))
    }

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
        // A fragrance blend is not kept on its own: no shelf life, pH or preservation.
        if !recipe.isFragranceBlend {
            let days = CosmeticShelfLife.days(recipe, selection)
            let until = CosmeticShelfLife.bestBefore(madeAt: .now, recipe, selection)
            LabeledContent("Haltbar") {
                Text("\(days) Tage, bis \(until.formatted(date: .abbreviated, time: .omitted))")
            }
        }
        if !recipe.isFragranceBlend, let target = recipe.targetPH ?? recipe.productType.targetPH {
            LabeledContent("Ziel-pH", value: "\(CareFormat.number(target.lowerBound))–\(CareFormat.number(target.upperBound))")
        }
        let cost = CosmeticCost.of(composition, materials: materials)
        if !cost.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                LabeledContent("Kosten", value: (cost.isComplete ? "" : "≈ ") + CareFormat.money(cost.amount))
                if let per100 = cost.per100Grams {
                    Text("\(CareFormat.money(per100)) je 100 g")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                if !cost.isComplete {
                    Text("Ohne Preis: \(cost.unpricedMaterialIDs.compactMap { materials[$0]?.name }.formatted(.list(type: .and))). Preis und Packung stehen beim Rohstoff.")
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
        }
        if recipe.productType == .emulsion, let hlb = CosmeticHLBCheck.of(composition, materials: materials) {
            if CarePro.shared.isUnlocked(.hlb) {
                hlbCheck(hlb, estimated: composition.isEstimated, materials: materials)
            } else {
                CareProLockedRow(feature: .hlb, offer: $proOffer)
                    .font(.footnote)
            }
        }
        if !recipe.isIntermediate, !recipe.isFragranceBlend {
            let advice = CosmeticPreservationAdvice.of(recipe, selection, composition: composition, materials: materials)
            VStack(alignment: .leading, spacing: 4) {
                Text("Konservierung").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
                Text(CareFormat.preservation(advice, materials: materials))
            }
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
        let allergens = CosmeticAllergens.declarable(composition, materials: materials, productType: recipe.productType)
        if !allergens.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Deklarationspflichtige Duftstoffe").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
                ForEach(allergens, id: \.name) { entry in
                    HStack(alignment: .firstTextBaseline) {
                        Text(entry.name)
                        Spacer()
                        Text(entry.share.map { CareFormat.allergenShare($0) } ?? String(localized: "Anteil unbekannt"))
                            .foregroundStyle(Theme.subtitle)
                    }
                    Text(entry.materialIDs.compactMap { materials[$0]?.name }.formatted(.list(type: .and)))
                        .font(.footnote).foregroundStyle(Theme.subtitle)
                }
                Text(recipe.productType == .surfactant
                     ? "Ab 0,01 % (Produkt wird abgespült); sie kommen ans Ende der INCI-Liste auf dem Etikett."
                     : "Ab 0,001 % (Produkt bleibt auf der Haut); sie kommen ans Ende der INCI-Liste auf dem Etikett.")
                    .font(.footnote).foregroundStyle(Theme.subtitle)
            }
        }
    }

    // MARK: HLB

    /// Whether the emulsifiers fit the oils (CosmeticHLBCheck).
    private func hlbCheck(_ check: CosmeticHLBCheck, estimated: Bool, materials: [String: CosmeticMaterial]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("HLB").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
            if let required = check.requiredHLB {
                LabeledContent("Ölphase braucht", value: "≈ " + CareFormat.hlb(required))
            }
            if let brought = check.emulsifierHLB {
                LabeledContent("Emulgatoren bringen", value: "≈ " + CareFormat.hlb(brought))
            }
            if let fits = check.fits {
                Text(fits ? "Passt zusammen." : "Liegt mehr als 1 auseinander – die Emulsion kann sich trennen.")
                    .font(.footnote).foregroundStyle(fits ? Theme.subtitle : Color.red)
            }
            if let blend = check.blend, check.fits == false {
                let parts = blend.map { "\(CareFormat.grams($0.grams, estimated: estimated)) \(materials[$0.materialID]?.name ?? "")" }
                Text("So aufgeteilt passt es: \(parts.formatted(.list(type: .and)))")
                    .font(.footnote).foregroundStyle(Theme.subtitle)
            }
            if let share = check.emulsifierShareOfOils {
                let usual = CosmeticHLBCheck.usualEmulsifierShare
                Text("Emulgator: \(CareFormat.share(share)) der Ölphase (üblich: \(CareFormat.share(usual.lowerBound))–\(CareFormat.share(usual.upperBound)))")
                    .font(.footnote).foregroundStyle(Theme.subtitle)
            }
            let missing = (check.oilsWithoutValue + check.emulsifiersWithoutValue).compactMap { materials[$0]?.name }
            if !missing.isEmpty {
                Text("Ohne HLB-Wert: \(missing.formatted(.list(type: .and))). Eintragen unter Rohstoffe.")
                    .font(.footnote).foregroundStyle(Theme.subtitle)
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
