import BakePlannerCore
import SwiftUI

/// Writing a recipe down, as on the iPhone (RecipeEditorView.swift and
/// RecipeEditorParts.swift there): name and product type, blocks of
/// positions with the amounts as the recipe gives them, ways to preserve,
/// and the steps. Each position and step is one row; the rest of it is on
/// its own page behind the row. Everything is edited on a draft, reached
/// by id through the package's editing functions (CosmeticRecipeEditing)
/// – Skip's ForEach takes no bindings, and Compose draws a removed row once
/// more, so an index would point at the wrong part or past the end – and
/// kept with "Sichern".
struct RecipeEditorView: View {
    let library: CareLibrary
    let isNew: Bool
    let original: CosmeticRecipe
    @State var draft: CosmeticRecipe
    @State var pieces: Int
    @State var tagText: String
    @State var showsPro = false
    @State var proFeature = CosmeticProFeature.percentFormula
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    init(library: CareLibrary, recipe: CosmeticRecipe, isNew: Bool) {
        self.library = library
        self.isNew = isNew
        self.original = recipe
        _draft = State(initialValue: recipe)
        _tagText = State(initialValue: recipe.tags.joined(separator: ", "))
        _pieces = State(initialValue: recipe.yield?.unit == .piece ? Int(recipe.yield?.amount ?? 0) : 0)
    }

