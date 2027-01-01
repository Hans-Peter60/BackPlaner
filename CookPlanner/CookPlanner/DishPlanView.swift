//
//  DishPlanView.swift
//  CookPlanner
//
//  One dish planned against the clock: the verdict and its reason, where
//  the hands' minutes go, the timeline, what wants keeping warm, and the
//  way into the cook mode.
//

import BakePlannerCore
import StoreKit
import SwiftUI

struct DishPlanView: View {

    @Environment(DishLibrary.self) private var library
    @AppStorage(CookSettings.budgetKey) private var budget = CookSettings.defaultBudget
    @AppStorage(CookSettings.burnersKey) private var burners = CookSettings.defaultBurners
    @AppStorage(CookSettings.ovensKey) private var ovens = CookSettings.defaultOvens
    /// Without a time budget the plan shows the steps in their order:
    /// no verdict, no minutes, no hands or keep-warm figures.
    @AppStorage(CookSettings.managesBudgetKey) private var managesBudget = CookSettings.defaultManagesBudget
    @State private var dish: KitchenDish
    @State private var cooking = false
    /// The Pro feature whose paywall is showing.
    @State private var proOffer: CookProOffer?
    @State private var editing = false
    /// A menu that knows its courses opens in the composer again.
    @State private var editingCourses = false
    @State private var shopping = false
    @State private var printing = false
    @State private var shownRun: KitchenCookRun?
    /// The newest record when cooking began, to open the one it adds.
    @State private var runBeforeCooking: String?
    /// The record that opened right after cooking; closing it may be the
    /// moment to ask for a store rating.
    @State private var reviewCandidate: String?
    @Environment(\.requestReview) private var requestReview
    @State private var showingLearned = false
    @State private var showingNutrition = false
    @AppStorage(NutritionAssignments.key) private var nutritionAssignments = ""
    @State private var savedCopyName: String?
    @State private var runLog = CookRunLog.shared
    /// The plan as a timeline or as a list, remembered.
    @AppStorage("settings.planAsList") private var planAsList = false
    /// How much more or less than the recipe is cooked, kept per dish.
    @State private var portionFactor: Double
    /// The component whose ingredients are showing.
    @State private var shownComponent: ComponentChoice?

    /// Siri's "Kochen starten" and the link behind it: the cook mode comes
    /// up on its own.
    @State private var requests = AppRequests.shared

    init(dish: KitchenDish) {
        _dish = State(initialValue: dish)
        _portionFactor = State(initialValue: CookSettings.portionFactor(for: dish.id))
    }

    /// The dish with its amounts for the chosen portions; the plan, the
    /// cook mode and the shopping list work with this one.
    private var cookedDish: KitchenDish { dish.scaled(by: portionFactor) }

    /// The examples are not the cook's to change; a copy of one is.
    private var isOwn: Bool { dish.source != .sample }

    private var planBudget: Int? { CookSettings.planBudget(budget, managesBudget: managesBudget) }

    private var plan: DishPlan? {
        DishPlan(dish: cookedDish, budget: planBudget, burners: burners, ovens: ovens)
    }

    /// The dish cut within its steps' windows, when the nominal plan does
    /// not fit and cutting is what helps.
    private func fit(for plan: DishPlan) -> KitchenFit? {
        guard managesBudget, !plan.fits, plan.schedule.limit != .hands,
              let fit = try? KitchenScheduler.fit(plan.dish.tasks, kitchen: plan.schedule.kitchen, budget: budget,
                                                  table: plan.schedule.table),
              !fit.shortenings.isEmpty else { return nil }
        return fit
    }

