import BakePlannerCore
import SwiftUI

/// One raw material's values, as on the iPhone (MaterialEditorView there):
/// name, category and other names, INCI names for the label, the values
/// that turn spoons and drops into grams, the usual share for the hints,
/// whether it makes a product more sensitive, a handling note; merging a
/// duplicate into another material and deleting it.
struct MaterialEditorView: View {
    let library: CareLibrary
    let isNew: Bool
    @State var draft: CosmeticMaterial
    @State var synonyms: String
    @State var inci: String
    @State var allergens: String
    @State var handling: String
    @State var shareFrom: Double?
    @State var shareTo: Double?
    @State var phFrom: Double?
    @State var phTo: Double?
    /// The pack size as typed and whether it is in millilitres (kept as grams).
    @State var packAmount: Double?
    @State var packInMl = false
    @State var mergeTargetID = ""
    @State var asksMerge = false
    @State var asksDelete = false
    /// Called after the material went (merged or deleted), to leave its page.
    let onGone: () -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    init(library: CareLibrary, material: CosmeticMaterial, isNew: Bool, onGone: @escaping () -> Void = {}) {
        self.library = library
        self.isNew = isNew
        self.onGone = onGone
        _draft = State(initialValue: material)
        _synonyms = State(initialValue: material.synonyms.joined(separator: ", "))
        _inci = State(initialValue: material.inci.map { $0.name }.joined(separator: ", "))
        _allergens = State(initialValue: CosmeticAllergens.text(material.allergens ?? [], decimalSeparator: AppSettings.locale.decimalSeparator ?? "."))
        _phFrom = State(initialValue: material.effectivePHRange.map { $0.lowerBound })
        _phTo = State(initialValue: material.effectivePHRange.map { $0.upperBound })
        _packAmount = State(initialValue: material.packGrams)
        _handling = State(initialValue: material.notes.filter { $0.kind == .handling }.map { $0.text }.joined(separator: "\n"))
        _shareFrom = State(initialValue: material.usageRange.map { $0.lowerBound * 100 })
        _shareTo = State(initialValue: material.usageRange.map { $0.upperBound * 100 })
    }