    var canSave: Bool { !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(String(localized: "Name", bundle: .module), text: $draft.name)
                    Picker(String(localized: "Produkttyp", bundle: .module), selection: $draft.productType) {
                        ForEach(CosmeticProductType.allCases, id: \.self) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    Toggle(String(localized: "Halbfertigprodukt (z. B. Fettphase auf Vorrat)", bundle: .module), isOn: Binding(
                        get: { draft.isIntermediate },
                        set: { on in
                            draft.isIntermediate = on
                            if on { draft.isFragranceBlend = false }
                        }))
                    Toggle(String(localized: "Duftmischung zum Einsetzen in andere Rezepte", bundle: .module), isOn: Binding(
                        get: { draft.isFragranceBlend },
                        set: { on in
                            if on, !CarePro.shared.isUnlocked(.fragranceBlends) {
                                offerPro(.fragranceBlends)
                                return
                            }
                            draft.isFragranceBlend = on
                            // Essential oils without water: no preservation, no target pH.
                            if on {
                                draft.isIntermediate = false
                                draft.productType = .anhydrous
                            }
                        }))
                    Stepper(pieces > 0 ? String(localized: "Ergibt \(pieces) Stück", bundle: .module)
                                       : String(localized: "Ohne Stückzahl", bundle: .module),
                            value: $pieces, in: 0...100)
                    if draft.isIntermediate {
                        let days = draft.storageLifeDays ?? 365
                        Stepper(String(localized: "Haltbar \(days) Tage", bundle: .module),
                                value: Binding(get: { draft.storageLifeDays ?? 365 }, set: { draft.storageLifeDays = $0 }),
                                in: 7...730, step: 7)
                    }
                } footer: {
                    if draft.isFragranceBlend {
                        Text(String(localized: "Die Mengen gelten für 100 g Produkt. Im Editor eines anderen Rezepts setzt „Duftmischung einsetzen“ sie passend zu dessen Größe ein.", bundle: .module))
                    }
                }
                percentSection
                // Keyed by id, not index: two index-keyed runs of sections in one
                // form give Compose the same keys and crash once both are on screen.
                ForEach(draft.blocks.map { $0.id }, id: \.self) { id in
                    blockSection(id)
                }
                Section {
                    Button(String(localized: "Baustein hinzufügen", bundle: .module)) {
                        let number = draft.blocks.count + 1
                        draft.addBlock(name: String(localized: "Baustein \(number)", bundle: .module))
                    }
                    if !draft.isFragranceBlend, !blends.isEmpty {
                        Menu(CarePro.shared.title(String(localized: "Duftmischung einsetzen", bundle: .module), for: .fragranceBlends)) {
                            ForEach(blends, id: \.id) { blend in
                                Button(blend.name) {
                                    if CarePro.shared.isUnlocked(.fragranceBlends) {
                                        CosmeticFragranceBlend.insert(blend, into: &draft, materials: library.materialsByID, recipes: library.recipesByID)
                                    } else {
                                        offerPro(.fragranceBlends)
                                    }
                                }
                            }
                        }
                    }
                }
                ForEach(draft.preservations.map { $0.id }, id: \.self) { id in
                    preservationSection(id)
                }
                Section {
                    Button(String(localized: "Möglichkeit hinzufügen", bundle: .module)) {
                        draft.addPreservation(name: String(localized: "Konservierung", bundle: .module), shelfLifeDays: 90)
                    }
                } header: {
                    Text(String(localized: "Konservierung", bundle: .module))
                } footer: {
                    Text(String(localized: "Jede Möglichkeit mit eigener Haltbarkeit, z. B. Euxyl 3 Monate, Alkohol 6 Wochen, ohne 1 Woche im Kühlschrank.", bundle: .module))
                }
                Section(String(localized: "Herstellung", bundle: .module)) {
                    ForEach(draft.steps, id: \.id) { step in
                        NavigationLink {
                            StepEditorView(library: library, recipe: $draft, stepID: step.id)
                        } label: {
                            StepSummary(step: step)
                        }
                    }
                    Button(String(localized: "Schritt hinzufügen", bundle: .module)) {
                        draft.addStep()
                    }
                }
                PhotoSection(photoID: draft.photoID) { id in
                    // A photo replaced here goes when the old one is no longer kept.
                    if draft.photoID != original.photoID { CarePhotoStore.delete(draft.photoID) }
                    draft.photoID = id
                }
                Section {
                    TextField(String(localized: "z. B. Gesicht, Winter, Geschenk", bundle: .module), text: $tagText)
                } header: {
                    Text(String(localized: "Schlagworte", bundle: .module))
                } footer: {
                    Text(String(localized: "Durch Komma getrennt; die Rezeptliste filtert danach.", bundle: .module))
                }
                Section(String(localized: "Notizen", bundle: .module)) {
                    TextField(String(localized: "Quelle", bundle: .module), text: $draft.source)
                    TextField(String(localized: "Notizen", bundle: .module), text: $draft.notes, axis: .vertical)
                }
            }
            .onChange(of: draft) { _, recipe in
                // In percent, whatever changed (a position added, a material
                // swapped) leaves the rest to the filler again.
                guard recipe.percentBaseGrams != nil, CarePro.shared.isUnlocked(.percentFormula) else { return }
                var filled = recipe
                CosmeticPercentFormula.fill(&filled, materials: library.materialsByID, recipes: library.recipesByID)
                if filled != recipe { draft = filled }
            }
            .appSheet(isPresented: $showsPro) {
                CareProPaywallView(highlighted: proFeature)
            }
            .navigationTitle(isNew ? String(localized: "Neues Rezept", bundle: .module) : String(localized: "Bearbeiten", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) {
                        if draft.photoID != original.photoID { CarePhotoStore.delete(draft.photoID) }
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Sichern", bundle: .module)) { keep() }
                        .disabled(!canSave)
                }
            }
        }
    }

    func keep() {
        var recipe = draft
        recipe.yield = pieces > 0 ? CosmeticQuantity(Double(pieces), .piece) : (recipe.yield?.unit == .piece ? nil : recipe.yield)
        if !recipe.isIntermediate { recipe.storageLifeDays = nil }
        recipe.tags = CosmeticRecipeFilter.parseTags(tagText)
        if library.save(recipe.normalized) {
            if original.photoID != recipe.photoID { CarePhotoStore.delete(original.photoID) }
            dismiss()
        }
    }

    /// The fragrance blends this recipe can take in.
    var blends: [CosmeticRecipe] {
        CosmeticFragranceBlend.blends(in: library.recipes).filter { $0.id != draft.id }
    }

    func offerPro(_ feature: CosmeticProFeature) {
        proFeature = feature
        showsPro = true
    }

    // MARK: Percent

    /// Whether the rows show shares: the recipe is written in percent and
    /// Pro is open. Locked, they show grams; the batch size stays for
    /// when Pro comes back.
    var inPercent: Bool {
        draft.percentBaseGrams != nil && CarePro.shared.isUnlocked(.percentFormula)
    }

    @ViewBuilder var percentSection: some View {
        if CarePro.shared.isUnlocked(.percentFormula) {
            percentControls
        } else {
            Section {
                CareProLockedRow(feature: .percentFormula) { offerPro(.percentFormula) }
            }
        }
    }

    /// Writing the recipe in percent of a batch size, with one position
    /// filling the rest (CosmeticPercentFormula).
    var percentControls: some View {
        Section {
            Toggle(String(localized: "Rezeptur in Prozent", bundle: .module), isOn: Binding(
                get: { draft.percentBaseGrams != nil },
                set: { on in
                    draft = on ? CosmeticPercentFormula.start(draft, materials: library.materialsByID, recipes: library.recipesByID)
                        : CosmeticPercentFormula.stop(draft)
                }))
            if draft.percentBaseGrams != nil {
                DecimalField(title: String(localized: "Ansatzgröße in Gramm", bundle: .module), value: Binding(
                    get: { draft.percentBaseGrams },
                    set: { grams in
                        guard let grams else { return }
                        CosmeticPercentFormula.setBase(grams, in: &draft, materials: library.materialsByID, recipes: library.recipesByID)
                    }))
                Picker(String(localized: "Rest auffüllen mit", bundle: .module), selection: Binding(
                    get: { CosmeticPercentFormula.fillerID(of: draft) ?? "" },
                    set: { id in
                        CosmeticPercentFormula.setFiller(id.isEmpty ? nil : id, in: &draft,
                                                         materials: library.materialsByID, recipes: library.recipesByID)
                    })) {
                    Text(String(localized: "nichts", bundle: .module)).tag("")
                    ForEach(fillerChoices, id: \.id) { choice in
                        Text(choice.name).tag(choice.id)
                    }
                }
                if let sum = CosmeticPercentFormula.sum(of: draft, materials: library.materialsByID, recipes: library.recipesByID) {
                    HStack {
                        Text(String(localized: "Summe", bundle: .module))
                        Spacer()
                        Text(CareFormat.percent(sum))
                            .foregroundStyle(abs(sum - 100) < 0.05 ? Palette.subtitle(colorScheme) : Palette.danger(colorScheme))
                    }
                }
            }
        } footer: {
            Text(String(localized: "Jede Menge als Anteil der Ansatzgröße. Die Zutat für den Rest, meist Wasser, bekommt, was bis 100 % fehlt. Die Summe zählt die erste Konservierung mit; gespeichert wird in Gramm.", bundle: .module))
        }
    }

    /// What can fill the rest: the raw materials of the blocks that are always used.
    var fillerChoices: [PositionChoice] {
        let materials = library.materialsByID, recipes = library.recipesByID
        var choices: [PositionChoice] = []
        for block in draft.blocks {
            for position in block.positions where CosmeticPercentFormula.canFill(position, in: draft) {
                choices.append(PositionChoice(id: position.id, name: CareFormat.name(of: position.content, materials: materials, recipes: recipes)))
            }
        }
        return choices
    }

    // MARK: Blocks

    /// A block's section; nothing once the block is gone (Compose draws a
    /// removed section once more).
    @ViewBuilder
    func blockSection(_ id: String) -> some View {
        if let block = draft.block(id: id) {
            Section(String(localized: "Baustein", bundle: .module)) {
                TextField(String(localized: "Name des Bausteins", bundle: .module),
                          text: Binding(get: { draft.block(id: id)?.name ?? "" }, set: { value in draft.updateBlock(id: id) { $0.name = value } }))
                Picker(String(localized: "Art", bundle: .module), selection: kind(id)) {
                    Text(String(localized: "immer", bundle: .module)).tag(0)
                    Text(String(localized: "wahlweise", bundle: .module)).tag(1)
                    Text(String(localized: "zur Wahl", bundle: .module)).tag(2)
                }
                if case .choice = block.kind {
                    TextField(String(localized: "Gruppe (z. B. Duft)", bundle: .module), text: choiceGroup(id))
                }
                if block.kind == .optional {
                    TextField(String(localized: "Bedingung (z. B. bei trockener Haut)", bundle: .module),
                              text: Binding(get: { draft.block(id: id)?.condition ?? "" }, set: { value in draft.updateBlock(id: id) { $0.condition = value } }))
                }
                ForEach(block.positions, id: \.id) { position in
                    NavigationLink {
                        PositionEditorView(library: library, recipe: $draft, positionID: position.id, inPreservation: false)
                    } label: {
                        PositionSummary(library: library, position: position, recipe: inPercent ? draft : nil)
                    }
                }
                Button(String(localized: "Zutat hinzufügen", bundle: .module)) {
                    let first = library.materials.first?.id ?? ""
                    draft.addPosition(.material(first, CosmeticQuantity(1, .gram)), toBlock: id)
                }
                Button(String(localized: "Baustein löschen", bundle: .module)) {
                    draft.removeBlock(id: id)
                }
                .foregroundStyle(Palette.danger(colorScheme))
            }
        }
    }

    func kind(_ id: String) -> Binding<Int> {
        Binding(get: {
            switch draft.block(id: id)?.kind {
            case .optional: return 1
            case .choice: return 2
            default: return 0
            }
        }, set: { value in
            draft.updateBlock(id: id) { block in
                switch value {
                case 1: block.kind = .optional
                case 2: block.kind = .choice(group: String(localized: "Auswahl", bundle: .module))
                default: block.kind = .fixed
                }
            }
        })
    }

    func choiceGroup(_ id: String) -> Binding<String> {
        Binding(get: {
            if case .choice(let group) = draft.block(id: id)?.kind { return group }
            return ""
        }, set: { value in draft.updateBlock(id: id) { $0.kind = .choice(group: value) } })
    }

    // MARK: Preservation

    @ViewBuilder
    func preservationSection(_ id: String) -> some View {
        if let preservation = draft.preservation(id: id) {
            Section(String(localized: "Konservierung", bundle: .module)) {
                TextField(String(localized: "Name (z. B. Euxyl, Alkohol, ohne)", bundle: .module),
                          text: Binding(get: { draft.preservation(id: id)?.name ?? "" }, set: { value in draft.updatePreservation(id: id) { $0.name = value } }))
                let days = preservation.shelfLifeDays
                Stepper(String(localized: "Haltbar \(days) Tage", bundle: .module),
                        value: Binding(get: { draft.preservation(id: id)?.shelfLifeDays ?? 90 },
                                       set: { value in draft.updatePreservation(id: id) { $0.shelfLifeDays = value } }),
                        in: 1...365)
                Picker(String(localized: "Lagerung", bundle: .module),
                       selection: Binding(get: { draft.preservation(id: id)?.storage ?? .fridge },
                                          set: { value in draft.updatePreservation(id: id) { $0.storage = value } })) {
                    ForEach([CosmeticPreservation.Storage.room, .fridge, .freezer], id: \.self) { storage in
                        Text(storage.title).tag(storage)
                    }
                }
                ForEach(preservation.positions, id: \.id) { position in
                    NavigationLink {
                        PositionEditorView(library: library, recipe: $draft, positionID: position.id, inPreservation: true)
                    } label: {
                        PositionSummary(library: library, position: position, recipe: inPercent ? draft : nil)
                    }
                }
                Button(preservation.positions.isEmpty ? String(localized: "Konservierer hinzufügen", bundle: .module)
                                                      : String(localized: "Weiteren Konservierer hinzufügen", bundle: .module)) {
                    let preservative = library.materials.first { $0.category == .preservative } ?? library.materials.first
                    draft.addPosition(.material(preservative?.id ?? "", CosmeticQuantity(1, .drop)), toPreservation: id)
                }
                Button(String(localized: "Möglichkeit löschen", bundle: .module)) {
                    draft.removePreservation(id: id)
                }
                .foregroundStyle(Palette.danger(colorScheme))
            }
        }
    }
}

