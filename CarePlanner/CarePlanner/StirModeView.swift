//
//  StirModeView.swift
//  CarePlanner
//
//  Stirring step by step, with the phone on the worktop: first everything
//  to have at hand, then page by page the steps that run side by side,
//  each with its ingredients, "70 °C reached" to tap, a timer for a short
//  wait, a reminder for a long rest and its tips; at the end the batches
//  are made. The screen stays on meanwhile.
//
//  One recipe (from its page) or a stirring day of several: then the
//  heating of all recipes comes on one page (CosmeticStirDayPlanning.pages)
//  and each card says which recipe it belongs to.
//

import BakePlannerCore
import SwiftUI
import UIKit

struct StirModeView: View {

    /// One recipe being stirred, with the size and choices it is made in.
    struct Item: Identifiable {
        let id: String
        let recipe: CosmeticRecipe
        let selection: CosmeticSelection
        let factor: Double
    }

    private let items: [Item]
    private let pages: [CosmeticStirDayPlanning.Page]
    /// The stirring day this is, nil for a single recipe.
    private let day: CosmeticStirDay?

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    /// 0 = have at hand, 1…n = the pages, n + 1 = done.
    @State private var page = 0
    @State private var ready: Set<String> = []
    @State private var done: Set<String> = []
    /// When a step's timer runs out, by step key.
    @State private var timers: [String: Date] = [:]
    @State private var reminded: Set<String> = []
    @State private var made: CareLibrary.MadeBatch?
    @State private var madeDay: CareLibrary.MadeStirDay?
    /// The choices as they stand now, by item: the recipe page's, changed
    /// here when the preservation was forgotten there.
    @State private var selections: [String: CosmeticSelection]

    /// A single recipe from its page.
    init(recipe: CosmeticRecipe, selection: CosmeticSelection, factor: Double) {
        let item = Item(id: recipe.id, recipe: recipe, selection: selection, factor: factor)
        items = [item]
        pages = CosmeticStirPlan.stages(of: recipe.steps).map { stage in
            .init(kind: .entry(item.id), steps: stage.map { .init(entryID: item.id, step: $0) })
        }
        day = nil
        _selections = State(initialValue: [item.id: selection])
    }

