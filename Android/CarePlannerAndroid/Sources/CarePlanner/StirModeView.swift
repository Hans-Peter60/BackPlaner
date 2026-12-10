import BakePlannerCore
import SwiftUI

/// Stirring step by step with the phone on the worktop, as on the iPhone
/// (StirModeView.swift there): first everything to have at hand, then page
/// by page the steps that run side by side, each with its ingredients,
/// "70 °C erreicht" to tap, a timer for a short wait and its tips; at the
/// end the batches are made. One recipe (from its page) or a stirring day
/// of several, whose heating comes on one page. The screen stays on; the
/// sheet closes only with "Beenden" (appSheet backDismissDisabled). A timer
/// and a rest also come as a banner (CareReminders).
struct StirModeView: View {

    /// One recipe being stirred, with the size and choices it is made in.
    struct Item {
        let id: String
        let recipe: CosmeticRecipe
        let selection: CosmeticSelection
        let factor: Double
    }

    let library: CareLibrary
    let items: [Item]
    let pages: [CosmeticStirDayPlanning.Page]
    /// The stirring day this is, nil for a single recipe.
    let day: CosmeticStirDay?
    /// Worked out once when the stir mode opens: the page redraws every
    /// second for its clock, and rebuilt these each time for every part.
    let materials: [String: CosmeticMaterial]
    let recipeIndex: [String: CosmeticRecipe]
    /// The compositions by item; worked out again for an item when its
    /// preservation changes here.
    @State var compositions: [String: CosmeticComposition]
    /// The choices as they stand now, by item: the recipe page's, changed
    /// here when the preservation was forgotten there.
    @State var selections: [String: CosmeticSelection]

    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    /// 0 = have at hand, 1…n = the pages, n + 1 = done.
    @State var page = 0
    @State var ready: Set<String> = []
    @State var done: Set<String> = []
    /// When a step's timer runs out, by step key.
    @State var timers: [String: Date] = [:]
    @State var reminded: Set<String> = []
    @State var now = Date()
    /// Set by "Beenden": Skip keeps a closed sheet's view alive, and its
    /// clock must stop (CookPlanner's finding).
    @State var hasEnded = false
    @State var made: CareLibrary.MadeBatch?
    @State var madeDay: CareLibrary.MadeStirDay?

    /// A single recipe from its page.
    init(library: CareLibrary, recipe: CosmeticRecipe, selection: CosmeticSelection, factor: Double) {
        self.library = library
        let item = Item(id: recipe.id, recipe: recipe, selection: selection, factor: factor)
        items = [item]
        pages = CosmeticStirPlan.stages(of: recipe.steps).map { stage in
            CosmeticStirDayPlanning.Page(kind: .entry(item.id), steps: stage.map { CosmeticStirDayPlanning.Page.Step(entryID: item.id, step: $0) })
        }
        day = nil
        let prepared = Self.prepared(items, library: library)
        materials = prepared.0
        recipeIndex = prepared.1
        _compositions = State(initialValue: prepared.2)
        _selections = State(initialValue: [item.id: selection])
    }

    private static func prepared(_ items: [Item], library: CareLibrary)
        -> ([String: CosmeticMaterial], [String: CosmeticRecipe], [String: CosmeticComposition]) {
        let materials = library.materialsByID
        let recipes = library.recipesByID
        var compositions: [String: CosmeticComposition] = [:]
        for item in items {
            compositions[item.id] = CosmeticComposer.compose(item.recipe, item.selection, factor: item.factor,
                                                             materials: materials, recipes: recipes)
        }
        return (materials, recipes, compositions)
    }