/// A position of the recipe by id and name, to pick from.
struct PositionChoice: Hashable {
    let id: String
    let name: String
}

extension CosmeticRecipe {
    /// The positions of the blocks, alternatives included: what a
    /// replacement can take from and a step can add.
    func basePositionChoices(materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) -> [PositionChoice] {
        var choices: [PositionChoice] = []
        for block in blocks {
            for position in block.positions {
                for part in [position] + position.alternatives.flatMap({ $0 }) {
                    choices.append(PositionChoice(id: part.id, name: CareFormat.name(of: part.content, materials: materials, recipes: recipes)))
                }
            }
        }
        return choices
    }

    /// What a step can add: the blocks' positions and the preservatives of
    /// the ways to preserve ("Zum Schluss konservieren").
    func stepPositionChoices(materials: [String: CosmeticMaterial], recipes: [String: CosmeticRecipe]) -> [PositionChoice] {
        var choices = basePositionChoices(materials: materials, recipes: recipes)
        for preservation in preservations {
            for position in preservation.positions {
                let name = CareFormat.name(of: position.content, materials: materials, recipes: recipes)
                choices.append(PositionChoice(id: position.id, name: name == preservation.name ? name : "\(name) – \(preservation.name)"))
            }
        }
        return choices
    }
}

