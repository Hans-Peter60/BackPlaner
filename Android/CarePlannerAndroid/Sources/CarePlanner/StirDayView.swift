import BakePlannerCore
import SwiftUI

/// Planning a stirring day, as on the iPhone (StirDayView.swift there):
/// what to refill (used-up products and empty intermediates are
/// suggested), each recipe's size and choices, the intermediates the
/// products need filled in by the plan, and all raw materials against the
/// shelf. "Rühren" stirs the whole day; at its end every batch is made at
/// once. The plan is kept, so it can be planned now and stirred later.
struct StirDayView: View {
    let library: CareLibrary
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    /// A day not yet kept: it is kept with its first recipe.
    @State var fresh = CosmeticStirDay(createdAt: Date())
    @State var stirring = false
    @State var stirID = UUID()
    @State var asksDiscard = false

    var day: CosmeticStirDay { library.stirDay ?? fresh }

    var suggestions: [CosmeticRecipe] {
        let planned = Set(day.entries.map { $0.recipeID })
        return CosmeticStirDayPlanning.suggestions(recipes: library.recipes, batches: library.batches)
            .filter { !planned.contains($0.id) }
    }

    var addable: [CosmeticRecipe] {
        let planned = Set(day.entries.filter { !$0.isAutomatic }.map { $0.recipeID })
        let free = library.recipes.filter { !planned.contains($0.id) }
        return free.filter { !$0.isIntermediate } + free.filter { $0.isIntermediate }
    }