    /// A stirring day of several recipes.
    init(library: CareLibrary, day: CosmeticStirDay) {
        self.library = library
        let recipes = library.recipesByID
        var items: [Item] = []
        for entry in CosmeticStirDayPlanning.ordered(day.entries, recipes: recipes) {
            if let recipe = recipes[entry.recipeID] {
                items.append(Item(id: entry.id, recipe: recipe, selection: entry.selection, factor: entry.factor))
            }
        }
        self.items = items
        pages = CosmeticStirDayPlanning.pages(day, recipes: recipes)
        self.day = day
        let prepared = Self.prepared(items, library: library)
        materials = prepared.0
        recipeIndex = prepared.1
        _compositions = State(initialValue: prepared.2)
        var selections: [String: CosmeticSelection] = [:]
        for item in items { selections[item.id] = item.selection }
        _selections = State(initialValue: selections)
    }

    var lastPage: Int { pages.count + 1 }
    var isDay: Bool { day != nil }

    func item(_ id: String) -> Item? { items.first { $0.id == id } }

    func composition(_ item: Item) -> CosmeticComposition {
        compositions[item.id] ?? CosmeticComposer.compose(item.recipe, selection(item), factor: item.factor,
                                                          materials: materials, recipes: recipeIndex)
    }

    func selection(_ item: Item) -> CosmeticSelection { selections[item.id] ?? item.selection }

    /// Keeps a preservation chosen here; on a stirring day also in the
    /// plan, so the day is made with it.
    func choosePreservation(_ id: String?, for item: Item) {
        var changed = selection(item)
        changed.preservationID = id
        selections[item.id] = changed
        compositions[item.id] = CosmeticComposer.compose(item.recipe, changed, factor: item.factor,
                                                         materials: materials, recipes: recipeIndex)
        guard day != nil, var current = dayNow,
              let index = current.entries.firstIndex(where: { $0.id == item.id }) else { return }
        current.entries[index].selection = changed
        library.save(current)
    }

    /// The stirring day as it stands: the kept plan with the choices made here.
    var dayNow: CosmeticStirDay? {
        guard var current = day else { return nil }
        if let kept = library.stirDays.first(where: { $0.id == current.id }) { current = kept }
        for index in current.entries.indices {
            if let changed = selections[current.entries[index].id] { current.entries[index].selection = changed }
        }
        return current
    }