/// A position in the editor's list: name, amount and what else it holds.
struct PositionSummary: View {
    let library: CareLibrary
    let position: CosmeticPosition
    /// The whole recipe when it is written in percent, nil otherwise.
    var recipe: CosmeticRecipe? = nil
    @Environment(\.colorScheme) var colorScheme

    /// The amount, or in a recipe in percent its share ("12,5 %").
    var amount: String {
        if let recipe, let percent = CosmeticPercentFormula.percent(ofPosition: position.id, in: recipe,
                                                                    materials: library.materialsByID, recipes: library.recipesByID) {
            return CareFormat.percent(percent)
        }
        return CareFormat.quantity(position.quantity)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(CareFormat.name(of: position.content, materials: library.materialsByID, recipes: library.recipesByID))
                    .foregroundStyle(Palette.cardTitle(colorScheme))
                Spacer()
                Text(amount)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
            if !summary.isEmpty {
                Text(summary)
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
    }

    /// "1 Alternativen · nur wenn gewählt".
    var summary: String {
        var parts: [String] = []
        if position.fillsRest { parts.append(String(localized: "füllt bis 100 % auf", bundle: .module)) }
        let count = position.alternatives.count
        if count > 0 { parts.append(String(localized: "\(count) Alternativen", bundle: .module)) }
        if position.optional { parts.append(String(localized: "nur wenn gewählt", bundle: .module)) }
        if position.followsDosingRule { parts.append(String(localized: "nach Dosierregel", bundle: .module)) }
        if position.replaces != nil { parts.append(String(localized: "ersetzt eine Zutat", bundle: .module)) }
        return parts.joined(separator: " · ")
    }
}

/// A number typed with a comma or a point, kept as text while typing.
struct DecimalField: View {
    let title: String
    @Binding var value: Double?
    @State var text = ""
    @State var started = false

