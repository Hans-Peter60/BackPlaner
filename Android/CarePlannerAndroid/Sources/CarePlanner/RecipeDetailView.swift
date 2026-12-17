import BakePlannerCore
import SwiftUI

/// One recipe as a batch to stir, as on the iPhone: the choices it offers,
/// the batch size, every position in the unit to measure with its
/// weight, what is missing on the shelf, and what follows — total, INCI
/// list, shelf life and hints. The steps below, with their temperatures.
struct RecipeDetailView: View {
    let library: CareLibrary
    let recipeID: String
    @State var selection = CosmeticSelection()
    @State var factor: Double = 1
    /// A jar to fill, in millilitres; the factor follows it.
    @State var jarMilliliters: Double?
    /// The confirmation after "Charge herstellen", kept apart from the
    /// alert's visibility (Android closes an alert before its button runs).
    @State var madeReport = ""
    @State var showsMade = false
    @State var showsEditor = false
    @State var editorID = UUID()
    /// A variant just branched off, in the editor until it is kept.
    @State var variantDraft: CosmeticRecipe?
    @State var showsVariantEditor = false
    @State var variantEditorID = UUID()
    @State var asksDelete = false
    @State var stirring = false
    @State var showsPro = false
    @State var proFeature = CosmeticProFeature.hlb
    /// New for every stirring: Skip keeps a closed sheet's state.
    @State var stirID = UUID()
    /// The recipe's photo, read and made small in the background.
    @State var photo: UIImage?
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            WarmBackground()
            if let recipe = library.recipe(id: recipeID) {
                content(recipe)
                    .task(id: recipe.photoID) {
                        photo = await CarePhotoStore.image(recipe.photoID, edge: 1200)
                    }
                    .navigationTitle(recipe.name)
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button {
                                library.toggleFavorite(recipe.id)
                            } label: {
                                Text(verbatim: recipe.isFavorite ? "★" : "☆")
                                    .font(.title3)
                            }
                            .accessibilityLabel(Text(recipe.isFavorite ? String(localized: "Kein Favorit", bundle: .module)
                                                                       : String(localized: "Favorit", bundle: .module)))
                        }
                        ToolbarItem(placement: .primaryAction) {
                            Menu {
                                Button(String(localized: "Bearbeiten", bundle: .module)) {
                                    editorID = UUID()
                                    showsEditor = true
                                }
                                Button(String(localized: "Variante anlegen", bundle: .module)) {
                                    variantDraft = CosmeticRecipeVariants.variant(of: recipe, named: CosmeticRecipeVariants.name(for: recipe, among: library.recipes))
                                    variantEditorID = UUID()
                                    showsVariantEditor = true
                                }
                                Button(String(localized: "Rezept teilen", bundle: .module)) {
                                    if !library.shareRecipe(recipe) {
                                        library.lastError = String(localized: "Die Datei ließ sich nicht schreiben.", bundle: .module)
                                    }
                                }
                                Button(String(localized: "Rezept löschen", bundle: .module)) { asksDelete = true }
                            } label: {
                                Image(systemName: "ellipsis")
                            }
                            .accessibilityLabel(Text(String(localized: "Mehr", bundle: .module)))
                        }
                    }
                    .appSheet(isPresented: $stirring, backDismissDisabled: true) {
                        StirModeView(library: library, recipe: recipe, selection: selection, factor: factor)
                            .id(stirID)
                    }
                    .appSheet(isPresented: $showsPro) {
                        CareProPaywallView(highlighted: proFeature)
                    }
                    .appSheet(isPresented: $showsEditor) {
                        RecipeEditorView(library: library, recipe: recipe, isNew: false)
                            .id(editorID)
                    }
                    .appSheet(isPresented: $showsVariantEditor) {
                        if let variantDraft {
                            RecipeEditorView(library: library, recipe: variantDraft, isNew: true)
                                .id(variantEditorID)
                        }
                    }
                    .confirmationDialog(String(localized: "Rezept löschen?", bundle: .module), isPresented: $asksDelete, titleVisibility: .visible) {
                        Button(String(localized: "Löschen", bundle: .module), role: .destructive) {
                            library.deleteRecipe(id: recipe.id)
                            dismiss()
                        }
                        Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { }
                    } message: {
                        let users = library.recipes(usingIntermediate: recipe.id).map { $0.name }
                        if users.isEmpty {
                            Text(String(localized: "Die Chargen des Rezepts bleiben.", bundle: .module))
                        } else {
                            let name = recipe.name
                            let names = users.joined(separator: ", ")
                            Text(String(localized: "„\(name /*%@*/)“ steht in \(names /*%@*/). Ohne es fehlt diesen Rezepten eine Zutat.", bundle: .module))
                        }
                    }
                    // Edited elsewhere: forget choices it no longer has.
                    .onChange(of: recipe) { _, changed in
                        let fitted = selection.fitted(to: changed)
                        if fitted != selection { selection = fitted }
                    }
            } else {
                Text(String(localized: "Rezept nicht gefunden", bundle: .module))
                    .foregroundStyle(.secondary)
            }
        }
        .alert(String(localized: "Charge hergestellt", bundle: .module), isPresented: $showsMade) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text(madeReport)
        }
    }

    func content(_ recipe: CosmeticRecipe) -> some View {
        let materials = library.materialsByID
        let recipes = library.recipesByID
        let composition = CosmeticComposer.compose(recipe, selection, factor: factor, materials: materials, recipes: recipes)
        let findings = CosmeticPlausibility.findings(recipe, selection, composition: composition, materials: materials)
        let missing = CosmeticStockKeeping.missing(composition, items: library.stockItems)
        return List {
            if recipe.photoID != nil, let image = photo ?? CarePhotoStore.cachedImage(recipe.photoID, edge: 1200) {
                Section {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            if let original = CosmeticRecipeVariants.original(of: recipe, in: library.recipes) {
                Section {
                    NavigationLink {
                        RecipeDetailView(library: library, recipeID: original.id)
                    } label: {
                        HStack {
                            Text(String(localized: "Variante von", bundle: .module))
                            Spacer()
                            Text(original.name).foregroundStyle(Palette.subtitle(colorScheme))
                        }
                    }
                    let differences = CosmeticRecipeVariants.differences(recipe, from: original, materials: materials, recipes: recipes)
                        .map { CareFormat.difference($0, materials: materials) }
                    if differences.isEmpty {
                        Text(String(localized: "Gleiche Rezeptur wie das Original.", bundle: .module))
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    } else {
                        ForEach(keyedRows(differences, "difference"), id: \.key) { row in
                            Text(row.text)
                        }
                    }
                } header: {
                    Text(String(localized: "Variante", bundle: .module))
                } footer: {
                    Text(String(localized: "Unterschiede der Rezeptur zum Original bei 1 × Rezept.", bundle: .module))
                }
            }
            let variants = CosmeticRecipeVariants.variants(of: recipe, in: library.recipes)
            if !variants.isEmpty {
                Section(String(localized: "Varianten", bundle: .module)) {
                    ForEach(variants, id: \.id) { variant in
                        NavigationLink {
                            RecipeDetailView(library: library, recipeID: variant.id)
                        } label: {
                            Text(variant.name)
                        }
                    }
                }
            }
            if SelectionFields.hasChoices(recipe) {
                Section(String(localized: "Auswahl", bundle: .module)) {
                    SelectionFields(library: library, recipe: recipe, selection: $selection)
                }
            }
            Section(String(localized: "Ansatzgröße", bundle: .module)) {
                batchSize(recipe)
                if recipe.yield?.unit != .piece,
                   let volume = CosmeticComposer.milliliters(of: composition, materials: materials) {
                    HStack {
                        Text(String(localized: "Gefäß füllen (ml)", bundle: .module))
                        Spacer()
                        DecimalField(title: String(localized: "ml", bundle: .module), value: $jarMilliliters)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                    .onChange(of: jarMilliliters) { _, _ in fitJar(recipe, materials: materials, recipes: recipes) }
                    let text = CareFormat.number(volume.rounded())
                    Text(String(localized: "Dieser Ansatz ergibt etwa \(text /*%@*/) ml.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
                if let uses = CosmeticBatchMaking.uses(of: recipe, stock: library.batches, materials: materials, recipes: recipes) {
                    Text(String(localized: "Halbfertigprodukte reichen für \(uses) Ansätze", bundle: .module))
                        .foregroundStyle(uses == 0 ? Palette.warning(colorScheme) : Palette.subtitle(colorScheme))
                }
                if recipe.isFragranceBlend {
                    Text(String(localized: "Eine Duftmischung für 100 g Produkt. Im Editor eines Rezepts setzt „Duftmischung einsetzen“ sie passend zu dessen Größe ein.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                } else {
                    if !recipe.steps.isEmpty {
                        Button(String(localized: "Rühren", bundle: .module)) {
                            stirID = UUID()
                            stirring = true
                        }
                    }
                    Button(String(localized: "Charge herstellen", bundle: .module)) {
                        if let made = library.makeBatch(recipe, selection, factor: factor) {
                            madeReport = madeMessage(made)
                            showsMade = true
                        }
                    }
                }
            }
            if !missing.isEmpty {
                Section(String(localized: "Fehlt im Vorrat", bundle: .module)) {
                    ForEach(missing.keys.sorted(), id: \.self) { id in
                        HStack {
                            Text(materials[id]?.name ?? id)
                            Spacer()
                            Text(CareFormat.grams(missing[id] ?? 0, estimated: true))
                        }
                        .foregroundStyle(Palette.warning(colorScheme))
                    }
                    if missing.keys.allSatisfy({ id in library.shoppingList.contains { $0.materialID == id } }) {
                        Text(String(localized: "Auf der Einkaufsliste", bundle: .module))
                            .foregroundStyle(Palette.good(colorScheme))
                    } else {
                        Button(String(localized: "Auf die Einkaufsliste", bundle: .module)) {
                            library.addToShoppingList(missing)
                        }
                    }
                }
            }
            ForEach(recipe.blocks.filter { CosmeticRecipeChoices.isActive($0, in: recipe, selection: selection) }, id: \.id) { block in
                Section(block.name) {
                    ForEach(parts(of: block, composition), id: \.position.id) { part in
                        PositionRow(position: part.position, quantity: part.quantity, grams: part.grams,
                                    materials: materials, recipes: recipes)
                    }
                }
            }
            if let preservation = recipe.preservations.first(where: { $0.id == selection.preservationID }), !preservation.positions.isEmpty {
                Section(String(localized: "Konservierung", bundle: .module)) {
                    ForEach(preservation.positions, id: \.id) { position in
                        let part = composition.parts.first { $0.position.id == position.id }
                        PositionRow(position: position, quantity: part?.quantity ?? position.quantity, grams: part?.grams,
                                    materials: materials, recipes: recipes)
                    }
                }
            }
            Section {
                result(recipe, composition, materials: materials)
                ForEach(keyedRows(findings.map { CareFormat.finding($0, materials: materials) }, "finding"), id: \.key) { row in
                    Text(row.text)
                        .foregroundStyle(Palette.warning(colorScheme))
                }
            } header: {
                Text(String(localized: "Ergebnis", bundle: .module))
            } footer: {
                Text(String(localized: "Hinweise, keine Sicherheitsbewertung. CremePlanner ist für den Eigengebrauch gedacht.", bundle: .module))
            }
            if let series = CosmeticPHSeries.of(library.batches.filter { $0.recipeID == recipe.id },
                                                target: recipe.targetPH ?? recipe.productType.targetPH) {
                Section {
                    PHSeriesChart(series: series)
                        .frame(height: 140)
                        .padding(.vertical, 4)
                } header: {
                    Text(String(localized: "pH-Verlauf", bundle: .module))
                } footer: {
                    Text(String(localized: "Die gemessenen pH-Werte der letzten Chargen, die älteste links; der Streifen ist der Ziel-pH.", bundle: .module))
                }
            }
            if let comparison = CosmeticBatchComparison.of(recipeID: recipe.id, batches: library.batches, recipe: recipe) {
                Section {
                    if CarePro.shared.isUnlocked(.batchComparison) {
                        NavigationLink {
                            BatchComparisonView(library: library, comparison: comparison, recipe: recipe)
                        } label: {
                            Text(String(localized: "Chargen vergleichen (\(comparison.batches.count))", bundle: .module))
                        }
                    } else {
                        Button {
                            offerPro(.batchComparison)
                        } label: {
                            HStack {
                                Text(String(localized: "Chargen vergleichen (\(comparison.batches.count))", bundle: .module))
                                Spacer()
                                CareProBadge()
                            }
                        }
                    }
                } footer: {
                    Text(String(localized: "Die letzten Chargen nebeneinander: Größe, Auswahl, abweichende Mengen, pH, Bewertung und was beim Nachsehen auffiel.", bundle: .module))
                }
            }
            if !recipe.steps.isEmpty {
                Section(String(localized: "Herstellung", bundle: .module)) {
                    ForEach(numberedSteps(recipe), id: \.step.id) { item in
                        StepRow(number: item.number, step: item.step)
                    }
                }
            }
            if !recipe.notes.isEmpty || !recipe.source.isEmpty {
                Section(String(localized: "Notizen", bundle: .module)) {
                    if !recipe.notes.isEmpty { Text(recipe.notes) }
                    if !recipe.source.isEmpty {
                        HStack {
                            Text(String(localized: "Quelle", bundle: .module))
                            Spacer()
                            Text(recipe.source).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
    }

    struct NumberedStep {
        var number: Int
        var step: CosmeticStep
    }

    func numberedSteps(_ recipe: CosmeticRecipe) -> [NumberedStep] {
        var steps: [NumberedStep] = []
        for (index, step) in recipe.steps.enumerated() { steps.append(NumberedStep(number: index + 1, step: step)) }
        return steps
    }

    func madeMessage(_ made: CareLibrary.MadeBatch) -> String {
        let date = made.batch.bestBefore.shortDay
        var lines = [String(localized: "Haltbar bis \(date /*%@*/).", bundle: .module)]
        let recipes = library.recipesByID
        for recipeID in made.missingIntermediates.keys.sorted() {
            let name = recipes[recipeID]?.name ?? String(localized: "Unbekanntes Rezept", bundle: .module)
            let grams = CareFormat.grams(made.missingIntermediates[recipeID] ?? 0, estimated: false)
            lines.append(String(localized: "Im Vorrat fehlten \(grams /*%@*/) \(name /*%@*/).", bundle: .module))
        }
        let materials = library.materialsByID
        for materialID in made.missingMaterials.keys.sorted() {
            let name = materials[materialID]?.name ?? materialID
            let grams = CareFormat.grams(made.missingMaterials[materialID] ?? 0, estimated: true)
            lines.append(String(localized: "Im Vorrat fehlten \(grams /*%@*/) \(name /*%@*/).", bundle: .module))
        }
        if !(made.batch.stockBookings ?? []).isEmpty {
            lines.append(String(localized: "Die Rohstoffe sind aus dem Vorrat abgebucht.", bundle: .module))
        }
        return lines.joined(separator: "\n")
    }

    // MARK: Batch size

    /// Sets the factor so the batch fills the jar typed in, in quarters
    /// of the recipe up to the stepper's range.
    func fitJar(_ recipe: CosmeticRecipe, materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) {
        guard let milliliters = jarMilliliters,
              let fitted = CosmeticComposer.factor(toFill: milliliters, recipe, selection, materials: materials, recipes: recipes)
        else { return }
        factor = min(10, max(0.25, (fitted * 4).rounded(.up) / 4))
    }

    @ViewBuilder
    func batchSize(_ recipe: CosmeticRecipe) -> some View {
        if let yield = recipe.yield, yield.unit == .piece, yield.amount > 0 {
            let pieces = Int((factor * yield.amount).rounded())
            Stepper(String(localized: "\(pieces) Stück", bundle: .module),
                    value: Binding(get: { pieces },
                                   set: { factor = CosmeticComposer.factor(pieces: Double($0), recipe) ?? 1 }),
                    in: 1...100)
        } else {
            let text = CareFormat.number(factor)
            Stepper(String(localized: "\(text /*%@*/) × Rezept", bundle: .module),
                    value: $factor, in: 0.25...10, step: 0.25)
        }
    }

    /// The parts of the composition that come from this block, alternatives included.
    func parts(of block: CosmeticBlock, _ composition: CosmeticComposition) -> [CosmeticComposition.Part] {
        var ids = Set<String>()
        for position in block.positions {
            ids.insert(position.id)
            for group in position.alternatives {
                for alternative in group { ids.insert(alternative.id) }
            }
        }
        return composition.parts.filter { ids.contains($0.position.id) }
    }

    // MARK: Result

    /// Whether the emulsifiers fit the oils (CosmeticHLBCheck), as on the iPhone.
    func offerPro(_ feature: CosmeticProFeature) {
        proFeature = feature
        showsPro = true
    }

    func hlbCheck(_ check: CosmeticHLBCheck, estimated: Bool, materials: [String: CosmeticMaterial]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(String(localized: "HLB", bundle: .module))
                .font(.footnote)
                .fontWeight(.semibold)
                .foregroundStyle(Palette.subtitle(colorScheme))
            if let required = check.requiredHLB {
                HStack {
                    Text(String(localized: "Ölphase braucht", bundle: .module))
                    Spacer()
                    Text("≈ " + CareFormat.hlb(required))
                }
            }
            if let brought = check.emulsifierHLB {
                HStack {
                    Text(String(localized: "Emulgatoren bringen", bundle: .module))
                    Spacer()
                    Text("≈ " + CareFormat.hlb(brought))
                }
            }
            if let fits = check.fits {
                Text(fits ? String(localized: "Passt zusammen.", bundle: .module)
                          : String(localized: "Liegt mehr als 1 auseinander – die Emulsion kann sich trennen.", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(fits ? Palette.subtitle(colorScheme) : Palette.danger(colorScheme))
            }
            if let blend = check.blend, check.fits == false {
                let parts = blend.map { CareFormat.grams($0.grams, estimated: estimated) + " " + (materials[$0.materialID]?.name ?? "") }
                    .joined(separator: ", ")
                Text(String(localized: "So aufgeteilt passt es: \(parts /*%@*/)", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
            if let share = check.emulsifierShareOfOils {
                let usual = CosmeticHLBCheck.usualEmulsifierShare
                let amount = CareFormat.share(share)
                let low = CareFormat.share(usual.lowerBound)
                let high = CareFormat.share(usual.upperBound)
                Text(String(localized: "Emulgator: \(amount /*%@*/) der Ölphase (üblich: \(low /*%@*/)–\(high /*%@*/))", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
            let missing = (check.oilsWithoutValue + check.emulsifiersWithoutValue).compactMap { materials[$0]?.name }
            if !missing.isEmpty {
                let names = missing.joined(separator: ", ")
                Text(String(localized: "Ohne HLB-Wert: \(names /*%@*/). Eintragen unter Rohstoffe.", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
    }

    @ViewBuilder
    func result(_ recipe: CosmeticRecipe, _ composition: CosmeticComposition, materials: [String: CosmeticMaterial]) -> some View {
        HStack {
            Text(String(localized: "Gesamt", bundle: .module))
            Spacer()
            Text(CareFormat.grams(composition.totalGrams, estimated: composition.isEstimated))
        }
        // A fragrance blend is not kept on its own: no shelf life, pH or preservation.
        if !recipe.isFragranceBlend {
            let days = CosmeticShelfLife.days(recipe, selection)
            let until = CosmeticShelfLife.bestBefore(madeAt: Date(), recipe, selection).shortDay
            HStack {
                Text(String(localized: "Haltbar", bundle: .module))
                Spacer()
                Text(String(localized: "\(days) Tage, bis \(until /*%@*/)", bundle: .module))
            }
        }
        if !recipe.isFragranceBlend, let target = recipe.targetPH ?? recipe.productType.targetPH {
            HStack {
                Text(String(localized: "Ziel-pH", bundle: .module))
                Spacer()
                Text("\(CareFormat.number(target.lowerBound))–\(CareFormat.number(target.upperBound))")
            }
        }
        let cost = CosmeticCost.of(composition, materials: materials)
        if !cost.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(String(localized: "Kosten", bundle: .module))
                    Spacer()
                    Text((cost.isComplete ? "" : "≈ ") + CareFormat.money(cost.amount))
                }
                if let per100 = cost.per100Grams {
                    let money = CareFormat.money(per100)
                    Text(String(localized: "\(money /*%@*/) je 100 g", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
                if !cost.isComplete {
                    let names = cost.unpricedMaterialIDs.compactMap { materials[$0]?.name }.joined(separator: ", ")
                    Text(String(localized: "Ohne Preis: \(names /*%@*/). Preis und Packung stehen beim Rohstoff.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
        if recipe.productType == .emulsion, let hlb = CosmeticHLBCheck.of(composition, materials: materials) {
            if CarePro.shared.isUnlocked(.hlb) {
                hlbCheck(hlb, estimated: composition.isEstimated, materials: materials)
            } else {
                CareProLockedRow(feature: .hlb) { offerPro(.hlb) }
                    .font(.footnote)
            }
        }
        if !recipe.isIntermediate, !recipe.isFragranceBlend {
            let advice = CosmeticPreservationAdvice.of(recipe, selection, composition: composition, materials: materials)
            VStack(alignment: .leading, spacing: 4) {
                Text(String(localized: "Konservierung", bundle: .module))
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.subtitle(colorScheme))
                Text(CareFormat.preservation(advice, materials: materials))
            }
        }
        let inci = CosmeticInciList.entries(composition, materials: materials)
        if !inci.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: "INCI")
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.subtitle(colorScheme))
                Text(CosmeticInciList.text(inci))
                if inci.contains(where: { !$0.known }) {
                    Text(String(localized: "Für Handelsnamen ohne INCI-Angabe steht der Name; ergänzen unter Rohstoffe.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
        let allergens = CosmeticAllergens.declarable(composition, materials: materials, productType: recipe.productType)
        if !allergens.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(String(localized: "Deklarationspflichtige Duftstoffe", bundle: .module))
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.subtitle(colorScheme))
                ForEach(allergens, id: \.name) { entry in
                    HStack {
                        Text(entry.name)
                        Spacer()
                        Text(entry.share.map { CareFormat.allergenShare($0) } ?? String(localized: "Anteil unbekannt", bundle: .module))
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                    Text(entry.materialIDs.compactMap { materials[$0]?.name }.joined(separator: ", "))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
                Text(recipe.productType == .surfactant
                     ? String(localized: "Ab 0,01 % (Produkt wird abgespült); sie kommen ans Ende der INCI-Liste auf dem Etikett.", bundle: .module)
                     : String(localized: "Ab 0,001 % (Produkt bleibt auf der Haut); sie kommen ans Ende der INCI-Liste auf dem Etikett.", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
    }
}

/// A position: what goes in, a handling note, the amount as the recipe
/// gives it and, for spoons and drops, its weight.
struct PositionRow: View {
    let position: CosmeticPosition
    let quantity: CosmeticQuantity
    let grams: CosmeticGrams?
    let materials: [String: CosmeticMaterial]
    let recipes: [String: CosmeticRecipe]
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(CareFormat.name(of: position.content, materials: materials, recipes: recipes))
                    .foregroundStyle(Palette.cardTitle(colorScheme))
                if let note = handlingNote {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(CareFormat.quantity(quantity))
                if let grams, quantity.unit != .gram {
                    Text(CareFormat.grams(grams.grams, estimated: grams.estimated))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
    }

    var handlingNote: String? {
        guard case .material(let id) = position.content else { return nil }
        return materials[id]?.notes.first { $0.kind == .handling }?.text
    }
}

/// A step with its temperature, waiting and resting times and tips.
struct StepRow: View {
    let number: Int
    let step: CosmeticStep
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(verbatim: "\(number).")
                .foregroundStyle(Palette.accentText(colorScheme))
            VStack(alignment: .leading, spacing: 4) {
                Text(step.text)
                ForEach(details, id: \.self) { detail in
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
    }

    var details: [String] {
        var lines: [String] = []
        if let temperature = step.temperature {
            let degrees = CareFormat.number(temperature.celsius)
            lines.append(temperature.direction == .heatTo
                         ? String(localized: "auf \(degrees /*%@*/) °C erwärmen", bundle: .module)
                         : String(localized: "auf \(degrees /*%@*/) °C abkühlen", bundle: .module))
        }
        if let wait = step.waitMinutes {
            let from = CareFormat.number(wait.lowerBound)
            let to = CareFormat.number(wait.upperBound)
            lines.append(String(localized: "\(from /*%@*/)–\(to /*%@*/) Minuten warten", bundle: .module))
        }
        if let rest = step.restHours {
            let from = CareFormat.number(rest.lowerBound)
            let to = CareFormat.number(rest.upperBound)
            lines.append(String(localized: "\(from /*%@*/)–\(to /*%@*/) Stunden ruhen lassen", bundle: .module))
        }
        return lines + step.troubleshooting.map { "💡 " + $0 }
    }
}
