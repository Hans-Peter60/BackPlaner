//
//  StirDayView.swift
//  CarePlanner
//
//  Planning a stirring day: what to refill (used-up products and empty
//  intermediates are suggested), each recipe's size and choices, the
//  intermediates the products need filled in by the plan, and all raw
//  materials against the shelf. "Rühren" stirs the whole day; at its end
//  every batch is made at once. The plan is kept and travels through
//  iCloud, so it can be planned on the iPhone and stirred at the iPad.
//

import BakePlannerCore
import SwiftUI

struct StirDayView: View {

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    /// A day not yet kept: it is kept with its first recipe.
    @State private var fresh = CosmeticStirDay(createdAt: .now)
    @State private var stirring = false
    @State private var confirmsDiscard = false

    private var day: CosmeticStirDay { library.stirDay ?? fresh }

    private var suggestions: [CosmeticRecipe] {
        let planned = Set(day.entries.map(\.recipeID))
        return CosmeticStirDayPlanning.suggestions(recipes: library.recipes, batches: library.batches)
            .filter { !planned.contains($0.id) }
    }

    private var addable: [CosmeticRecipe] {
        let planned = Set(day.entries.filter { !$0.isAutomatic }.map(\.recipeID))
        let free = library.recipes.filter { !planned.contains($0.id) }
        return free.filter { !$0.isIntermediate } + free.filter(\.isIntermediate)
    }

    var body: some View {
        NavigationStack {
            List {
                if day.entries.isEmpty {
                    ContentUnavailableView {
                        Label("Noch nichts geplant", systemImage: "list.bullet.clipboard")
                    } description: {
                        Text("Wähle die Rezepte, die du zusammen rühren willst. Halbfertigprodukte, die sie brauchen, plant CremePlanner mit ein.")
                    }
                    .listRowBackground(Color.clear)
                }
                if !suggestions.isEmpty {
                    Section {
                        ForEach(suggestions) { recipe in
                            Button { add(recipe) } label: {
                                Label(recipe.name, systemImage: "plus.circle")
                            }
                        }
                    } header: {
                        Text("Nachfüllen")
                    } footer: {
                        Text("Aufgebrauchte Produkte und leere Halbfertigprodukte.")
                    }
                }
                if !day.entries.isEmpty {
                    Section("Rezepte") {
                        ForEach(CosmeticStirDayPlanning.ordered(day.entries, recipes: library.recipesByID)) { entry in
                            entryRow(entry)
                        }
                    }
                }
                Section {
                    Menu {
                        ForEach(addable) { recipe in
                            Button(recipe.name) { add(recipe) }
                        }
                    } label: {
                        Label("Rezept hinzufügen", systemImage: "plus")
                    }
                }
                if !day.entries.isEmpty {
                    materialsSection
                    Section {
                        Button("Rühren", systemImage: "play.circle") { stirring = true }
                        Button("Plan verwerfen", systemImage: "trash", role: .destructive) { confirmsDiscard = true }
                    }
                }
            }
            .clearScrollBackground()
            .warmBackground()
            .navigationTitle("Rührtag")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: String.self) { StirDayEntryView(entryID: $0) }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
            .fullScreenCover(isPresented: $stirring) {
                StirModeView(day: day, recipes: library.recipesByID)
            }
            .confirmationDialog("Plan verwerfen?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
                Button("Verwerfen", role: .destructive) {
                    library.deleteStirDay(id: day.id)
                    fresh = CosmeticStirDay(createdAt: .now)
                }
                Button("Abbrechen", role: .cancel) { }
            }
        }
    }

    // MARK: Parts

    private func entryRow(_ entry: CosmeticStirDay.Entry) -> some View {
        let recipe = library.recipe(id: entry.recipeID)
        let grams = recipe.map {
            CosmeticComposer.compose($0, entry.selection, factor: entry.factor, materials: library.materialsByID,
                                     recipes: library.recipesByID).totalGrams
        } ?? 0
        return NavigationLink(value: entry.id) {
            VStack(alignment: .leading, spacing: 2) {
                Text(recipe?.name ?? String(localized: "Unbekanntes Rezept")).foregroundStyle(Theme.cardTitle)
                Text("\(CareFormat.number(entry.factor)) × Rezept · \(CareFormat.grams(grams, estimated: true))")
                    .font(.footnote).foregroundStyle(Theme.subtitle)
                if entry.isAutomatic {
                    Label("Für die Produkte nötig", systemImage: "arrow.triangle.branch")
                        .font(.footnote).foregroundStyle(Theme.accentText)
                }
            }
        }
        .swipeActions {
            if !entry.isAutomatic {
                Button { remove(entry) } label: {
                    Label("Entfernen", systemImage: "minus.circle")
                }
                .tint(Theme.danger)
            }
        }
    }

    private var materialsSection: some View {
        let needs = CosmeticStirDayPlanning.needs(day, recipes: library.recipesByID, materials: library.materialsByID)
        let missing = CosmeticStirDayPlanning.missing(day, recipes: library.recipesByID, materials: library.materialsByID,
                                                      items: library.stockItems)
        let rows = needs.map { (id: $0.key, name: library.materialsByID[$0.key]?.name ?? $0.key, grams: $0.value) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        return Section {
            ForEach(rows, id: \.id) { row in
                LabeledContent(row.name) {
                    VStack(alignment: .trailing) {
                        Text(CareFormat.grams(row.grams, estimated: true))
                        if let lack = missing[row.id] {
                            Text("fehlen \(CareFormat.grams(lack, estimated: true))").font(.footnote).foregroundStyle(Theme.warning)
                        }
                    }
                }
            }
            if !missing.isEmpty {
                let listed = missing.keys.allSatisfy { id in library.shoppingList.contains { $0.materialID == id } }
                if listed {
                    Label("Auf der Einkaufsliste", systemImage: "checkmark.circle").foregroundStyle(Theme.good)
                } else {
                    Button("Fehlendes auf die Einkaufsliste", systemImage: "cart.badge.plus") {
                        library.addToShoppingList(missing)
                    }
                }
            }
        } header: {
            Text("Rohstoffe für den Tag")
        } footer: {
            Text("Mit den Rohstoffen der Halbfertigprodukte des Tages; was die Produkte daraus nehmen, zählt nicht doppelt.")
        }
    }

    private func add(_ recipe: CosmeticRecipe) {
        var changed = day
        changed.entries.append(CosmeticStirDayPlanning.entry(for: recipe, batches: library.batches))
        library.save(changed)
    }

    private func remove(_ entry: CosmeticStirDay.Entry) {
        var changed = day
        changed.entries.removeAll { $0.id == entry.id }
        if changed.entries.contains(where: { !$0.isAutomatic }) {
            library.save(changed)
        } else {
            library.deleteStirDay(id: day.id)
            fresh = CosmeticStirDay(createdAt: .now)
        }
    }
}