    var body: some View {
        TextField(title, text: $text)
            .keyboardType(.decimalPad)
            .onAppear {
                guard !started else { return }
                started = true
                text = value.map { CareFormat.number($0) } ?? ""
            }
            .onChange(of: text) { _, typed in
                value = DecimalField.number(typed)
            }
            // Set from outside (a suggestion filled the density): show it, unless
            // the text already means the same number.
            .onChange(of: value) { _, changed in
                guard DecimalField.number(text) != changed else { return }
                text = changed.map { CareFormat.number($0) } ?? ""
            }
    }

    static func number(_ text: String) -> Double? {
        let cleaned = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        return cleaned.isEmpty ? nil : Double(cleaned)
    }
}

/// A raw material or an intermediate, as one picker ("m:" and "r:" ids).
struct ContentPicker: View {
    let library: CareLibrary
    @Binding var content: CosmeticPosition.Content

    var body: some View {
        Picker(String(localized: "Zutat", bundle: .module), selection: tag) {
            ForEach(library.materials, id: \.id) { material in
                Text(material.name).tag("m:" + material.id)
            }
            ForEach(library.recipes.filter { $0.isIntermediate }, id: \.id) { recipe in
                Text(recipe.name).tag("r:" + recipe.id)
            }
        }
    }

    var tag: Binding<String> {
        Binding(get: {
            switch content {
            case .material(let id): return "m:" + id
            case .intermediate(let id): return "r:" + id
            }
        }, set: { tag in
            let id = String(tag.dropFirst(2))
            content = tag.hasPrefix("r:") ? .intermediate(recipeID: id) : .material(id: id)
        })
    }
}

/// Amount, an optional upper end, and the unit, one control per row.
struct QuantityFields: View {
    @Binding var quantity: CosmeticQuantity

    var body: some View {
        DecimalField(title: String(localized: "Menge", bundle: .module),
                     value: Binding(get: { quantity.amount }, set: { quantity.amount = max(0, $0 ?? 0) }))
        DecimalField(title: String(localized: "bis", bundle: .module),
                     value: Binding(get: { quantity.amountMax }, set: { quantity.amountMax = $0 }))
        Picker(String(localized: "Einheit", bundle: .module), selection: $quantity.unit) {
            ForEach(CosmeticQuantity.Unit.allCases, id: \.self) { unit in
                Text(unit.label).tag(unit)
            }
        }
    }
}

/// One position's page: what and how much, "only when chosen", the
/// dosing rule, alternatives (one material or a group in its place) and,
/// in a preservation, the amount it replaces of another position.
struct PositionEditorView: View {
    let library: CareLibrary
    @Binding var recipe: CosmeticRecipe
    let positionID: String
    let inPreservation: Bool
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var position: CosmeticPosition? { recipe.position(id: positionID) }

    func binding<Value>(_ keyPath: WritableKeyPath<CosmeticPosition, Value>, _ fallback: Value) -> Binding<Value> {
        Binding(get: { recipe.position(id: positionID)?[keyPath: keyPath] ?? fallback },
                set: { value in recipe.updatePosition(id: positionID) { $0[keyPath: keyPath] = value } })
    }

    var body: some View {
        if let position {
            form(position)
                .navigationTitle(CareFormat.name(of: position.content, materials: library.materialsByID, recipes: library.recipesByID))
        } else {
            Text(String(localized: "Zutat entfernt", bundle: .module))
                .foregroundStyle(.secondary)
        }
    }