    var body: some View {
        NavigationStack {
            List {
                if day.entries.isEmpty {
                    Section {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(String(localized: "Noch nichts geplant", bundle: .module))
                                .font(.headline)
                            Text(String(localized: "Wähle die Rezepte, die du zusammen rühren willst. Halbfertigprodukte, die sie brauchen, plant CremePlanner mit ein.", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.subtitle(colorScheme))
                        }
                    }
                }
                if !suggestions.isEmpty {
                    Section {
                        ForEach(suggestions, id: \.id) { recipe in
                            Button("+ " + recipe.name) { add(recipe) }
                        }
                    } header: {
                        Text(String(localized: "Nachfüllen", bundle: .module))
                    } footer: {
                        Text(String(localized: "Aufgebrauchte Produkte und leere Halbfertigprodukte.", bundle: .module))
                    }
                }
                if !day.entries.isEmpty {
                    Section(String(localized: "Rezepte", bundle: .module)) {
                        ForEach(CosmeticStirDayPlanning.ordered(day.entries, recipes: library.recipesByID), id: \.id) { entry in
                            NavigationLink {
                                StirDayEntryView(library: library, entryID: entry.id)
                            } label: {
                                entryRow(entry)
                            }
                        }
                    }
                }
                Section {
                    Menu {
                        ForEach(addable, id: \.id) { recipe in
                            Button(recipe.name) { add(recipe) }
                        }
                    } label: {
                        Text(String(localized: "Rezept hinzufügen", bundle: .module))
                    }
                }
                if !day.entries.isEmpty {
                    materialsSection
                    Section {
                        Button(String(localized: "Rühren", bundle: .module)) {
                            stirID = UUID()
                            stirring = true
                        }
                        Button(String(localized: "Plan verwerfen", bundle: .module)) { asksDiscard = true }
                            .foregroundStyle(Palette.danger(colorScheme))
                    }
                }
            }
            .navigationTitle(String(localized: "Rührtag", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
            }
            .appSheet(isPresented: $stirring, backDismissDisabled: true) {
                StirModeView(library: library, day: day)
                    .id(stirID)
            }
            .confirmationDialog(String(localized: "Plan verwerfen?", bundle: .module), isPresented: $asksDiscard, titleVisibility: .visible) {
                Button(String(localized: "Verwerfen", bundle: .module), role: .destructive) {
                    library.deleteStirDay(id: day.id)
                    fresh = CosmeticStirDay(createdAt: Date())
                }
                Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { }
            }
        }
    }

    func entryRow(_ entry: CosmeticStirDay.Entry) -> some View {
        let recipe = library.recipe(id: entry.recipeID)
        let grams = recipe.map {
            CosmeticComposer.compose($0, entry.selection, factor: entry.factor, materials: library.materialsByID,
                                     recipes: library.recipesByID).totalGrams
        } ?? 0
        let factor = CareFormat.number(entry.factor)
        let weight = CareFormat.grams(grams, estimated: true)
        return VStack(alignment: .leading, spacing: 2) {
            Text(recipe?.name ?? String(localized: "Unbekanntes Rezept", bundle: .module))
                .foregroundStyle(Palette.cardTitle(colorScheme))
            Text(String(localized: "\(factor /*%@*/) × Rezept · \(weight /*%@*/)", bundle: .module))
                .font(.footnote)
                .foregroundStyle(Palette.subtitle(colorScheme))
            if entry.isAutomatic {
                Text(String(localized: "Für die Produkte nötig", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.accentText(colorScheme))
            }
        }
    }

    var materialsSection: some View {
        let needs = CosmeticStirDayPlanning.needs(day, recipes: library.recipesByID, materials: library.materialsByID)
        let missing = CosmeticStirDayPlanning.missing(day, recipes: library.recipesByID, materials: library.materialsByID,
                                                      items: library.stockItems)
        let materials = library.materialsByID
        let ids = needs.keys.sorted { (materials[$0]?.name ?? $0).localizedStandardCompare(materials[$1]?.name ?? $1) == .orderedAscending }
        return Section {
            ForEach(ids, id: \.self) { id in
                HStack {
                    Text(materials[id]?.name ?? id)
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(CareFormat.grams(needs[id] ?? 0, estimated: true))
                        if let lack = missing[id] {
                            let grams = CareFormat.grams(lack, estimated: true)
                            Text(String(localized: "fehlen \(grams /*%@*/)", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.warning(colorScheme))
                        }
                    }
                }
            }
            if !missing.isEmpty {
                if missing.keys.allSatisfy({ id in library.shoppingList.contains { $0.materialID == id } }) {
                    Text(String(localized: "Auf der Einkaufsliste", bundle: .module))
                        .foregroundStyle(Palette.good(colorScheme))
                } else {
                    Button(String(localized: "Fehlendes auf die Einkaufsliste", bundle: .module)) {
                        library.addToShoppingList(missing)
                    }
                }
            }
        } header: {
            Text(String(localized: "Rohstoffe für den Tag", bundle: .module))
        } footer: {
            Text(String(localized: "Mit den Rohstoffen der Halbfertigprodukte des Tages; was die Produkte daraus nehmen, zählt nicht doppelt.", bundle: .module))
        }
    }

    func add(_ recipe: CosmeticRecipe) {
        var changed = day
        changed.entries.append(CosmeticStirDayPlanning.entry(for: recipe, batches: library.batches))
        library.save(changed)
    }
}

/// One recipe of the stirring day: its size and choices, kept as soon as
/// they change; removing it from the plan.
struct StirDayEntryView: View {
    let library: CareLibrary
    let entryID: String
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var entry: CosmeticStirDay.Entry? { library.stirDay?.entries.first { $0.id == entryID } }

    var body: some View {
        if let entry, let recipe = library.recipe(id: entry.recipeID) {
            Form {
                if entry.isAutomatic {
                    Section {
                        let factor = CareFormat.number(entry.factor)
                        Text(String(localized: "\(factor /*%@*/) × Rezept", bundle: .module))
                    } footer: {
                        Text(String(localized: "CremePlanner rechnet die Menge aus dem, was die Produkte brauchen und der Vorrat nicht hat.", bundle: .module))
                    }
                } else {
                    Section(String(localized: "Ansatzgröße", bundle: .module)) {
                        let factor = CareFormat.number(entry.factor)
                        Stepper(String(localized: "\(factor /*%@*/) × Rezept", bundle: .module),
                                value: binding(\.factor, entry.factor), in: 0.25...10, step: 0.25)
                    }
                }
                if SelectionFields.hasChoices(recipe) {
                    Section(String(localized: "Auswahl", bundle: .module)) {
                        SelectionFields(library: library, recipe: recipe, selection: binding(\.selection, entry.selection))
                    }
                }
                if !entry.isAutomatic {
                    Section {
                        Button(String(localized: "Entfernen", bundle: .module)) { remove() }
                            .foregroundStyle(Palette.danger(colorScheme))
                    }
                }
            }
            .navigationTitle(recipe.name)
        } else {
            Text(String(localized: "Nicht mehr im Plan", bundle: .module))
                .foregroundStyle(.secondary)
        }
    }

    /// A value of the entry, kept in the plan as soon as it changes.
    func binding<Value>(_ keyPath: WritableKeyPath<CosmeticStirDay.Entry, Value>, _ fallback: Value) -> Binding<Value> {
        Binding(get: { library.stirDay?.entries.first { $0.id == entryID }?[keyPath: keyPath] ?? fallback },
                set: { value in
                    guard var current = library.stirDay, let index = current.entries.firstIndex(where: { $0.id == entryID }) else { return }
                    current.entries[index][keyPath: keyPath] = value
                    library.save(current)
                })
    }

    func remove() {
        guard var day = library.stirDay else { return }
        day.entries.removeAll { $0.id == entryID }
        if day.entries.contains(where: { !$0.isAutomatic }) {
            library.save(day)
        } else {
            library.deleteStirDay(id: day.id)
        }
        dismiss()
    }
}
