import BakePlannerCore
import SkipKit
import SwiftUI

/// A dish's plan: the verdict with its reason and figures, the components
/// with their hands-on time, and the steps in the order they come.
struct DishPlanView: View {
    let library: CookLibrary
    let dishID: String
    @State var editing = KitchenDish(name: "", tasks: [])
    @State var showsEditor = false
    /// A menu that knows its courses opens in the composer again; a new
    /// id per opening, since Skip keeps a sheet's state between openings.
    @State var editsCourses = false
    @State var coursesID = UUID()
    @State var confirmsDeletion = false
    @State var exportURL: URL?
    @State var showsExporter = false
    @State var cooking = false
    /// New for every opening of the cook mode: Skip keeps a sheet's state
    /// between openings, an ended run must not come back.
    @State var cookID = UUID()
    /// The run taken up when the cook mode opened, decided once: deciding
    /// in the sheet's content flipped the view's identity mid-run (the
    /// state file appears at "Start"), which left the microphone and the
    /// voice of the old view running unseen.
    @State var restoring: CookRunState?
    @State var shopping = false
    /// The component whose ingredients are showing.
    @State var showsComponent = false
    @State var shownComponent = ""
    @State var showsLearned = false
    @State var showsNutrition = false
    /// Read again when the sheet closes, so the button shows new matches.
    @State var nutritionRound = 0
    @State var printing = false
    @State var pro = CookPro.shared
    @State var showsPro = false
    @State var proFeature = KitchenProFeature.planPDF
    /// The plan as a list instead of the timeline, kept like the iPhone's
    /// switch (settings.planAsList).
    @State var planAsList = SettingsFile.flag("settings.planAsList", default: false)
    /// Counts the cuts worked out in the background, to show them.
    @State var fitRound = 0
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss

    /// Runs `action` when `feature` is open, otherwise offers Pro with it
    /// first (the iPhone's withCookPro).
    private func withPro(_ feature: KitchenProFeature, _ action: () -> Void) {
        if pro.isUnlocked(feature) {
            action()
        } else {
            proFeature = feature
            showsPro = true
        }
    }

    private var isOwn: Bool { library.ownDishes.contains { $0.id == dishID } }

    /// "Ich esse mit" switched on an example menu: holds only while the
    /// plan is open (an example is not the cook's to keep).
    @State var exampleHostEats: Bool?

    /// The dish as the plan shows it: as kept, an example menu with the
    /// switch as set here.
    private var shownDish: KitchenDish? {
        guard var dish = library.dish(id: dishID) else { return nil }
        if let on = exampleHostEats, dish.menu != nil { dish.menu?.hostEats = on ? true : nil }
        return dish
    }

    private func setHostEats(_ on: Bool) {
        guard var dish = library.dish(id: dishID), dish.menu != nil else { return }
        if isOwn {
            dish.menu?.hostEats = on ? true : nil
            _ = library.save(dish)
        } else {
            exampleHostEats = on
        }
    }