    func form(_ position: CosmeticPosition) -> some View {
        Form {
            Section {
                ContentPicker(library: library, content: binding(\.content, position.content))
                if recipe.percentBaseGrams != nil, CarePro.shared.isUnlocked(.percentFormula) {
                    percentRow(positionID, fixed: position.fillsRest || position.followsDosingRule)
                } else {
                    QuantityFields(quantity: binding(\.quantity, position.quantity))
                }
                Toggle(String(localized: "ca.", bundle: .module), isOn: binding(\.quantity.approximate, false))
            } footer: {
                if position.fillsRest {
                    Text(String(localized: "füllt bis 100 % auf", bundle: .module))
                }
            }
            Section {
                Toggle(String(localized: "nur wenn gewählt", bundle: .module), isOn: binding(\.optional, false))
                if position.optional {
                    TextField(String(localized: "Bedingung (z. B. bei trockener Haut)", bundle: .module), text: binding(\.condition, ""))
                }
                if let rule = dosingRule(position) {
                    let amount = CareFormat.quantity(rule.amount)
                    let grams = CareFormat.number(rule.perGrams)
                    Toggle(isOn: binding(\.followsDosingRule, false)) {
                        VStack(alignment: .leading) {
                            Text(String(localized: "nach Dosierregel", bundle: .module))
                            Text(String(localized: "\(amount /*%@*/) je \(grams /*%@*/) g Produkt", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.subtitle(colorScheme))
                        }
                    }
                }
            }
            // Each alternative keyed by its first part's id, its parts by
            // their own: unique keys, and nothing reached by index.
            ForEach(position.alternatives.compactMap { $0.first?.id }, id: \.self) { key in
                alternativeSection(key)
            }
            Section {
                Button(String(localized: "Alternative hinzufügen", bundle: .module)) {
                    recipe.addAlternative(toPosition: positionID)
                }
            } footer: {
                Text(String(localized: "Eine Alternative ersetzt diese Zutat ganz; sie kann aus mehreren Zutaten bestehen. Gewählt wird auf der Rezeptseite.", bundle: .module))
            }
            if inPreservation {
                replacementSection(position)
            }
            Section {
                Button(String(localized: "Zutat entfernen", bundle: .module)) {
                    recipe.removePosition(id: positionID)
                    dismiss()
                }
                .foregroundStyle(Palette.danger(colorScheme))
            }
        }
    }

    /// The share of a position or a part of an alternative, set through the
    /// whole recipe so the rest is filled again; as text where the recipe
    /// sets it (the rest, a dosing rule).
    @ViewBuilder
    func percentRow(_ id: String, fixed: Bool) -> some View {
        let percent = CosmeticPercentFormula.percent(ofPosition: id, in: recipe, materials: library.materialsByID, recipes: library.recipesByID)
        if fixed {
            HStack {
                Text(String(localized: "Anteil", bundle: .module))
                Spacer()
                Text(percent.map { CareFormat.percent($0) } ?? "–")
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        } else {
            DecimalField(title: String(localized: "Anteil in %", bundle: .module), value: Binding(
                get: { CosmeticPercentFormula.percent(ofPosition: id, in: recipe, materials: library.materialsByID, recipes: library.recipesByID) },
                set: { value in
                    guard let value else { return }
                    CosmeticPercentFormula.setPercent(value, ofPosition: id, in: &recipe,
                                                      materials: library.materialsByID, recipes: library.recipesByID)
                }))
        }
    }

    func dosingRule(_ position: CosmeticPosition) -> CosmeticMaterial.DosingRule? {
        guard case .material(let id) = position.content else { return nil }
        return library.materialsByID[id]?.dosingRule
    }

    // MARK: Alternatives

    func part<Value>(_ partID: String, _ keyPath: WritableKeyPath<CosmeticPosition, Value>, _ fallback: Value) -> Binding<Value> {
        Binding(get: {
            recipe.alternative(holding: partID, ofPosition: positionID)?.first { $0.id == partID }?[keyPath: keyPath] ?? fallback
        }, set: { value in
            recipe.updatePart(id: partID, ofPosition: positionID) { $0[keyPath: keyPath] = value }
        })
    }

    /// The alternative holding the part `key`; nothing once it is gone.
    @ViewBuilder
    func alternativeSection(_ key: String) -> some View {
        if let position = recipe.position(id: positionID),
           let number = position.alternatives.firstIndex(where: { $0.contains { $0.id == key } }).map({ $0 + 1 }),
           let alternative = recipe.alternative(holding: key, ofPosition: positionID) {
            Section(String(localized: "Alternative \(number)", bundle: .module)) {
                ForEach(alternative.map { $0.id }, id: \.self) { partID in
                    ContentPicker(library: library, content: part(partID, \.content, position.content))
                    if recipe.percentBaseGrams != nil, CarePro.shared.isUnlocked(.percentFormula) {
                        percentRow(partID, fixed: false)
                    } else {
                        QuantityFields(quantity: part(partID, \.quantity, position.quantity))
                    }
                    if alternative.count > 1 {
                        Button(String(localized: "Zutat entfernen", bundle: .module)) {
                            recipe.removePart(id: partID, ofPosition: positionID)
                        }
                        .foregroundStyle(Palette.danger(colorScheme))
                    }
                }
                Button(String(localized: "Zutat dazu (z. B. Kakaobutter und Bienenwachs)", bundle: .module)) {
                    let first = library.materials.first?.id ?? ""
                    recipe.addPart(.material(first, position.quantity), toAlternativeHolding: key, ofPosition: positionID)
                }
                Button(String(localized: "Alternative löschen", bundle: .module)) {
                    recipe.removeAlternative(holding: key, ofPosition: positionID)
                }
                .foregroundStyle(Palette.danger(colorScheme))
            }
        }
    }

    // MARK: Replacement

    func replacementSection(_ position: CosmeticPosition) -> some View {
        let choices = recipe.basePositionChoices(materials: library.materialsByID, recipes: library.recipesByID)
        return Section {
            Picker(String(localized: "Ersetzt", bundle: .module),
                   selection: Binding(get: { recipe.position(id: positionID)?.replaces?.positionID ?? "" },
                                      set: { id in
                                          recipe.updatePosition(id: positionID) { position in
                                              position.replaces = id.isEmpty ? nil
                                                  : CosmeticPosition.Replacement(positionID: id, quantity: position.replaces?.quantity ?? position.quantity)
                                          }
                                      })) {
                Text(String(localized: "nichts", bundle: .module)).tag("")
                ForEach(choices, id: \.id) { choice in
                    Text(choice.name).tag(choice.id)
                }
            }
            if position.replaces != nil {
                QuantityFields(quantity: Binding(get: { recipe.position(id: positionID)?.replaces?.quantity ?? position.quantity },
                                                 set: { value in recipe.updatePosition(id: positionID) { $0.replaces?.quantity = value } }))
            }
        } header: {
            Text(String(localized: "Ersatz", bundle: .module))
        } footer: {
            Text(String(localized: "Zum Beispiel: Basiswasser ersetzt 11 ml Wasser. Die Menge wird von der gewählten Zutat abgezogen, die Gesamtmenge bleibt gleich.", bundle: .module))
        }
    }
}

// MARK: Steps

/// A step in the editor's list: its text and what else it holds.
struct StepSummary: View {
    let step: CosmeticStep
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(step.text.isEmpty ? String(localized: "Neuer Schritt", bundle: .module) : step.text)
                .foregroundStyle(step.text.isEmpty ? Palette.subtitle(colorScheme) : Palette.cardTitle(colorScheme))
                .lineLimit(2)
            if !details.isEmpty {
                Text(details)
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
    }

    var details: String {
        var parts: [String] = []
        if let temperature = step.temperature { parts.append("\(CareFormat.number(temperature.celsius)) °C") }
        if let wait = step.waitMinutes {
            let text = CareFormat.range(wait)
            parts.append(String(localized: "\(text /*%@*/) min", bundle: .module))
        }
        if let rest = step.restHours {
            let text = CareFormat.range(rest)
            parts.append(String(localized: "\(text /*%@*/) h Ruhe", bundle: .module))
        }
        let after = step.after.count
        if after > 0 { parts.append(String(localized: "nach \(after) Schritten", bundle: .module)) }
        let tips = step.troubleshooting.count
        if tips > 0 { parts.append(String(localized: "\(tips) Hinweise", bundle: .module)) }
        return parts.joined(separator: " · ")
    }
}

/// One step's page: the text, a temperature, waiting and resting times,
/// the positions it adds, the steps it waits for and tips; moving it up
/// and removing it (Android has no list editing mode for that).
struct StepEditorView: View {
    let library: CareLibrary
    @Binding var recipe: CosmeticRecipe
    let stepID: String
    @State var tips = ""
    @State var tipsLoaded = false
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var index: Int? { recipe.steps.firstIndex { $0.id == stepID } }

    func binding<Value>(_ keyPath: WritableKeyPath<CosmeticStep, Value>, _ fallback: Value) -> Binding<Value> {
        Binding(get: { recipe.step(id: stepID)?[keyPath: keyPath] ?? fallback },
                set: { value in recipe.updateStep(id: stepID) { $0[keyPath: keyPath] = value } })
    }

    var body: some View {
        if let index {
            form(recipe.steps[index], at: index)
                .navigationTitle(String(localized: "Schritt", bundle: .module))
                .onAppear {
                    guard !tipsLoaded else { return }
                    tipsLoaded = true
                    tips = recipe.steps[index].troubleshooting.joined(separator: "\n")
                }
        } else {
            Text(String(localized: "Schritt entfernt", bundle: .module))
                .foregroundStyle(.secondary)
        }
    }

    func form(_ step: CosmeticStep, at index: Int) -> some View {
        let positions = recipe.stepPositionChoices(materials: library.materialsByID, recipes: library.recipesByID)
        let earlier = Array(recipe.steps.prefix(index))
        return Form {
            Section {
                TextField(String(localized: "Was ist zu tun?", bundle: .module), text: binding(\.text, ""), axis: .vertical)
            }
            Section(String(localized: "Temperatur", bundle: .module)) {
                Picker(String(localized: "Temperatur", bundle: .module), selection: direction) {
                    Text(String(localized: "keine", bundle: .module)).tag(0)
                    Text(String(localized: "erwärmen auf", bundle: .module)).tag(1)
                    Text(String(localized: "abkühlen auf", bundle: .module)).tag(2)
                }
                if let temperature = step.temperature {
                    let degrees = CareFormat.number(temperature.celsius)
                    Stepper(String(localized: "\(degrees /*%@*/) °C", bundle: .module),
                            value: Binding(get: { recipe.step(id: stepID)?.temperature?.celsius ?? temperature.celsius },
                                           set: { value in recipe.updateStep(id: stepID) { $0.temperature?.celsius = value } }),
                            in: 20...95, step: 5)
                }
            }
            Section {
                rangeRows(String(localized: "Warten (Minuten)", bundle: .module), binding(\.waitMinutes, nil), initial: 2...3, limit: 0...120)
                rangeRows(String(localized: "Ruhen lassen (Stunden)", bundle: .module), binding(\.restHours, nil), initial: 2...4, limit: 0...48)
            } header: {
                Text(String(localized: "Zeit", bundle: .module))
            } footer: {
                Text(String(localized: "Warten: ein Timer im Rührmodus, z. B. Quellen lassen. Ruhen: eine Erinnerung, z. B. Durchhärten im Kühlschrank.", bundle: .module))
            }
            if !positions.isEmpty {
                Section(String(localized: "Kommt in diesem Schritt dazu", bundle: .module)) {
                    ForEach(positions, id: \.id) { choice in
                        Toggle(choice.name, isOn: member(choice.id, of: \.positionIDs))
                    }
                }
            }
            if !earlier.isEmpty {
                Section {
                    ForEach(earlier, id: \.id) { other in
                        Toggle(other.text.isEmpty ? String(localized: "Neuer Schritt", bundle: .module) : other.text,
                               isOn: member(other.id, of: \.after))
                    }
                } header: {
                    Text(String(localized: "Erst wenn fertig", bundle: .module))
                } footer: {
                    Text(String(localized: "Ohne Auswahl folgt der Schritt dem vorigen. Wartet ein Schritt auf mehrere, laufen diese nebeneinander, z. B. Fettphase und Wasser erwärmen.", bundle: .module))
                }
            }
            Section(String(localized: "Was tun, wenn …", bundle: .module)) {
                TextField(String(localized: "Eine Zeile je Hinweis, z. B. zu dick: etwas Wasser", bundle: .module), text: $tips, axis: .vertical)
                    .onChange(of: tips) { _, text in
                        recipe.updateStep(id: stepID) {
                            $0.troubleshooting = text.split(separator: "\n")
                                .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                        }
                    }
            }
            Section {
                if index > 0 {
                    Button(String(localized: "Nach oben", bundle: .module)) {
                        recipe.moveStep(id: stepID, by: -1)
                    }
                }
                if index < recipe.steps.count - 1 {
                    Button(String(localized: "Nach unten", bundle: .module)) {
                        recipe.moveStep(id: stepID, by: 1)
                    }
                }
                Button(String(localized: "Schritt löschen", bundle: .module)) {
                    recipe.removeStep(id: stepID)
                    dismiss()
                }
                .foregroundStyle(Palette.danger(colorScheme))
            }
        }
    }

    var direction: Binding<Int> {
        Binding(get: {
            switch recipe.step(id: stepID)?.temperature?.direction {
            case .heatTo: return 1
            case .coolTo: return 2
            default: return 0
            }
        }, set: { value in
            recipe.updateStep(id: stepID) { step in
                let celsius = step.temperature?.celsius
                switch value {
                case 1: step.temperature = .init(celsius ?? 70, .heatTo)
                case 2: step.temperature = .init(celsius ?? 30, .coolTo)
                default: step.temperature = nil
                }
            }
        })
    }

    /// A toggle for a range, and two steppers for its ends once on.
    @ViewBuilder
    func rangeRows(_ title: String, _ range: Binding<ClosedRange<Double>?>, initial: ClosedRange<Double>,
                   limit: ClosedRange<Double>) -> some View {
        Toggle(title, isOn: Binding(get: { range.wrappedValue != nil }, set: { range.wrappedValue = $0 ? initial : nil }))
        if let current = range.wrappedValue {
            let from = CareFormat.number(current.lowerBound)
            let to = CareFormat.number(current.upperBound)
            Stepper(String(localized: "von \(from /*%@*/)", bundle: .module),
                    value: Binding(get: { current.lowerBound },
                                   set: { range.wrappedValue = min($0, current.upperBound)...current.upperBound }),
                    in: limit, step: 1)
            Stepper(String(localized: "bis \(to /*%@*/)", bundle: .module),
                    value: Binding(get: { current.upperBound },
                                   set: { range.wrappedValue = current.lowerBound...max($0, current.lowerBound) }),
                    in: limit, step: 1)
        }
    }

    func member(_ id: String, of keyPath: WritableKeyPath<CosmeticStep, [String]>) -> Binding<Bool> {
        Binding(get: { recipe.step(id: stepID)?[keyPath: keyPath].contains(id) ?? false },
                set: { on in
                    recipe.updateStep(id: stepID) { step in
                        if on {
                            if !step[keyPath: keyPath].contains(id) { step[keyPath: keyPath].append(id) }
                        } else {
                            step[keyPath: keyPath].removeAll { $0 == id }
                        }
                    }
                })
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