    /// The other materials, those of the same category first.
    var mergeCandidates: [CosmeticMaterial] {
        let others = library.materials.filter { $0.id != draft.id }
        return others.filter { $0.category == draft.category } + others.filter { $0.category != draft.category }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(String(localized: "Name", bundle: .module), text: $draft.name)
                    Picker(String(localized: "Kategorie", bundle: .module), selection: $draft.category) {
                        ForEach(CosmeticMaterial.Category.allCases, id: \.self) { category in
                            Text(category.title).tag(category)
                        }
                    }
                    TextField(String(localized: "Andere Namen, durch Komma getrennt", bundle: .module), text: $synonyms)
                }
                Section {
                    TextField(String(localized: "INCI-Namen, durch Komma getrennt", bundle: .module), text: $inci, axis: .vertical)
                    if inci.trimmingCharacters(in: .whitespaces).isEmpty, let known = CosmeticInciCatalog.suggestion(for: draft.name) {
                        Button {
                            takeSuggestion(known)
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(String(localized: "Vorschlag übernehmen", bundle: .module))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Palette.accentText(colorScheme))
                                Text(known.inci.joined(separator: ", "))
                                    .font(.footnote)
                                    .foregroundStyle(Palette.subtitle(colorScheme))
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "INCI", bundle: .module))
                } footer: {
                    Text(String(localized: "Wie auf dem Etikett des Rohstoffs; bei Mischungen alle Namen in der Reihenfolge des Etiketts.", bundle: .module))
                }
                Section {
                    TextField(String(localized: "Allergene mit Anteil, z. B. Linalool 30 %, Limonene 0,5 %", bundle: .module), text: $allergens, axis: .vertical)
                } header: {
                    Text(String(localized: "Duftstoff-Allergene", bundle: .module))
                } footer: {
                    Text(String(localized: "Die 26 deklarationspflichtigen Duftstoffe der EU (Linalool, Limonene, Citral, Geraniol …) mit ihrem Anteil am Rohstoff, aus dem Datenblatt. Übersteigen sie im Produkt die Schwelle, stehen sie auf dem Etikett.", bundle: .module))
                }
                if draft.category == .preservative {
                    Section {
                        labeled(String(localized: "von", bundle: .module), $phFrom)
                        labeled(String(localized: "bis", bundle: .module), $phTo)
                    } header: {
                        Text(String(localized: "Wirksam bei pH", bundle: .module))
                    } footer: {
                        Text(String(localized: "Die Rezeptseite warnt, wenn der Ziel-pH eines Rezepts außerhalb liegt.", bundle: .module))
                    }
                }
                if draft.takesHLB {
                    Section {
                        labeled(draft.isOilPhase ? String(localized: "Erforderlicher HLB", bundle: .module)
                                                 : String(localized: "HLB-Wert", bundle: .module), $draft.hlb)
                    } header: {
                        Text(String(localized: "HLB", bundle: .module))
                    } footer: {
                        Text(draft.isOilPhase
                             ? String(localized: "Der HLB, den eine Öl-in-Wasser-Emulsion mit diesem Rohstoff braucht (z. B. Jojobaöl 6,5). Damit prüft die Rezeptseite die Emulgatoren.", bundle: .module)
                             : String(localized: "Vom Datenblatt des Emulgators. Damit prüft die Rezeptseite, ob die Emulgatoren zu den Ölen passen.", bundle: .module))
                    }
                }
                Section {
                    labeled(String(localized: "Dichte (g/ml)", bundle: .module), $draft.density)
                    labeled(String(localized: "Schüttgewicht mit Löffel (g/ml)", bundle: .module), $draft.bulkDensity)
                    labeled(String(localized: "Tropfen je ml", bundle: .module), $draft.dropsPerMl)
                } header: {
                    Text(String(localized: "Umrechnung", bundle: .module))
                } footer: {
                    Text(String(localized: "Leer lassen für Schätzwerte der Kategorie; dann steht ≈ vor den Gramm.", bundle: .module))
                }
                Section(String(localized: "Üblicher Anteil im Produkt (%)", bundle: .module)) {
                    labeled(String(localized: "von", bundle: .module), $shareFrom)
                    labeled(String(localized: "bis", bundle: .module), $shareTo)
                }
                Section {
                    let symbol = CareFormat.currencySymbol
                    labeled(String(localized: "Preis je Packung (\(symbol /*%@*/))", bundle: .module), $draft.packPrice)
                    HStack {
                        Text(String(localized: "Packungsinhalt", bundle: .module))
                        Spacer()
                        DecimalField(title: "", value: $packAmount)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Picker(String(localized: "Einheit", bundle: .module), selection: $packInMl) {
                            Text(verbatim: "g").tag(false)
                            Text(verbatim: "ml").tag(true)
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        .frame(width: 110)
                    }
                } header: {
                    Text(String(localized: "Preis", bundle: .module))
                } footer: {
                    Text(String(localized: "Daraus rechnet die Rezeptseite, was ein Ansatz kostet. Milliliter werden über die Dichte in Gramm umgerechnet.", bundle: .module))
                }
                Section {
                    Toggle(String(localized: "Macht das Produkt anfälliger (z. B. Lecithin)", bundle: .module), isOn: $draft.makesProductSensitive)
                    TextField(String(localized: "Verarbeitung (z. B. vorher erwärmen)", bundle: .module), text: $handling, axis: .vertical)
                }
                if !isNew {
                    mergeSection
                    Section {
                        Button(String(localized: "Rohstoff löschen", bundle: .module)) { asksDelete = true }
                            .foregroundStyle(Palette.danger(colorScheme))
                    }
                }
            }
            .navigationTitle(draft.name.isEmpty ? String(localized: "Neuer Rohstoff", bundle: .module) : draft.name)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Sichern", bundle: .module)) {
                        if library.save(finished()) { dismiss() }
                    }
                    .disabled(draft.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .confirmationDialog(String(localized: "Zusammenführen?", bundle: .module), isPresented: $asksMerge, titleVisibility: .visible) {
                Button(String(localized: "Zusammenführen", bundle: .module)) {
                    if library.mergeMaterial(draft.id, into: mergeTargetID) {
                        dismiss()
                        onGone()
                    }
                }
                Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { }
            } message: {
                let name = draft.name
                let target = library.materialsByID[mergeTargetID]?.name ?? ""
                Text(String(localized: "„\(name /*%@*/)“ geht in „\(target /*%@*/)“ auf: Rezepte und Vorrat werden übernommen, der Name bleibt als Synonym.", bundle: .module))
            }
            .confirmationDialog(String(localized: "Rohstoff löschen?", bundle: .module), isPresented: $asksDelete, titleVisibility: .visible) {
                if library.recipes(using: draft.id).isEmpty {
                    Button(String(localized: "Löschen", bundle: .module), role: .destructive) {
                        library.deleteMaterial(id: draft.id)
                        dismiss()
                        onGone()
                    }
                }
                Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { }
            } message: {
                let users = library.recipes(using: draft.id).map { $0.name }
                if users.isEmpty {
                    Text(String(localized: "Mit dem Rohstoff geht auch sein Vorrat.", bundle: .module))
                } else {
                    let name = draft.name
                    let names = users.joined(separator: ", ")
                    Text(String(localized: "„\(name /*%@*/)“ steht in \(names /*%@*/). Führe ihn mit einem anderen Rohstoff zusammen; die Rezepte verwenden dann den anderen.", bundle: .module))
                }
            }
        }
    }

    var mergeSection: some View {
        Section {
            Picker(String(localized: "Mit", bundle: .module), selection: $mergeTargetID) {
                Text(String(localized: "bitte wählen", bundle: .module)).tag("")
                ForEach(mergeCandidates, id: \.id) { material in
                    Text(material.name).tag(material.id)
                }
            }
            Button(String(localized: "Zusammenführen", bundle: .module)) { asksMerge = true }
                .disabled(mergeTargetID.isEmpty)
        } header: {
            Text(String(localized: "Zusammenführen", bundle: .module))
        } footer: {
            let count = library.recipes(using: draft.id).count
            Text(count == 0 ? String(localized: "Für doppelte Rohstoffe, z. B. nach einem Import.", bundle: .module)
                            : String(localized: "Für doppelte Rohstoffe, z. B. nach einem Import. Verwendet in \(count) Rezepten.", bundle: .module))
        }
    }

    func labeled(_ title: String, _ value: Binding<Double?>) -> some View {
        HStack {
            Text(title)
            Spacer()
            DecimalField(title: "", value: value)
                .multilineTextAlignment(.trailing)
                .frame(width: 100)
        }
    }

    /// What the catalog knows about the name: INCI names, and the
    /// allergens, density and category where the draft has none yet.
    func takeSuggestion(_ known: CosmeticInciCatalog.Entry) {
        inci = known.inci.joined(separator: ", ")
        if allergens.isEmpty, let list = known.allergens, !list.isEmpty {
            allergens = CosmeticAllergens.text(list, decimalSeparator: AppSettings.locale.decimalSeparator ?? ".")
        }
        if draft.density == nil { draft.density = known.density }
        if draft.category == .other { draft.category = known.category }
    }

    func finished() -> CosmeticMaterial {
        var material = draft
        func list(_ text: String) -> [String] {
            text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        }
        material.synonyms = list(synonyms)
        // Shares the starter data or an earlier edit gave stay with their names.
        material.inci = list(inci).map { name in material.inci.first { $0.name == name } ?? .init(name) }
        let parsedAllergens = CosmeticAllergens.parse(allergens)
        // Nil stays nil while nothing was typed, so a later build's starter values can still fill it.
        material.allergens = parsedAllergens.isEmpty ? (material.allergens == nil ? nil : []) : parsedAllergens
        if material.category == .preservative, let from = phFrom, let to = phTo, from > 0 || to > 0 {
            material.effectivePHRange = min(from, to)...max(from, to)
        } else {
            material.effectivePHRange = nil
        }
        if !material.takesHLB { material.hlb = nil }
        if let amount = packAmount, amount > 0 {
            material.packGrams = packInMl ? material.grams(ofMilliliters: amount) : amount
        } else {
            material.packGrams = nil
        }
        let others = material.notes.filter { $0.kind != .handling }
        let text = handling.trimmingCharacters(in: .whitespacesAndNewlines)
        material.notes = (text.isEmpty ? [] : [.init(.handling, text)]) + others
        if let from = shareFrom, let to = shareTo, from >= 0, to >= 0 {
            material.usageRange = min(from, to) / 100...max(from, to) / 100
        } else if shareFrom == nil && shareTo == nil {
            material.usageRange = nil
        }
        return material
    }
}