/// One recipe of the stirring day: its size and choices.
struct StirDayEntryView: View {

    let entryID: String
    @Environment(CareLibrary.self) private var library

    private var day: CosmeticStirDay? { library.stirDay }
    private var entry: CosmeticStirDay.Entry? { day?.entries.first { $0.id == entryID } }

    var body: some View {
        if let day, let entry, let recipe = library.recipe(id: entry.recipeID) {
            Form {
                if entry.isAutomatic {
                    Section {
                        LabeledContent("Ansatz", value: "\(CareFormat.number(entry.factor)) × \(String(localized: "Rezept"))")
                    } footer: {
                        Text("CremePlanner rechnet die Menge aus dem, was die Produkte brauchen und der Vorrat nicht hat.")
                    }
                } else {
                    Section("Ansatzgröße") {
                        Stepper(value: binding(entry, \.factor), in: 0.25...10, step: 0.25) {
                            Text("\(CareFormat.number(entry.factor)) × Rezept")
                        }
                    }
                }
                if SelectionFields.hasChoices(recipe) {
                    Section("Auswahl") {
                        SelectionFields(recipe: recipe, selection: binding(entry, \.selection))
                    }
                }
            }
            .clearScrollBackground()
            .warmBackground()
            .navigationTitle(recipe.name)
            .navigationBarTitleDisplayMode(.inline)
        } else {
            ContentUnavailableView("Nicht mehr im Plan", systemImage: "list.bullet.clipboard")
                .warmBackground()
        }
    }

    /// A value of the entry, kept in the plan as soon as it changes.
    private func binding<Value>(_ entry: CosmeticStirDay.Entry, _ keyPath: WritableKeyPath<CosmeticStirDay.Entry, Value>) -> Binding<Value> {
        let fallback = entry[keyPath: keyPath]
        return Binding(
            get: { library.stirDay?.entries.first { $0.id == entryID }?[keyPath: keyPath] ?? fallback },
            set: { value in
                guard var current = library.stirDay, let index = current.entries.firstIndex(where: { $0.id == entryID }) else { return }
                current.entries[index][keyPath: keyPath] = value
                library.save(current)
            })
    }
}