    var body: some View {
        ScrollView {
            if plan == nil {
                ContentUnavailableView {
                    Label("Kein Plan", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(DishPlan.failure(dish: cookedDish, budget: planBudget, burners: burners, ovens: ovens) ?? "Der Plan geht nicht auf.")
                } actions: {
                    if isOwn {
                        Button("Bearbeiten") { editing = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Theme.accentBottom)
                    }
                }
                .padding(.top, 40)
            }
            if let plan {
                VStack(alignment: .leading, spacing: 16) {
                    // The name is too long for the bar; it heads the content.
                    Text(verbatim: dish.name)
                        .font(Theme.brandFont(20))
                        .foregroundColor(Theme.title)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 4)
                    if managesBudget {
                        verdictCard(plan)
                    }
                    if dish.menu != nil {
                        hostCard
                    }
                    if !dish.ingredients.isEmpty {
                        ingredientsCard
                    }
                    if let fit = fit(for: plan) {
                        fitCard(fit, plan: plan)
                    }
                    if !plan.schedule.tableWindows.isEmpty {
                        tableCard(plan)
                    }
                    if managesBudget {
                        handsCard(plan)
                        timelineCard(plan)
                    } else {
                        stepsCard(plan)
                    }
                    if !runLog.runs(of: dish.id).isEmpty {
                        runsCard
                    }
                    if managesBudget, !plan.schedule.waits(atLeast: 10).isEmpty {
                        keepWarmCard(plan)
                    }
                    Button {
                        cooking = true
                    } label: {
                        Label("Kochen starten", systemImage: "timer")
                            .font(Theme.bodyFont(17).weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accentBottom)
                }
                .padding()
            }
        }
        .warmBackground()
        .navigationTitle("Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !dish.ingredients.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        shopping = true
                    } label: {
                        Image(systemName: "cart")
                    }
                    .accessibilityLabel("Einkaufsliste")
                }
                if plan != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            withCookPro(.planPDF, offer: $proOffer) { printing = true }
                        } label: {
                            Image(systemName: "printer")
                        }
                        .accessibilityLabel("Ablaufplan als PDF")
                    }
                }
            }
            if isOwn {
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: DishFileExport(dishes: [dish]),
                              message: Text(verbatim: CookShareFooter.text),
                              preview: SharePreview(Text(verbatim: dish.name))) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Gericht teilen")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if dish.menu != nil {
                        Menu("Bearbeiten") {
                            Button {
                                withCookPro(.menu, offer: $proOffer) { editingCourses = true }
                            } label: {
                                Label("Gänge bearbeiten", systemImage: "list.number")
                            }
                            Button {
                                editing = true
                            } label: {
                                Label("Schritte bearbeiten", systemImage: "pencil")
                            }
                        }
                    } else {
                        Button("Bearbeiten") { editing = true }
                    }
                }
            }
        }
        .sheet(item: $shownComponent) { choice in
            ComponentIngredientsView(dish: cookedDish, component: choice.name, persons: persons)
        }
        .sheet(isPresented: $shopping) {
            ShoppingListView(dish: cookedDish)
        }
        .cookProPaywall($proOffer)
        .sheet(isPresented: $printing) {
            if let plan {
                PlanPDFSheet(plan: plan)
            }
        }
        .sheet(item: $shownRun, onDismiss: askForReviewIfDue) { run in
            CookRunView(runID: run.id)
        }
        .sheet(isPresented: $showingNutrition) {
            DishNutritionView(dish: nutritionDish, isSample: !isOwn)
        }
        .sheet(isPresented: $showingLearned) {
            LearnedTimesView(dish: dish, suggestions: learnedSuggestions) { learned in
                if learned.id == dish.id {
                    if library.save(learned) { dish = learned }
                } else if library.save(learned) {
                    savedCopyName = learned.name
                }
            }
        }
        .alert("Als eigenes Gericht gesichert", isPresented: Binding(get: { savedCopyName != nil },
                                                                       set: { if !$0 { savedCopyName = nil } })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Die Kopie mit den gemessenen Zeiten steht unter „Meine Gerichte“.")
        }
        .sheet(isPresented: $editing) {
            DishEditorView(dish: dish) { saved in
                if library.save(saved) { dish = saved }
            }
        }
        .sheet(isPresented: $editingCourses) {
            MenuComposerView(editing: dish) { saved in
                if library.save(saved) { dish = saved }
            }
        }
        .onChange(of: cooking) { _, isCooking in
            if isCooking { runBeforeCooking = runLog.runs(of: dish.id).first?.id }
        }
        // A cover presented while the push is still animating is dropped;
        // the cook mode comes up once the plan has settled.
        // ⌘⏎ on the plan starts cooking.
        .onChange(of: requests.command) { _, command in
            guard command == .startCooking, plan != nil else { return }
            requests.command = nil
            if !cooking { cooking = true }
        }
        .onChange(of: requests.cookDishID, initial: true) { _, id in
            guard id == dish.id, plan != nil else { return }
            requests.cookDishID = nil
            Task {
                try? await Task.sleep(for: .milliseconds(600))
                if !cooking { cooking = true }
            }
        }
        // A record kept at the end opens at once, for the stars and a photo.
        .fullScreenCover(isPresented: $cooking, onDismiss: {
            if let newest = runLog.runs(of: dish.id).first, newest.id != runBeforeCooking {
                reviewCandidate = newest.id
                shownRun = newest
            }
        }) {
            if let plan {
                CookModeView(plan: plan)
            }
        }
    }

    /// After the record of a dish just cooked is closed – with its stars
    /// given, if any – the store's rating sheet, when the package says it
    /// is a good moment (`KitchenReviewPrompt`). The system decides whether
    /// it really shows.
    private func askForReviewIfDue() {
        guard let id = reviewCandidate else { return }
        reviewCandidate = nil
        guard let run = runLog.run(id: id) else { return }
        let defaults = UserDefaults.standard
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let history = KitchenReviewPrompt.History(lastAskedVersion: defaults.string(forKey: "review.lastAskedVersion"),
                                                  lastAskedAt: defaults.object(forKey: "review.lastAskedAt") as? Date)
        guard KitchenReviewPrompt.shouldAsk(after: run, keptRuns: runLog.runs.count, history: history,
                                            currentVersion: version) else { return }
        defaults.set(version, forKey: "review.lastAskedVersion")
        defaults.set(Date.now, forKey: "review.lastAskedAt")
        Task {
            // Let the sheet finish going away first.
            try? await Task.sleep(for: .milliseconds(700))
            requestReview()
        }
    }

    private var learnedSuggestions: [KitchenTimeLearning.Suggestion] {
        KitchenTimeLearning.suggestions(for: dish, from: runLog.runs(of: dish.id))
    }

    /// The times this dish was cooked on the stopwatch, newest first.
    private var runsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Gekocht", systemImage: "stopwatch")
                .font(Theme.bodyFont(16).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            // What the records say the steps really take.
            if managesBudget, !learnedSuggestions.isEmpty {
                Button {
                    withCookPro(.learnedTimes, offer: $proOffer) { showingLearned = true }
                } label: {
                    HStack(spacing: 6) {
                        Label("Gemessene Zeiten für \(learnedSuggestions.count) Schritte übernehmen", systemImage: "wand.and.stars")
                            .font(Theme.bodyFont(14).weight(.semibold))
                        if !CookPro.shared.isUnlocked(.learnedTimes) { CookProBadge() }
                    }
                }
                .buttonStyle(.bordered)
                .tint(Theme.accentText)
            }
            ForEach(runLog.runs(of: dish.id).prefix(5)) { run in
                Button {
                    shownRun = run
                } label: {
                    HStack {
                        RunThumbnail(run: run, size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: run.startedAt.formatted(date: .abbreviated, time: .shortened))
                                .foregroundColor(Theme.cardTitle)
                            if let rating = run.rating {
                                StarsText(rating: rating)
                            }
                        }
                        Spacer()
                        if managesBudget, !run.isManualEntry {
                            Text(verbatim: KitchenCookRun.clockText(run.totalSeconds))
                                .monospacedDigit()
                                .foregroundColor(Theme.accentText)
                        }
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundColor(Theme.subtitle)
                    }
                    .font(Theme.bodyFont(14))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Protokoll löschen", role: .destructive) { runLog.delete(id: run.id) }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// How much to buy, and the way to the list.
    private var ingredientsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(dish.ingredients.count) Zutaten")
                    .font(Theme.bodyFont(16).weight(.semibold))
                    .foregroundColor(Theme.cardTitle)
            }
            // Each component opens its own ingredients with the amounts for
            // the portions: what several components share shows per component.
            let components = KitchenShoppingList.groups(of: dish).map(\.component)
            if components.contains(where: { !$0.isEmpty }) {
                WrappingRow {
                    ForEach(components, id: \.self) { component in
                        Button {
                            shownComponent = ComponentChoice(name: component)
                        } label: {
                            Text(verbatim: component.isEmpty ? String(localized: "Ohne Komponente") : component)
                                .font(Theme.bodyFont(13))
                        }
                        .buttonStyle(.bordered)
                        .tint(Theme.accentText)
                        .accessibilityHint(Text("Zeigt die Zutaten dieser Komponente"))
                    }
                }
            }
            portionsControl
            Button {
                shopping = true
            } label: {
                Label("Einkaufsliste", systemImage: "cart")
            }
            .buttonStyle(.bordered)
            .tint(Theme.accentText)
            // The estimate per portion, from the ingredients (Pro).
            Button {
                withCookPro(.nutrition, offer: $proOffer) { showingNutrition = true }
            } label: {
                HStack(spacing: 6) {
                    Label(nutritionTitle, systemImage: "flame")
                    if !CookPro.shared.isUnlocked(.nutrition) { CookProBadge() }
                }
            }
            .buttonStyle(.bordered)
            .tint(Theme.accentText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// The dish the nutrition estimate is about: as the recipe gives it when
    /// it says for how many (the estimate is per portion then), else the
    /// amount cooked.
    private var nutritionDish: KitchenDish {
        if let servings = dish.servings, servings > 0 { return dish }
        return cookedDish
    }

    /// "ca. 640 kcal pro Portion" once Pro is open, "Nährwerte" before.
    private var nutritionTitle: String {
        guard CookPro.shared.isUnlocked(.nutrition) else { return String(localized: "Nährwerte") }
        let estimate = KitchenNutrition.estimate(nutritionDish,
                                                 assignments: KitchenNutritionAssignments.decode(nutritionAssignments))
        return estimate.hasValue ? estimate.summary : String(localized: "Nährwerte")
    }

    /// For how many: persons when the recipe says, otherwise a factor.
    /// Only the amounts change; the steps keep their minutes.
    @ViewBuilder
    /// For how many the amounts are cooked, when the recipe says for how many.
    private var persons: Int? {
        guard let base = dish.servings, base > 0 else { return nil }
        return max(1, Int((Double(base) * portionFactor).rounded()))
    }

    private var portionsControl: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let base = dish.servings, base > 0 {
                let persons = max(1, Int((Double(base) * portionFactor).rounded()))
                Stepper(value: Binding(get: { persons },
                                       set: { setPortionFactor(KitchenPortions.factor(servings: $0, base: base)) }),
                        in: 1...24) {
                    Text("Für \(persons) Personen")
                        .font(Theme.bodyFont(15))
                        .foregroundColor(Theme.cardTitle)
                }
                if persons != base {
                    Text(managesBudget ? "Rezept für \(base) Personen · die Zeiten bleiben gleich" : "Rezept für \(base) Personen")
                        .font(Theme.bodyFont(12))
                        .foregroundColor(Theme.subtitle)
                }
            } else {
                let factors = KitchenPortions.factors
                let index = factors.firstIndex(where: { abs($0 - portionFactor) < 0.001 }) ?? 1
                Stepper(value: Binding(get: { index }, set: { setPortionFactor(factors[$0]) }),
                        in: 0...(factors.count - 1)) {
                    Text("Menge ×\(factors[index].formatted(.number.precision(.fractionLength(0...1))))")
                        .font(Theme.bodyFont(15))
                        .foregroundColor(Theme.cardTitle)
                }
                if managesBudget, factors[index] != 1 {
                    Text("Die Zeiten bleiben gleich")
                        .font(Theme.bodyFont(12))
                        .foregroundColor(Theme.subtitle)
                }
            }
        }
    }

    private func setPortionFactor(_ factor: Double) {
        portionFactor = factor
        CookSettings.setPortionFactor(factor, for: dish.id)
    }

    private func verdictCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(plan.verdict)
                .font(Theme.brandFont(26))
                .foregroundColor(plan.fits ? Theme.good : Theme.danger)
            Text(plan.reason)
                .font(Theme.bodyFont(15))
                .foregroundColor(Theme.subtitle)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                Label("\(plan.schedule.cookingMinutes) Min.", systemImage: "clock")
                Label("Kette \(plan.schedule.criticalPathMinutes) Min.", systemImage: "link")
                Label("Hände \(plan.schedule.handsMinutes) Min.", systemImage: "hand.raised")
            }
            .font(Theme.bodyFont(13))
            .foregroundColor(Theme.subtitle)
            .padding(.top, 4)
            // The oven heats ahead of the cooking; not part of its minutes.
            if plan.schedule.lead > 0 {
                Label("Vorher \(plan.schedule.lead) Min. Ofen vorheizen", systemImage: "flame")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func fitCard(_ fit: KitchenFit, plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("So passt es")
                .font(Theme.bodyFont(16).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            ForEach(fit.shortenings, id: \.task) { cut in
                if let task = plan.dish.tasks.first(where: { $0.id == cut.task }) {
                    Text("\(task.name): \(cut.to) statt \(cut.from) Minuten")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.cardTitle)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if fit.schedule.fits {
                Text("Mit diesen Garzeiten passt es in \(budget) Minuten")
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.good)
            } else {
                Text("Auch mit den kürzesten Garzeiten fehlen \(fit.schedule.shortfall) Minuten")
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.warning)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func handsCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Handarbeit je Komponente")
                .font(Theme.bodyFont(16).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            let total = max(1, plan.schedule.handsMinutes)
            ForEach(plan.schedule.handsByComponent, id: \.component) { entry in
                HStack {
                    Text(verbatim: entry.component)
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.cardTitle)
                    Spacer()
                    Text("\(entry.minutes) Min.")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.subtitle)
                }
                GeometryReader { geometry in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Theme.accent)
                        .frame(width: geometry.size.width * CGFloat(entry.minutes) / CGFloat(total))
                }
                .frame(height: 6)
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func timelineCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Zeitplan")
                    .font(Theme.bodyFont(16).weight(.semibold))
                    .foregroundColor(Theme.cardTitle)
                Spacer()
                Picker("Darstellung", selection: $planAsList) {
                    Image(systemName: "chart.bar.xaxis").accessibilityLabel("Zeitachse").tag(false)
                    Image(systemName: "list.bullet").accessibilityLabel("Liste").tag(true)
                }
                .pickerStyle(.segmented)
                .frame(width: 110)
            }
            if planAsList {
                ForEach(plan.schedule.placements.sorted { ($0.start, $0.task.id) < ($1.start, $1.task.id) }) { placement in
                    TimelineRow(placement: placement, dish: plan.dish, shownComponent: $shownComponent)
                }
            } else {
                PlanTimelineView(layout: KitchenTimelineLayout(schedule: plan.schedule, components: plan.dish.components),
                                 dish: plan.dish, persons: persons)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// Without a time budget: the steps in the order they come, without
    /// minutes — only a pot's or the oven's own time and temperature.
    private func stepsCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ablauf")
                .font(Theme.bodyFont(16).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            let ordered = plan.schedule.placements.sorted { ($0.start, $0.task.id) < ($1.start, $1.task.id) }
            ForEach(Array(ordered.enumerated()), id: \.element.id) { index, placement in
                TimelineRow(placement: placement, number: index + 1, dish: plan.dish, shownComponent: $shownComponent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// A menu's switch "Ich esse mit", right on its plan: the plan follows
    /// at once; the cook's own menu keeps it, an example only while it is
    /// open.
    private var hostCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: Binding(get: { dish.menu?.hostEats == true },
                                 set: { on in withCookPro(.hostEats, offer: $proOffer) { setHostEats(on) } })) {
                HStack(spacing: 6) {
                    Text("Ich esse mit")
                        .font(Theme.bodyFont(16).weight(.semibold))
                        .foregroundColor(Theme.cardTitle)
                    if !CookPro.shared.isUnlocked(.hostEats) { CookProBadge() }
                }
            }
            .tint(Theme.accentBottom)
            Text("Der Plan erledigt vorher alles, was sich hält, damit Du mit Deinen Gästen am Tisch sitzt. Zwischen den Gängen bleibt nur, was kurz vor dem Servieren passieren muss.")
                .font(Theme.bodyFont(13))
                .foregroundColor(Theme.subtitle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func setHostEats(_ on: Bool) {
        var changed = dish
        changed.menu?.hostEats = on ? true : nil
        if isOwn {
            if library.save(changed) { dish = changed }
        } else {
            dish = changed
        }
    }

    /// A menu the cook eats along: per meal, what is left for the hands
    /// at the table and what waits until the guests have eaten.
    private func tableCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Am Tisch")
                .font(Theme.bodyFont(16).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            Text("Alles, was sich hält, ist vorher erledigt. Zwischen den Gängen bleibt nur das:")
                .font(Theme.bodyFont(14))
                .foregroundColor(Theme.subtitle)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(plan.schedule.tableWindows, id: \.meal) { window in
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: plan.dish.tasks.first { $0.id == window.meal }?.name ?? "")
                        .font(Theme.bodyFont(14).weight(.semibold))
                        .foregroundColor(Theme.cardTitle)
                    if window.during.isEmpty {
                        Text("Während des Essens nichts zu tun")
                            .font(Theme.bodyFont(14))
                            .foregroundColor(Theme.good)
                    } else {
                        Text("Während des Essens \(window.duringMinutes) Min.: \(names(window.during, in: plan))")
                            .font(Theme.bodyFont(14))
                            .foregroundColor(Theme.cardTitle)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !window.after.isEmpty {
                        Text("Danach \(window.afterMinutes) Min.: \(names(window.after, in: plan))")
                            .font(Theme.bodyFont(14))
                            .foregroundColor(Theme.subtitle)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func names(_ steps: [KitchenStepMinutes], in plan: DishPlan) -> String {
        // "Anrichten" alone does not say which course; the component does.
        steps.compactMap { step in
            plan.dish.tasks.first { $0.id == step.task }.map { task in
                task.component.isEmpty ? task.name : "\(task.name) (\(task.component))"
            }
        }
        .formatted(.list(type: .and))
    }

    private func keepWarmCard(_ plan: DishPlan) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Warm halten")
                .font(Theme.bodyFont(16).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            ForEach(plan.schedule.waits(atLeast: 10), id: \.task) { wait in
                if let task = plan.dish.tasks.first(where: { $0.id == wait.task }) {
                    Text("\(task.name) wartet \(wait.minutes) Minuten")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.subtitle)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// One step on the timeline: minutes, hands, station, name and component.
/// With a `number` (no time budget) the step's place in the order stands
/// where the minutes would be.
struct TimelineRow: View {
    let placement: KitchenPlacement
    var number: Int? = nil
    /// The dish as cooked: the row lists the step's ingredients, and its
    /// component opens the component's.
    var dish: KitchenDish? = nil
    var shownComponent: Binding<ComponentChoice?> = .constant(nil)

    private var ingredients: [KitchenIngredient] { dish?.ingredients(for: placement.task) ?? [] }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(verbatim: number.map { "\($0)." } ?? "\(placement.start)–\(placement.end)")
                .font(Theme.bodyFont(13).monospacedDigit())
                .foregroundColor(Theme.subtitle)
                .frame(width: number == nil ? 52 : 28, alignment: .trailing)
            HStack(spacing: 4) {
                if placement.task.handsMinutes > 0 {
                    Image(systemName: "hand.raised.fill")
                        .accessibilityLabel("Hände")
                }
                if let symbol = placement.task.stationSymbol {
                    Image(systemName: symbol)
                        .accessibilityLabel(placement.task.station == .oven ? "Ofen" : "Platte")
                }
            }
            .font(.system(size: 12))
            .foregroundColor(Theme.accentText)
            .frame(width: 34, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: placement.task.name)
                    .font(Theme.bodyFont(14))
                    .foregroundColor(Theme.cardTitle)
                    .fixedSize(horizontal: false, vertical: true)
                // What the step takes in hand, as in the cook mode.
                if !ingredients.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Image(systemName: "cart")
                            .accessibilityHidden(true)
                        Text(verbatim: ingredients.stepLine())
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.cardTitle)
                }
                HStack(spacing: 6) {
                    if !placement.task.component.isEmpty {
                        ComponentNameButton(dish: dish, component: placement.task.component, shown: shownComponent)
                    }
                    if let window = placement.task.unattendedWindow {
                        Text("\(window.lowerBound)–\(window.upperBound) Min.")
                    }
                    if let temperature = placement.task.ovenTemperature {
                        Text("Ofen \(temperature) °C")
                    }
                }
                .font(Theme.bodyFont(12))
                .foregroundColor(Theme.subtitle)
            }
        }
    }
}