    /// A stirring day of several recipes.
    init(day: CosmeticStirDay, recipes: [String: CosmeticRecipe]) {
        let ordered = CosmeticStirDayPlanning.ordered(day.entries, recipes: recipes)
        items = ordered.compactMap { entry in
            recipes[entry.recipeID].map { Item(id: entry.id, recipe: $0, selection: entry.selection, factor: entry.factor) }
        }
        pages = CosmeticStirDayPlanning.pages(day, recipes: recipes)
        self.day = day
        _selections = State(initialValue: Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0.selection) }))
        #if DEBUG
        // The store picture shows the first page after "have at hand".
        if CareDemoData.screen == .stirmode { _page = State(initialValue: 1) }
        #endif
    }

    private var lastPage: Int { pages.count + 1 }
    private var isDay: Bool { day != nil }

    private func item(_ id: String) -> Item? { items.first { $0.id == id } }

    private func composition(_ item: Item) -> CosmeticComposition {
        CosmeticComposer.compose(item.recipe, selection(item), factor: item.factor, materials: library.materialsByID,
                                 recipes: library.recipesByID)
    }

    private func selection(_ item: Item) -> CosmeticSelection { selections[item.id] ?? item.selection }

    /// The preservation chosen for an item; a change on a stirring day is
    /// kept in the plan, so the day is made with it.
    private func preservationBinding(_ item: Item) -> Binding<String?> {
        Binding(get: { selection(item).preservationID },
                set: { id in
                    var changed = selection(item)
                    changed.preservationID = id
                    selections[item.id] = changed
                    guard day != nil, var current = dayNow,
                          let index = current.entries.firstIndex(where: { $0.id == item.id }) else { return }
                    current.entries[index].selection = changed
                    library.save(current)
                })
    }

    /// The stirring day as it stands: the kept plan with the choices made here.
    private var dayNow: CosmeticStirDay? {
        guard var current = day else { return nil }
        if let kept = library.stirDays.first(where: { $0.id == current.id }) { current = kept }
        for index in current.entries.indices {
            if let changed = selections[current.entries[index].id] { current.entries[index].selection = changed }
        }
        return current
    }

    /// Steps of several recipes can share an id; the key keeps them apart.
    private func key(_ step: CosmeticStirDayPlanning.Page.Step) -> String { "\(step.entryID)/\(step.step.id)" }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if page == 0 {
                        ForEach(items) { atHand($0) }
                        Text("Gefäße und Löffel vorher abkochen oder mit Alkohol reinigen.")
                            .font(Theme.bodyFont(14)).foregroundStyle(Theme.subtitle)
                    } else if page <= pages.count {
                        let current = pages[page - 1]
                        if current.kind == .warmUp {
                            Text("Alles, was erwärmt wird, zusammen – zum Beispiel in einem Wasserbad.")
                                .font(Theme.bodyFont(15)).foregroundStyle(Theme.subtitle)
                        }
                        ForEach(current.steps, id: \.step.id) { stepCard($0) }
                        if current.kind != .warmUp, current.steps.count > 1 {
                            Text("Diese Schritte laufen nebeneinander.")
                                .font(Theme.bodyFont(14)).foregroundStyle(Theme.subtitle)
                        }
                    } else if isDay {
                        finishDay
                    } else {
                        finish
                    }
                }
                .padding()
            }
            .warmBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Beenden") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) { navigation }
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            for id in timers.keys { CareReminders.shared.cancel(id: "timer-\(id)") }
        }
    }

    private var title: String {
        if page == 0 { return String(localized: "Bereitstellen") }
        if page > pages.count { return String(localized: "Fertig") }
        if pages[page - 1].kind == .warmUp { return String(localized: "Erwärmen") }
        return String(localized: "Schritt \(page) von \(pages.count)")
    }

    // MARK: Have at hand

    private func atHand(_ item: Item) -> some View {
        let composition = composition(item)
        return VStack(alignment: .leading, spacing: 10) {
            Text(item.recipe.name).font(Theme.brandFont(24)).foregroundStyle(Theme.title)
            Text("\(CareFormat.number(item.factor)) × Rezept · \(CareFormat.grams(composition.totalGrams, estimated: composition.isEstimated))")
                .font(Theme.bodyFont(15)).foregroundStyle(Theme.subtitle)
            VStack(spacing: 0) {
                ForEach(composition.parts, id: \.position.id) { part in
                    let id = "\(item.id)/\(part.position.id)"
                    Button {
                        toggle(id, in: &ready)
                    } label: {
                        partRow(part, checked: ready.contains(id))
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
            .cardStyle()
            preservationRow(item, asCard: true)
        }
    }

    /// The preservation to choose when the recipe offers ways to preserve:
    /// on "have at hand" and with the last step, where it goes in, so a
    /// preservative forgotten on the recipe page still gets into the batch.
    @ViewBuilder
    private func preservationRow(_ item: Item, asCard: Bool = false) -> some View {
        if !item.recipe.preservations.isEmpty {
            let current = selection(item)
            let row = VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Konservierung").foregroundStyle(Theme.cardTitle)
                    Spacer()
                    Picker("Konservierung", selection: preservationBinding(item)) {
                        Text("keine").tag(String?.none)
                        ForEach(item.recipe.preservations) { Text($0.name).tag(Optional($0.id)) }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .tint(Theme.accentText)
                }
                if current.preservationID == nil, item.recipe.productType.containsWater {
                    let until = CosmeticShelfLife.bestBefore(madeAt: .now, item.recipe, current)
                    Text("Noch nicht gewählt. Ohne Konservierung haltbar bis \(until.formatted(date: .abbreviated, time: .omitted)).")
                        .font(.footnote).foregroundStyle(Theme.warning)
                }
            }
            .padding(.vertical, 4)
            if asCard {
                row.cardStyle()
            } else {
                row
            }
        }
    }

    private func partRow(_ part: CosmeticComposition.Part, checked: Bool) -> some View {
        HStack {
            Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(checked ? Theme.good : Theme.subtitle)
            Text(CareFormat.name(of: part.position.content, materials: library.materialsByID, recipes: library.recipesByID))
                .foregroundStyle(Theme.cardTitle)
            Spacer()
            VStack(alignment: .trailing) {
                Text(CareFormat.quantity(part.quantity)).monospacedDigit()
                if let grams = part.grams, part.quantity.unit != .gram {
                    Text(CareFormat.grams(grams.grams, estimated: grams.estimated)).font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    // MARK: A step

    @ViewBuilder
    private func stepCard(_ pageStep: CosmeticStirDayPlanning.Page.Step) -> some View {
        if let item = item(pageStep.entryID) {
            let step = pageStep.step
            let key = key(pageStep)
            let finished = done.contains(key)
            let composition = composition(item)
            VStack(alignment: .leading, spacing: 12) {
                if isDay {
                    Text(item.recipe.name).font(.footnote.weight(.semibold)).foregroundStyle(Theme.accentText)
                }
                Text(step.text.isEmpty ? String(localized: "Neuer Schritt") : step.text)
                    .font(Theme.bodyFont(20))
                    .foregroundStyle(Theme.cardTitle)
                let parts = CosmeticStirPlan.parts(of: step, in: item.recipe, composition)
                if !parts.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(parts, id: \.position.id) { partRow($0, checked: finished) }
                    }
                }
                if let wait = step.waitMinutes {
                    timerRow(key, step, item, minutes: wait)
                }
                if let rest = step.restHours {
                    restRow(key, step, item, hours: rest)
                }
                if step.id == item.recipe.steps.last?.id {
                    preservationRow(item)
                    let rest = CosmeticStirPlan.unassignedParts(of: item.recipe, composition)
                    if !rest.isEmpty {
                        Text("Noch einrühren").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
                        VStack(spacing: 0) {
                            ForEach(rest, id: \.position.id) { partRow($0, checked: finished) }
                        }
                    }
                }
                ForEach(step.troubleshooting, id: \.self) { tip in
                    Label(tip, systemImage: "lightbulb").font(Theme.bodyFont(15)).foregroundStyle(Theme.subtitle)
                }
                Button {
                    toggle(key, in: &done)
                } label: {
                    Label(doneTitle(step, finished: finished),
                          systemImage: finished ? "checkmark.circle.fill" : (step.temperature == nil ? "circle" : "thermometer.medium"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(finished ? Theme.good : Theme.accentText)
                .controlSize(.large)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }

    /// "70 °C erreicht", "auf 30 °C abgekühlt" or "Erledigt".
    private func doneTitle(_ step: CosmeticStep, finished: Bool) -> String {
        if finished { return String(localized: "Erledigt") }
        guard let temperature = step.temperature else { return String(localized: "Erledigt") }
        let degrees = CareFormat.number(temperature.celsius)
        return temperature.direction == .heatTo ? String(localized: "\(degrees) °C erreicht")
                                                : String(localized: "Auf \(degrees) °C abgekühlt")
    }

    @ViewBuilder
    private func timerRow(_ key: String, _ step: CosmeticStep, _ item: Item, minutes: ClosedRange<Double>) -> some View {
        if let end = timers[key] {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let left = max(0, end.timeIntervalSince(context.date))
                HStack {
                    Label(left > 0 ? Duration.seconds(left.rounded(.up)).formatted(.time(pattern: .minuteSecond))
                                   : String(localized: "Zeit ist um"),
                          systemImage: left > 0 ? "timer" : "bell.fill")
                        .font(Theme.bodyFont(22).monospacedDigit())
                        .foregroundStyle(left > 0 ? Theme.accentText : Theme.warning)
                    Spacer()
                    Button("Stopp") {
                        timers[key] = nil
                        CareReminders.shared.cancel(id: "timer-\(key)")
                    }
                    .buttonStyle(.bordered)
                }
            }
        } else {
            Button {
                let end = Date.now.addingTimeInterval(minutes.upperBound * 60)
                timers[key] = end
                CareReminders.shared.schedule(id: "timer-\(key)", at: end, title: item.recipe.name,
                                              body: String(localized: "Zeit ist um: \(step.text)"))
            } label: {
                Label("Timer \(CareFormat.range(minutes)) Min.", systemImage: "timer")
            }
            .buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    private func restRow(_ key: String, _ step: CosmeticStep, _ item: Item, hours: ClosedRange<Double>) -> some View {
        if reminded.contains(key) {
            Label("Erinnerung in \(CareFormat.number(hours.upperBound)) Stunden", systemImage: "bell")
                .foregroundStyle(Theme.good)
        } else {
            Button {
                reminded.insert(key)
                CareReminders.shared.schedule(id: "rest-\(key)", at: .now.addingTimeInterval(hours.upperBound * 3600),
                                              title: item.recipe.name, body: String(localized: "Fertig: \(step.text)"))
            } label: {
                Label("In \(CareFormat.range(hours)) Stunden erinnern", systemImage: "bell")
            }
            .buttonStyle(.bordered)
        }
    }

    // MARK: Finish

    @ViewBuilder
    private var finish: some View {
        if let item = items.first {
            VStack(alignment: .leading, spacing: 14) {
                Text(item.recipe.name).font(Theme.brandFont(24)).foregroundStyle(Theme.title)
                if let made {
                    Label("Charge hergestellt", systemImage: "checkmark.seal.fill")
                        .font(Theme.bodyFont(20)).foregroundStyle(Theme.good)
                    BestBeforeLabel(batch: made.batch)
                    missingLines(made.missingMaterials)
                    closeButton
                } else {
                    pHLine(item.recipe)
                    Text("Abfüllen, beschriften und die Charge festhalten. Rohstoffe und Fettphase werden dabei aus dem Vorrat abgebucht.")
                        .foregroundStyle(Theme.subtitle)
                    Button {
                        made = library.makeBatch(item.recipe, selection(item), factor: item.factor)
                    } label: {
                        Label("Charge herstellen", systemImage: "checkmark.seal").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }

    @ViewBuilder
    private var finishDay: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let madeDay {
                Label("Alle Chargen hergestellt", systemImage: "checkmark.seal.fill")
                    .font(Theme.bodyFont(20)).foregroundStyle(Theme.good)
                ForEach(madeDay.batches) { batch in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(batch.recipeName).foregroundStyle(Theme.cardTitle)
                        BestBeforeLabel(batch: batch)
                    }
                }
                ForEach(madeDay.missingIntermediates.sorted { $0.key < $1.key }, id: \.key) { id, grams in
                    Text("Im Vorrat fehlten \(CareFormat.grams(grams, estimated: false)) \(library.recipe(id: id)?.name ?? id).")
                        .foregroundStyle(Theme.warning)
                }
                missingLines(madeDay.missingMaterials)
                closeButton
            } else {
                Text("Abfüllen und beschriften. Alle Chargen werden zusammen festgehalten; Rohstoffe und Halbfertigprodukte werden dabei aus dem Vorrat abgebucht.")
                    .foregroundStyle(Theme.subtitle)
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(item.recipe.name) · \(CareFormat.number(item.factor)) × Rezept").foregroundStyle(Theme.cardTitle)
                        if !item.recipe.isIntermediate { pHLine(item.recipe) }
                    }
                }
                Button {
                    if let dayNow { madeDay = library.make(dayNow) }
                } label: {
                    Label("Alle Chargen herstellen", systemImage: "checkmark.seal").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    @ViewBuilder
    private func pHLine(_ recipe: CosmeticRecipe) -> some View {
        if let target = recipe.targetPH ?? recipe.productType.targetPH {
            Label("pH-Wert prüfen: \(CareFormat.number(target.lowerBound))–\(CareFormat.number(target.upperBound))",
                  systemImage: "gauge.with.dots.needle.50percent")
        }
    }

    private func missingLines(_ missing: [String: Double]) -> some View {
        ForEach(missing.sorted { $0.key < $1.key }, id: \.key) { id, grams in
            Text("Im Vorrat fehlten \(CareFormat.grams(grams, estimated: true)) \(library.materialsByID[id]?.name ?? id).")
                .foregroundStyle(Theme.warning)
        }
    }

    private var closeButton: some View {
        Button { dismiss() } label: {
            Text("Schließen").frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }

    // MARK: Navigation

    private var navigation: some View {
        HStack {
            Button {
                page -= 1
            } label: {
                Label("Zurück", systemImage: "chevron.left")
            }
            // Once the batches are made, going back would only invite a second round.
            .disabled(page == 0 || made != nil || madeDay != nil)
            Spacer()
            if page < lastPage {
                Button {
                    page += 1
                } label: {
                    Label(page == 0 ? String(localized: "Los geht’s") : String(localized: "Weiter"), systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(.bar)
    }

    private func toggle(_ id: String, in set: inout Set<String>) {
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
    }
}