    /// Steps of several recipes can share an id; the key keeps them apart.
    func key(_ step: CosmeticStirDayPlanning.Page.Step) -> String { "\(step.entryID)/\(step.step.id)" }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ZStack {
                    WarmBackground()
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            content
                        }
                        .padding()
                    }
                }
                navigation
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Beenden", bundle: .module)) { end() }
                }
            }
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .task {
            while !Task.isCancelled && !hasEnded {
                now = Date()
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    @ViewBuilder
    var content: some View {
        if page == 0 {
            ForEach(items, id: \.id) { item in
                atHand(item)
            }
            Text(String(localized: "Gefäße und Löffel vorher abkochen oder mit Alkohol reinigen.", bundle: .module))
                .font(.footnote)
                .foregroundStyle(Palette.subtitle(colorScheme))
        } else if page <= pages.count {
            let current = pages[page - 1]
            if current.kind == .warmUp {
                Text(String(localized: "Alles, was erwärmt wird, zusammen – zum Beispiel in einem Wasserbad.", bundle: .module))
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
            ForEach(current.steps, id: \.step.id) { step in
                stepCard(step)
            }
            if current.kind != .warmUp, current.steps.count > 1 {
                Text(String(localized: "Diese Schritte laufen nebeneinander.", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        } else if isDay {
            finishDay
        } else {
            finish
        }
    }

    var title: String {
        if page == 0 { return String(localized: "Bereitstellen", bundle: .module) }
        if page > pages.count { return String(localized: "Fertig", bundle: .module) }
        if pages[page - 1].kind == .warmUp { return String(localized: "Erwärmen", bundle: .module) }
        let count = pages.count
        return String(localized: "Schritt \(page) von \(count)", bundle: .module)
    }

    func end() {
        hasEnded = true
        // A running timer would ring for a stirring that is over; a rest
        // reminder stays (the cream still sets in the fridge).
        for key in timers.keys { CareReminders.cancel(id: "timer-\(key)") }
        UIApplication.shared.isIdleTimerDisabled = false
        dismiss()
    }

    // MARK: Have at hand

    func atHand(_ item: Item) -> some View {
        let composition = composition(item)
        let factor = CareFormat.number(item.factor)
        let grams = CareFormat.grams(composition.totalGrams, estimated: composition.isEstimated)
        return VStack(alignment: .leading, spacing: 10) {
            Text(item.recipe.name)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(Palette.title(colorScheme))
            Text(String(localized: "\(factor /*%@*/) × Rezept · \(grams /*%@*/)", bundle: .module))
                .foregroundStyle(Palette.subtitle(colorScheme))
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
    func preservationRow(_ item: Item, asCard: Bool = false) -> some View {
        if !item.recipe.preservations.isEmpty {
            let current = selection(item)
            let row = VStack(alignment: .leading, spacing: 4) {
                // Outside a form Skip draws the picker without its label, so
                // the label stands in front. "" stands for none: Skip's
                // pickers take no optional tags.
                HStack {
                    Text(String(localized: "Konservierung", bundle: .module))
                        .foregroundStyle(Palette.cardTitle(colorScheme))
                    Spacer()
                    Picker(String(localized: "Konservierung", bundle: .module),
                           selection: Binding(get: { selection(item).preservationID ?? "" },
                                              set: { choosePreservation($0.isEmpty ? nil : $0, for: item) })) {
                        Text(String(localized: "keine", bundle: .module)).tag("")
                        ForEach(item.recipe.preservations, id: \.id) { preservation in
                            Text(preservation.name).tag(preservation.id)
                        }
                    }
                    .labelsHidden()
                }
                if current.preservationID == nil, item.recipe.productType.containsWater {
                    let until = CosmeticShelfLife.bestBefore(madeAt: Date(), item.recipe, current).shortDay
                    Text(String(localized: "Noch nicht gewählt. Ohne Konservierung haltbar bis \(until /*%@*/).", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.warning(colorScheme))
                }
            }
            if asCard {
                row.cardStyle()
            } else {
                row
            }
        }
    }

    func partRow(_ part: CosmeticComposition.Part, checked: Bool) -> some View {
        HStack {
            Image(systemName: checked ? "checkmark.circle.fill" : "checkmark.circle")
                .foregroundStyle(checked ? Palette.good(colorScheme) : Palette.subtitle(colorScheme).opacity(0.4))
            Text(CareFormat.name(of: part.position.content, materials: materials, recipes: recipeIndex))
                .foregroundStyle(Palette.cardTitle(colorScheme))
            Spacer()
            VStack(alignment: .trailing) {
                Text(CareFormat.quantity(part.quantity))
                if let grams = part.grams, part.quantity.unit != .gram {
                    Text(CareFormat.grams(grams.grams, estimated: grams.estimated))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: A step

    @ViewBuilder
    func stepCard(_ pageStep: CosmeticStirDayPlanning.Page.Step) -> some View {
        if let item = item(pageStep.entryID) {
            let step = pageStep.step
            let key = key(pageStep)
            let finished = done.contains(key)
            let composition = composition(item)
            let parts = CosmeticStirPlan.parts(of: step, in: item.recipe, composition)
            VStack(alignment: .leading, spacing: 12) {
                if isDay {
                    Text(item.recipe.name)
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.accentText(colorScheme))
                }
                Text(step.text.isEmpty ? String(localized: "Neuer Schritt", bundle: .module) : step.text)
                    .font(.title3)
                    .foregroundStyle(Palette.cardTitle(colorScheme))
                if !parts.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(parts, id: \.position.id) { part in
                            partRow(part, checked: finished)
                        }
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
                        Text(String(localized: "Noch einrühren", bundle: .module))
                            .font(.footnote)
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                        VStack(spacing: 0) {
                            ForEach(rest, id: \.position.id) { part in
                                partRow(part, checked: finished)
                            }
                        }
                    }
                }
                ForEach(step.troubleshooting, id: \.self) { tip in
                    Text("💡 " + tip)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
                Button {
                    toggle(key, in: &done)
                } label: {
                    Text(doneTitle(step, finished: finished))
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(finished ? Palette.good(colorScheme) : Palette.accent(colorScheme)))
                }
                .buttonStyle(.plain)
            }
            .cardStyle()
        }
    }

    /// "70 °C erreicht", "Auf 30 °C abgekühlt" or "Erledigt".
    func doneTitle(_ step: CosmeticStep, finished: Bool) -> String {
        if finished { return "✓ " + String(localized: "Erledigt", bundle: .module) }
        guard let temperature = step.temperature else { return String(localized: "Erledigt", bundle: .module) }
        let degrees = CareFormat.number(temperature.celsius)
        return temperature.direction == .heatTo ? String(localized: "\(degrees /*%@*/) °C erreicht", bundle: .module)
                                                : String(localized: "Auf \(degrees /*%@*/) °C abgekühlt", bundle: .module)
    }

    @ViewBuilder
    func timerRow(_ key: String, _ step: CosmeticStep, _ item: Item, minutes: ClosedRange<Double>) -> some View {
        if let end = timers[key] {
            let left = max(0, Int(end.timeIntervalSince(now).rounded(.up)))
            HStack {
                Text(left > 0 ? String(format: "%d:%02d", left / 60, left % 60) : String(localized: "Zeit ist um", bundle: .module))
                    .font(.title2)
                    .foregroundStyle(left > 0 ? Palette.accentText(colorScheme) : Palette.warning(colorScheme))
                Spacer()
                Button(String(localized: "Stopp", bundle: .module)) {
                    timers[key] = nil
                    CareReminders.cancel(id: "timer-\(key)")
                }
            }
        } else {
            let range = CareFormat.range(minutes)
            Button(String(localized: "Timer \(range /*%@*/) Min.", bundle: .module)) {
                let end = Date().addingTimeInterval(minutes.upperBound * 60)
                timers[key] = end
                now = Date()
                let text = step.text
                CareReminders.schedule(id: "timer-\(key)", at: end, title: item.recipe.name,
                                       body: String(localized: "Zeit ist um: \(text /*%@*/)", bundle: .module))
            }
        }
    }

    @ViewBuilder
    func restRow(_ key: String, _ step: CosmeticStep, _ item: Item, hours: ClosedRange<Double>) -> some View {
        if reminded.contains(key) {
            let upper = CareFormat.number(hours.upperBound)
            Text("✓ " + String(localized: "Erinnerung in \(upper /*%@*/) Stunden", bundle: .module))
                .foregroundStyle(Palette.good(colorScheme))
        } else {
            let range = CareFormat.range(hours)
            Button(String(localized: "In \(range /*%@*/) Stunden erinnern", bundle: .module)) {
                reminded.insert(key)
                let text = step.text
                CareReminders.schedule(id: "rest-\(key)", at: Date().addingTimeInterval(hours.upperBound * 3600),
                                       title: item.recipe.name, body: String(localized: "Fertig: \(text /*%@*/)", bundle: .module))
            }
        }
    }

    // MARK: Finish

    @ViewBuilder
    var finish: some View {
        if let item = items.first {
            VStack(alignment: .leading, spacing: 14) {
                Text(item.recipe.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(Palette.title(colorScheme))
                if let made {
                    Text("✓ " + String(localized: "Charge hergestellt", bundle: .module))
                        .font(.title3)
                        .foregroundStyle(Palette.good(colorScheme))
                    BestBeforeLabel(batch: made.batch)
                    missingLines(made.missingMaterials)
                    bigButton(String(localized: "Schließen", bundle: .module)) { end() }
                } else {
                    pHLine(item.recipe)
                    Text(String(localized: "Abfüllen, beschriften und die Charge festhalten. Rohstoffe und Fettphase werden dabei aus dem Vorrat abgebucht.", bundle: .module))
                        .foregroundStyle(Palette.subtitle(colorScheme))
                    bigButton(String(localized: "Charge herstellen", bundle: .module)) {
                        made = library.makeBatch(item.recipe, selection(item), factor: item.factor)
                    }
                }
            }
            .cardStyle()
        }
    }

    var finishDay: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let madeDay {
                Text("✓ " + String(localized: "Alle Chargen hergestellt", bundle: .module))
                    .font(.title3)
                    .foregroundStyle(Palette.good(colorScheme))
                ForEach(madeDay.batches, id: \.id) { batch in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(batch.recipeName)
                            .foregroundStyle(Palette.cardTitle(colorScheme))
                        BestBeforeLabel(batch: batch)
                    }
                }
                ForEach(madeDay.missingIntermediates.keys.sorted(), id: \.self) { id in
                    let grams = CareFormat.grams(madeDay.missingIntermediates[id] ?? 0, estimated: false)
                    let name = library.recipe(id: id)?.name ?? id
                    Text(String(localized: "Im Vorrat fehlten \(grams /*%@*/) \(name /*%@*/).", bundle: .module))
                        .foregroundStyle(Palette.warning(colorScheme))
                }
                missingLines(madeDay.missingMaterials)
                bigButton(String(localized: "Schließen", bundle: .module)) { end() }
            } else {
                Text(String(localized: "Abfüllen und beschriften. Alle Chargen werden zusammen festgehalten; Rohstoffe und Halbfertigprodukte werden dabei aus dem Vorrat abgebucht.", bundle: .module))
                    .foregroundStyle(Palette.subtitle(colorScheme))
                ForEach(items, id: \.id) { item in
                    let factor = CareFormat.number(item.factor)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(item.recipe.name) · " + String(localized: "\(factor /*%@*/) × Rezept", bundle: .module))
                            .foregroundStyle(Palette.cardTitle(colorScheme))
                        if !item.recipe.isIntermediate { pHLine(item.recipe) }
                    }
                }
                bigButton(String(localized: "Alle Chargen herstellen", bundle: .module)) {
                    if let dayNow { madeDay = library.make(dayNow) }
                }
            }
        }
        .cardStyle()
    }

    @ViewBuilder
    func pHLine(_ recipe: CosmeticRecipe) -> some View {
        if let target = recipe.targetPH ?? recipe.productType.targetPH {
            let from = CareFormat.number(target.lowerBound)
            let to = CareFormat.number(target.upperBound)
            Text(String(localized: "pH-Wert prüfen: \(from /*%@*/)–\(to /*%@*/)", bundle: .module))
        }
    }

    func missingLines(_ missing: [String: Double]) -> some View {
        ForEach(missing.keys.sorted(), id: \.self) { id in
            let grams = CareFormat.grams(missing[id] ?? 0, estimated: true)
            let name = library.materialsByID[id]?.name ?? id
            Text(String(localized: "Im Vorrat fehlten \(grams /*%@*/) \(name /*%@*/).", bundle: .module))
                .foregroundStyle(Palette.warning(colorScheme))
        }
    }

    func bigButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.semibold)
                .foregroundStyle(Color.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(RoundedRectangle(cornerRadius: 12).fill(Palette.accent(colorScheme)))
        }
        .buttonStyle(.plain)
    }

    // MARK: Navigation

    var navigation: some View {
        HStack {
            Button {
                page -= 1
            } label: {
                Text(verbatim: "‹ " + String(localized: "Zurück", bundle: .module))
            }
            // Once the batches are made, going back would only invite a second round.
            .disabled(page == 0 || made != nil || madeDay != nil)
            Spacer()
            if page < lastPage {
                Button {
                    page += 1
                } label: {
                    Text(verbatim: (page == 0 ? String(localized: "Los geht’s", bundle: .module) : String(localized: "Weiter", bundle: .module)) + " ›")
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Palette.accent(colorScheme)))
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Palette.card(colorScheme))
    }

    func toggle(_ id: String, in set: inout Set<String>) {
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
    }
}