    /// A menu's switch "Ich esse mit", right on its plan.
    private func hostCard(_ dish: KitchenDish) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            // Switching needs Pro; a menu that has it on keeps its plan.
            Toggle(isOn: Binding(get: { dish.menu?.hostEats == true },
                                 set: { on in withPro(.hostEats) { setHostEats(on) } })) {
                HStack(spacing: 6) {
                    Text(String(localized: "Ich esse mit", bundle: .module))
                        .fontWeight(.semibold)
                    if !pro.isUnlocked(.hostEats) { CookProBadge() }
                }
            }
            Text(String(localized: "Der Plan erledigt vorher alles, was sich hält, damit Du mit Deinen Gästen am Tisch sitzt. Zwischen den Gängen bleibt nur, was kurz vor dem Servieren passieren muss.", bundle: .module))
                .font(.footnote)
                .foregroundStyle(Palette.subtitle(colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    var body: some View {
        ZStack {
            WarmBackground().ignoresSafeArea()
            if let dish = shownDish {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(dish.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(Palette.title(colorScheme))
                        if let plan = library.plan(for: dish) {
                            Button {
                                cookID = UUID()
                                // A run of this dish still under way is taken up, not started anew.
                                if let state = CookRunState.load(), state.dishID == dishID, state.isResumable {
                                    restoring = state
                                } else {
                                    restoring = nil
                                }
                                cooking = true
                            } label: {
                                Label(String(localized: "Kochen starten", bundle: .module), systemImage: "play.fill")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 6)
                            }
                            .buttonStyle(.borderedProminent)
                            if library.managesBudget {
                                verdictCard(plan)
                            }
                            if dish.menu != nil {
                                hostCard(dish)
                            }
                            ingredientsCard(plan)
                                .task(id: "\(library.knownFit(for: dish) == nil)|\(fitRound)") {
                                    guard library.knownFit(for: dish) == nil else { return }
                                    _ = await library.workOutFit(for: dish)
                                    fitRound += 1
                                }
                            // Worked out in the background (up to a hundred
                            // runs of the scheduler), shown once it is there.
                            let knownFit = library.knownFit(for: dish)
                            if let fit = knownFit ?? nil {
                                fitCard(fit, plan: plan)
                            }
                            if !plan.schedule.tableWindows.isEmpty {
                                tableCard(plan)
                            }
                            if !CookRunLog.shared.runs(of: dishID).isEmpty {
                                runsCard
                            }
                            // Without a time budget: the steps in order, no
                            // minutes, hands or waiting (as on the iPhone).
                            if library.managesBudget {
                                componentsCard(plan)
                                stepsCard(plan)
                                if !plan.schedule.waits(atLeast: 10).isEmpty {
                                    keepWarmCard(plan)
                                }
                            } else {
                                orderCard(plan)
                            }
                        } else {
                            Text(library.failure(for: dish) ?? "")
                                .foregroundStyle(Palette.danger(colorScheme))
                                .cardStyle()
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationTitle(String(localized: "Plan", bundle: .module))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(pro.title(String(localized: "Ablaufplan als PDF", bundle: .module), for: .planPDF)) {
                        withPro(.planPDF) { printing = true }
                    }
                    if isOwn {
                        if shownDish?.menu != nil {
                            Button(pro.title(String(localized: "Gänge bearbeiten", bundle: .module), for: .menu)) {
                                if let dish = shownDish {
                                    withPro(.menu) {
                                        editing = dish
                                        coursesID = UUID()
                                        editsCourses = true
                                    }
                                }
                            }
                        }
                        Button(shownDish?.menu != nil
                               ? String(localized: "Schritte bearbeiten", bundle: .module)
                               : String(localized: "Bearbeiten", bundle: .module)) {
                            if let dish = shownDish {
                                editing = dish
                                showsEditor = true
                            }
                        }
                        Button(String(localized: "Teilen", bundle: .module)) {
                            if let dish = shownDish {
                                Task {
                                    exportURL = await library.exportFile(of: [dish])
                                    if exportURL != nil { showsExporter = true }
                                }
                            }
                        }
                        Button(String(localized: "Gericht löschen", bundle: .module), role: .destructive) {
                            confirmsDeletion = true
                        }
                    } else {
                        Button(String(localized: "Als Vorlage übernehmen", bundle: .module)) {
                            if let dish = shownDish {
                                editing = library.template(from: dish)
                                showsEditor = true
                            }
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel(Text(String(localized: "Mehr", bundle: .module)))
            }
        }
        .appSheet(isPresented: $showsPro) {
            CookProPaywallView(highlighted: proFeature)
        }
        .appSheet(isPresented: $showsEditor) {
            DishEditorView(library: library, dish: editing) { dish in
                library.save(dish)
            }
        }
        .appSheet(isPresented: $editsCourses) {
            MenuComposerView(library: library, editing: editing) { menu in
                library.save(menu)
            }
            .id(coursesID)
        }
        .withDocumentExporter(isPresented: $showsExporter, contentType: .data, documentURL: exportURL)
        .appSheet(isPresented: $printing) {
            if let dish = shownDish, let plan = library.plan(for: dish) {
                PlanPDFSheet(plan: plan)
            }
        }
        .appSheet(isPresented: $showsLearned) {
            if let dish = shownDish {
                LearnedTimesView(dish: dish,
                                 suggestions: KitchenTimeLearning.suggestions(for: dish, from: CookRunLog.shared.runs(of: dishID))) { learned in
                    library.save(learned)
                }
            }
        }
        .appSheet(isPresented: $showsNutrition) {
            if let dish = shownDish, let plan = library.plan(for: dish) {
                DishNutritionView(dish: nutritionDish(plan))
            }
        }
        .onChange(of: showsNutrition) { _, shown in
            if !shown { nutritionRound += 1 }
        }
        .appSheet(isPresented: $showsComponent) {
            if let dish = shownDish, let plan = library.plan(for: dish) {
                ComponentIngredientsSheet(dish: plan.dish, component: shownComponent, persons: persons(of: dish))
            }
        }
        .appSheet(isPresented: $shopping) {
            if let dish = shownDish, let plan = library.plan(for: dish) {
                ShoppingListView(dish: plan.dish)
            }
        }
        .appSheet(isPresented: $cooking, backDismissDisabled: true) {
            if let dish = shownDish, let plan = library.plan(for: dish) {
                CookModeView(plan: plan, restoring: restoring)
                    .id(cookID)
            }
        }
        .alert(String(localized: "Gericht löschen?", bundle: .module), isPresented: $confirmsDeletion) {
            Button(String(localized: "Löschen", bundle: .module), role: .destructive) {
                library.delete(id: dishID)
                dismiss()
            }
            Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) {}
        }
    }

    private func verdictCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(plan.verdict)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(plan.fits ? Palette.good(colorScheme) : Palette.danger(colorScheme))
            Text(plan.reason)
                .font(.subheadline)
                .foregroundStyle(Palette.subtitle(colorScheme))
            HStack(spacing: 14) {
                Text(String(localized: "\(plan.schedule.cookingMinutes) Min.", bundle: .module))
                Text(String(localized: "Kette \(plan.schedule.criticalPathMinutes) Min.", bundle: .module))
                Text(String(localized: "Hände \(plan.schedule.handsMinutes) Min.", bundle: .module))
            }
            .font(.caption)
            .foregroundStyle(Palette.subtitle(colorScheme))
            // The oven heats ahead of the cooking; not part of its minutes.
            if plan.schedule.lead > 0 {
                Text(String(localized: "Vorher \(plan.schedule.lead) Min. Ofen vorheizen", bundle: .module))
                    .font(.caption)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
        .cardStyle()
    }

    /// How many ingredients, for how many, and the shopping list.
    @ViewBuilder
    private func ingredientsCard(_ plan: DishPlan) -> some View {
        if !plan.dish.ingredients.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(String(localized: "\(plan.dish.ingredients.count) Zutaten", bundle: .module))
                    .font(.headline)
                // Each component opens its own ingredients with the amounts
                // for the portions: what several share shows per component.
                let groups = KitchenShoppingList.groups(of: plan.dish)
                if groups.contains(where: { !$0.component.isEmpty }) {
                    ForEach(groups.map { $0.component }, id: \.self) { component in
                        Button {
                            showComponent(component)
                        } label: {
                            HStack {
                                Text(component.isEmpty ? String(localized: "Ohne Komponente", bundle: .module) : component)
                                Spacer()
                                // Skip has no plural forms: one by its own text.
                                let count = plan.dish.ingredients(of: component).count
                                Text(count == 1 ? String(localized: "1 Zutat", bundle: .module)
                                                : String(localized: "\(count) Zutaten", bundle: .module))
                                    .font(.footnote)
                                    .foregroundStyle(Palette.subtitle(colorScheme))
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(Palette.subtitle(colorScheme))
                            }
                            .foregroundStyle(Palette.accentText(colorScheme))
                        }
                        .buttonStyle(.plain)
                    }
                }
                portionsControl(base: shownDish?.servings)
                Button(String(localized: "Einkaufsliste", bundle: .module)) {
                    shopping = true
                }
                .buttonStyle(.bordered)
                // The estimate per portion, from the ingredients.
                Button {
                    withPro(.nutrition) { showsNutrition = true }
                } label: {
                    HStack(spacing: 6) {
                        Text(nutritionTitle(plan))
                        if !pro.isUnlocked(.nutrition) { CookProBadge() }
                    }
                }
                .buttonStyle(.bordered)
            }
            .cardStyle()
        }
    }

    /// The dish the nutrition estimate is about: as the recipe gives it when
    /// it says for how many (the estimate is per portion then), else the
    /// amount cooked.
    private func nutritionDish(_ plan: DishPlan) -> KitchenDish {
        if let dish = shownDish, let servings = dish.servings, servings > 0 { return dish }
        return plan.dish
    }

    private func nutritionTitle(_ plan: DishPlan) -> String {
        _ = nutritionRound
        // Locked, the figures stay behind the paywall, as on the iPhone.
        guard pro.isUnlocked(.nutrition) else { return String(localized: "Nährwerte", bundle: .module) }
        let estimate = KitchenNutrition.estimate(nutritionDish(plan), assignments: NutritionAssignments.current)
        return estimate.hasValue ? nutritionSummary(estimate) : String(localized: "Nährwerte", bundle: .module)
    }

    private func showComponent(_ component: String) {
        shownComponent = component
        showsComponent = true
    }

    /// For how many the amounts are cooked, when the recipe says for how many.
    private func persons(of dish: KitchenDish) -> Int? {
        guard let base = dish.servings, base > 0 else { return nil }
        return max(1, Int((Double(base) * library.portionFactor(for: dishID)).rounded()))
    }

    /// For how many: persons when the recipe says, otherwise a factor.
    /// Only the amounts change; the steps keep their minutes.
    @ViewBuilder
    private func portionsControl(base: Int?) -> some View {
        let factor = library.portionFactor(for: dishID)
        if let base, base > 0 {
            let persons = max(1, Int((Double(base) * factor).rounded()))
            Stepper(String(localized: "Für \(persons) Personen", bundle: .module),
                    value: Binding(get: { persons },
                                   set: { library.setPortionFactor(KitchenPortions.factor(servings: $0, base: base), for: dishID) }),
                    in: 1...24)
            if persons != base {
                Text(library.managesBudget
                     ? String(localized: "Rezept für \(base) Personen · die Zeiten bleiben gleich", bundle: .module)
                     : String(localized: "Rezept für \(base) Personen", bundle: .module))
                    .font(.caption)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        } else {
            let factors = KitchenPortions.factors
            let index = factors.firstIndex(where: { abs($0 - factor) < 0.001 }) ?? 1
            let shown = IngredientDraft.text(for: factors[index])
            Stepper(String(localized: "Menge ×\(shown /*%@*/)", bundle: .module),
                    value: Binding(get: { index }, set: { library.setPortionFactor(factors[$0], for: dishID) }),
                    in: 0...(factors.count - 1))
            if library.managesBudget, factors[index] != 1 {
                Text(String(localized: "Die Zeiten bleiben gleich", bundle: .module))
                    .font(.caption)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
    }

    /// The times this dish was cooked on the stopwatch, newest first.
    private var runsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "Gekocht", bundle: .module))
                .font(.headline)
            if library.managesBudget, let dish = shownDish,
               !KitchenTimeLearning.suggestions(for: dish, from: CookRunLog.shared.runs(of: dishID)).isEmpty {
                Button {
                    withPro(.learnedTimes) { showsLearned = true }
                } label: {
                    HStack(spacing: 6) {
                        Text(String(localized: "Gemessene Zeiten übernehmen", bundle: .module))
                        if !pro.isUnlocked(.learnedTimes) { CookProBadge() }
                    }
                }
                .buttonStyle(.bordered)
            }
            ForEach(Array(CookRunLog.shared.runs(of: dishID).prefix(5)), id: \.id) { run in
                HStack {
                    // In the app's language: Locale.current does not follow the
                    // device on Android.
                    Text(run.startedAt.formatted(.dateTime.day().month(.abbreviated).year().hour().minute().locale(AppSettings.locale)))
                        .font(.subheadline)
                    Spacer()
                    Text(run.relaxed == true ? String(localized: "Entspannt", bundle: .module)
                                             : KitchenCookRun.clockText(run.totalSeconds))
                        .font(.subheadline)
                        .foregroundStyle(Palette.accentText(colorScheme))
                }
            }
        }
        .cardStyle()
    }

    /// "So passt es": which steps to cook at the short end of their window.
    private func fitCard(_ fit: KitchenFit, plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(String(localized: "So passt es", bundle: .module))
                .font(.headline)
            ForEach(fit.shortenings, id: \.task) { cut in
                if let task = plan.dish.tasks.first(where: { $0.id == cut.task }) {
                    Text(String(localized: "\(task.name /*%@*/): \(cut.to) statt \(cut.from) Minuten", bundle: .module))
                        .font(.subheadline)
                }
            }
            if fit.schedule.fits {
                Text(String(localized: "Mit diesen Garzeiten passt es in \(library.budget) Minuten", bundle: .module))
                    .font(.subheadline)
                    .foregroundStyle(Palette.good(colorScheme))
            } else {
                Text(String(localized: "Auch mit den kürzesten Garzeiten fehlen \(fit.schedule.shortfall) Minuten", bundle: .module))
                    .font(.subheadline)
                    .foregroundStyle(Palette.danger(colorScheme))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// A menu the cook eats along: per meal, what is left for the hands at
    /// the table and what waits until the guests have eaten.
    private func tableCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "Am Tisch", bundle: .module))
                .font(.headline)
            Text(String(localized: "Alles, was sich hält, ist vorher erledigt. Zwischen den Gängen bleibt nur das:", bundle: .module))
                .font(.subheadline)
                .foregroundStyle(Palette.subtitle(colorScheme))
            ForEach(plan.schedule.tableWindows, id: \.meal) { window in
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.dish.tasks.first { $0.id == window.meal }?.name ?? "")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    if window.during.isEmpty {
                        Text(String(localized: "Während des Essens nichts zu tun", bundle: .module))
                            .font(.subheadline)
                            .foregroundStyle(Palette.good(colorScheme))
                    } else {
                        let names = stepNames(window.during, in: plan)
                        Text(String(localized: "Während des Essens \(window.duringMinutes) Min.: \(names /*%@*/)", bundle: .module))
                            .font(.subheadline)
                    }
                    if !window.after.isEmpty {
                        let names = stepNames(window.after, in: plan)
                        Text(String(localized: "Danach \(window.afterMinutes) Min.: \(names /*%@*/)", bundle: .module))
                            .font(.subheadline)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// The steps by name, with their component — "Anrichten" alone does not
    /// say which course.
    private func stepNames(_ steps: [KitchenStepMinutes], in plan: DishPlan) -> String {
        steps.compactMap { step in
            plan.dish.tasks.first { $0.id == step.task }.map { task in
                task.component.isEmpty ? task.name : "\(task.name) (\(task.component))"
            }
        }
        .joined(separator: ", ")
    }

    /// "Warm halten": what is done early and waits ten minutes or more.
    private func keepWarmCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(String(localized: "Warm halten", bundle: .module))
                .font(.headline)
            ForEach(plan.schedule.waits(atLeast: 10), id: \.task) { wait in
                if let task = plan.dish.tasks.first(where: { $0.id == wait.task }) {
                    Text(String(localized: "\(task.name /*%@*/) wartet \(wait.minutes) Minuten", bundle: .module))
                        .font(.subheadline)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// The hands-on minutes of each component, longest first.
    private func componentsCard(_ plan: DishPlan) -> some View {
        let rows = plan.schedule.handsByComponent.map { ComponentHands(component: $0.component, minutes: $0.minutes) }
        let longest = max(1, rows.first?.minutes ?? 1)
        return VStack(alignment: .leading, spacing: 10) {
            Text(String(localized: "Handarbeit je Komponente", bundle: .module))
                .font(.headline)
            ForEach(rows) { row in
                ComponentHandsRow(row: row, longest: longest)
            }
        }
        .cardStyle()
    }

    /// The plan as a timeline per component, or every step at its minute
    /// in the order of the plan.
    private func stepsCard(_ plan: DishPlan) -> some View {
        let placements = plan.schedule.placements.sorted { ($0.start, $0.end) < ($1.start, $1.end) }
        return VStack(alignment: .leading, spacing: 10) {
            Text(String(localized: "Zeitplan", bundle: .module))
                .font(.headline)
            Picker(String(localized: "Darstellung", bundle: .module), selection: $planAsList) {
                Text(String(localized: "Zeitachse", bundle: .module)).tag(false)
                Text(String(localized: "Liste", bundle: .module)).tag(true)
            }
            .pickerStyle(.segmented)
            .onChange(of: planAsList) { _, asList in
                SettingsFile.set(asList, forKey: "settings.planAsList")
            }
            if !planAsList {
                PlanTimelineView(layout: KitchenTimelineLayout(schedule: plan.schedule, components: plan.dish.components),
                                 dish: plan.dish, onComponent: { showComponent($0) })
            } else {
                stepRows(placements, dish: plan.dish)
            }
        }
        .cardStyle()
    }

    /// "Ablauf": every step numbered in the order the cook does them, with
    /// component and stove or oven, without minutes (no time budget).
    private func orderCard(_ plan: DishPlan) -> some View {
        let placements = plan.schedule.placements.sorted { ($0.start, $0.end) < ($1.start, $1.end) }
        return VStack(alignment: .leading, spacing: 10) {
            Text(String(localized: "Ablauf", bundle: .module))
                .font(.headline)
            ForEach(Array(placements.enumerated()), id: \.element.id) { index, placement in
                HStack(alignment: .top, spacing: 10) {
                    Text(verbatim: "\(index + 1).")
                        .font(.subheadline)
                        .foregroundStyle(Palette.accentText(colorScheme))
                        .frame(width: 28, alignment: .trailing)
                    stepText(placement, dish: plan.dish, detail: orderDetail(placement))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// A step's name, what it takes in hand, its component (opening the
    /// component's ingredients) and `detail`.
    private func stepText(_ placement: KitchenPlacement, dish: KitchenDish, detail: String) -> some View {
        let ingredients = dish.ingredients(for: placement.task)
        return VStack(alignment: .leading, spacing: 2) {
            Text(placement.task.name)
                .font(.subheadline)
            if !ingredients.isEmpty {
                Text(ingredients.stepLine(locale: AppSettings.locale))
                    .font(.footnote)
                    .foregroundStyle(Palette.title(colorScheme))
            }
            HStack(spacing: 6) {
                if !placement.task.component.isEmpty {
                    ComponentNameLink(dish: dish, component: placement.task.component, onOpen: { showComponent($0) })
                }
                if !detail.isEmpty {
                    Text(detail)
                }
            }
            .font(.caption)
            .foregroundStyle(Palette.subtitle(colorScheme))
        }
    }

    /// "Herd" – the stove or oven, no minutes; the component stands beside it.
    private func orderDetail(_ placement: KitchenPlacement) -> String {
        var parts: [String] = []
        switch placement.task.station {
        case .burner: parts.append(String(localized: "Herd", bundle: .module))
        case .oven: parts.append(String(localized: "Ofen", bundle: .module))
        case nil: break
        }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func stepRows(_ placements: [KitchenPlacement], dish: KitchenDish) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(placements, id: \.id) { placement in
                HStack(alignment: .top, spacing: 10) {
                    Text(verbatim: "\(placement.start)–\(placement.end)")
                        .font(.caption)
                        .foregroundStyle(Palette.accentText(colorScheme))
                        .frame(width: 56, alignment: .leading)
                    stepText(placement, dish: dish, detail: stepDetail(placement))
                }
            }
        }
    }

    /// "Herd · 3 Min. Hände" – where and how long the hands work; the
    /// component stands beside it.
    private func stepDetail(_ placement: KitchenPlacement) -> String {
        var parts: [String] = []
        switch placement.task.station {
        case .burner: parts.append(String(localized: "Herd", bundle: .module))
        case .oven: parts.append(String(localized: "Ofen", bundle: .module))
        case nil: break
        }
        if placement.task.handsMinutes > 0 {
            parts.append(String(localized: "\(placement.task.handsMinutes) Min. Hände", bundle: .module))
        }
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// One component's hands-on minutes, for the bar chart of the plan.
struct ComponentHands: Identifiable {
    let component: String
    let minutes: Int
    var id: String { component }
}

struct ComponentHandsRow: View {
    let row: ComponentHands
    let longest: Int
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(row.component.isEmpty ? String(localized: "Ohne Komponente", bundle: .module) : row.component)
                Spacer()
                Text(String(localized: "\(row.minutes) Min.", bundle: .module))
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
            .font(.subheadline)
            GeometryReader { proxy in
                Capsule()
                    .fill(Palette.accent(colorScheme))
                    .frame(width: proxy.size.width * Double(row.minutes) / Double(longest), height: 6)
            }
            .frame(height: 6)
        }
    }
}