/// The bottles and bags of one material on the shelf, kept as soon as they
/// are added or removed, as on the iPhone.
struct MaterialStockSection: View {
    let library: CareLibrary
    let material: CosmeticMaterial
    @State var amount: Double?
    @State var unit = CosmeticQuantity.Unit.gram
    @State var hasDate = false
    @State var bestBefore = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    /// New for every item added: the amount field starts empty again.
    @State var fieldID = UUID()
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Section {
            ForEach(library.stockItems(of: material.id), id: \.id) { item in
                HStack {
                    Text(CareFormat.grams(item.grams, estimated: false))
                    Spacer()
                    if let date = item.bestBefore {
                        let day = date.shortDay
                        Text(String(localized: "bis \(day /*%@*/)", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(PantryShelfLife.of(date).needsAttention ? Palette.warning(colorScheme) : Palette.subtitle(colorScheme))
                    }
                    Button {
                        library.deleteStockItem(id: item.id)
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(Palette.danger(colorScheme))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(String(localized: "Löschen", bundle: .module)))
                }
            }
            DecimalField(title: String(localized: "Menge", bundle: .module), value: $amount)
                .id(fieldID)
            Picker(String(localized: "Einheit", bundle: .module), selection: $unit) {
                Text(CosmeticQuantity.Unit.gram.label).tag(CosmeticQuantity.Unit.gram)
                Text(CosmeticQuantity.Unit.milliliter.label).tag(CosmeticQuantity.Unit.milliliter)
            }
            Toggle(String(localized: "Mit Haltbarkeitsdatum", bundle: .module), isOn: $hasDate)
            if hasDate {
                DatePicker(String(localized: "Haltbar bis", bundle: .module), selection: $bestBefore, displayedComponents: .date)
            }
            Button(String(localized: "In den Vorrat", bundle: .module)) { add() }
                .disabled((amount ?? 0) <= 0)
        } header: {
            Text(String(localized: "Vorrat", bundle: .module))
        } footer: {
            Text(String(localized: "Nur Rohstoffe mit Vorrat werden beim Herstellen abgebucht und als fehlend gemeldet.", bundle: .module))
        }
    }

    func add() {
        guard let amount, amount > 0 else { return }
        let grams = CosmeticQuantityConverter.grams(of: CosmeticQuantity(amount, unit), material)?.grams ?? amount
        if library.save(CosmeticStockItem(materialID: material.id, grams: grams, bestBefore: hasDate ? bestBefore : nil)) {
            self.amount = nil
            fieldID = UUID()
        }
    }
}
