import BakePlannerCore
import BakePlannerMedia
import SwiftUI

/// The planned steps of every plan, as the iPhone's two tabs in one
/// screen: the project plan (`PlanChartView`) first, or plan by plan as a
/// list in the order they begin, each step with its time, done with
/// "Erledigt"; a whole plan removed after asking. Steps the rhythm queued
/// ahead of time show up two days before they are due, as on the iPhone.
struct PlanTimelineView: View {
    let model: AppModel
    /// The project plan, or the list. The iPhone opens the timeline first.
    @State var showsChart = true
    @State var zoom = ChartZoom.medium
    /// The plan waiting for the user to confirm its removal. Kept apart from
    /// the dialog's visibility: Android closes the dialog before it runs
    /// the chosen button.
    @State var planToDelete: TimelinePlan?
    @State var confirmsDeletion = false
    /// The step being moved. Kept apart from the sheet's visibility, as the
    /// dialogs are.
    @State var stepToShift: StoredScheduledStep?
    @State var shiftsStep = false
    @State var showsShiftError = false
    /// The plan the bake mode shows, nil for all. Kept apart from the
    /// sheet's visibility, as the dialogs are.
    @State var bakeModePlanKey: String?
    @State var showsBakeMode = false
    /// The step whose component's ingredients are shown. Kept apart from
    /// the sheet's visibility, as the dialogs are.
    @State var ingredientStep: StoredScheduledStep?
    @State var showsIngredients = false
    /// The step whose details are shown. Kept apart from the sheet's
    /// visibility, as the dialogs are.
    @State var detailStep: StoredScheduledStep?
    @State var showsDetail = false
    @State var confirmsDeleteAll = false
    /// The recipe to plan again after it was changed ("Neu planen"). Kept
    /// apart from the sheet's visibility, as the dialogs are.
    @State var replanRecipe: StoredRecipe?
    @State var replans = false
    /// Refreshed every minute, so the "Als Nächstes" card moves on with time.
    @State var now = Date()
    /// Whether Android lets the reminders come on time; read again whenever
    /// the app comes back (from Android's settings, say).
    @State var reliability = ReminderReliability.onTime
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.scenePhase) var scenePhase

    /// One plan: the steps of one planning run.
    struct TimelinePlan: Identifiable {
        let id: String
        let recipeName: String
        let steps: [StoredScheduledStep]
    }

    /// Which plan a step belongs to. Steps planned before plans had an id
    /// belong together by recipe.
    static func planKey(of step: StoredScheduledStep) -> String {
        step.data.planID?.uuidString ?? "recipe:" + step.data.recipeName
    }

    private var plans: [TimelinePlan] {
        let visible = model.scheduledSteps.filter { $0.data.isVisible() }
        var order: [String] = []
        var grouped: [String: [StoredScheduledStep]] = [:]
        for step in visible {
            let key = Self.planKey(of: step)
            if grouped[key] == nil { order.append(key) }
            grouped[key, default: []].append(step)
        }
        return order.compactMap { key in
            guard let steps = grouped[key], let first = steps.first else { return nil }
            return TimelinePlan(id: key, recipeName: first.data.recipeName, steps: steps)
        }
    }

    /// The visible steps as the package's lanes, one per plan.
    private var lanes: [PlanTimelineLane] {
        PlanTimelineLane.lanes(from: model.scheduledSteps.filter { $0.data.isVisible() }.map { step in
            PlanTimelineEntry(id: step.key, recipeName: step.data.recipeName, planID: step.data.planID,
                              instruction: step.data.instruction, step: step.data.step,
                              date: step.data.date, duration: step.data.duration)
        })
    }

    private func step(withKey key: String) -> StoredScheduledStep? {
        model.scheduledSteps.first { $0.key == key }
    }

    /// The own recipes whose plan no longer matches them — a step edited or
    /// removed after planning (PlanChangeCheck, the iPhone's rule).
    private var changedRecipes: [StoredRecipe] {
        let visible = model.scheduledSteps.filter { $0.data.isVisible() }
        var seen = Set<String>()
        return visible.compactMap { step -> StoredRecipe? in
            guard let recipe = model.ownRecipe(of: step.data), seen.insert(recipe.id).inserted else { return nil }
            let planned = visible.filter { model.step($0.data, belongsTo: recipe) }
                .map { PlanChangeCheck.PlannedStep(step: $0.data.step, instruction: $0.data.instruction,
                                                   duration: $0.data.duration) }
            return PlanChangeCheck.recipeChanged(instructions: recipe.content.instructions, plannedSteps: planned)
                ? recipe : nil
        }
    }

    /// "… wurde seit der Planung geändert" with "Neu planen", as on the
    /// iPhone: the plan is a snapshot, this makes that visible before the
    /// bake instead of during it.
    private func refreshReliability() {
        reliability = ReminderReliability.of(exactAllowed: ExactReminders.areExact,
                                             backgroundRestricted: AndroidDevice.isBackgroundRestricted)
    }

    /// Reminders that Android may hold back – a tester's 20:00 came at
    /// 22:43 without "Alarme & Erinnerungen" on a Samsung phone – with the
    /// way to the setting that fixes it.
    private var reminderBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(AppFont.title3)
                .foregroundStyle(Color.orange)
            VStack(alignment: .leading, spacing: 6) {
                if reliability == .heldBack {
                    Text("Android hält BakePlanner im Hintergrund an. Erinnerungen kommen dann erst, wenn Du die App öffnest. Stelle unter „Akku“ auf „Nicht eingeschränkt“.")
                        .font(AppFont.footnote)
                    Button {
                        _ = AndroidDevice.openAppSettings()
                    } label: {
                        Label("Akku-Einstellung öffnen", systemImage: "gearshape")
                            .font(AppFont.footnote.weight(.semibold))
                    }
                    .buttonStyle(.borderless)
                } else {
                    Text("Erinnerungen können sich um Stunden verspäten, solange Android sie nicht auf die Minute erlaubt.")
                        .font(AppFont.footnote)
                    Button {
                        _ = ExactReminders.openExactSettings()
                    } label: {
                        Label("Erinnerungen auf die Minute erlauben", systemImage: "bell")
                            .font(AppFont.footnote.weight(.semibold))
                    }
                    .buttonStyle(.borderless)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(Color.white.opacity(colorScheme == .dark ? 0.08 : 0.6), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }

    private func changedBanner(_ recipe: StoredRecipe) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(AppFont.title3)
                .foregroundStyle(Color.orange)
            VStack(alignment: .leading, spacing: 6) {
                Text("„\(recipe.content.name)“ wurde seit der Planung geändert. Der Plan zeigt noch den alten Stand.")
                    .font(AppFont.footnote)
                Button {
                    replanRecipe = model.recipe(id: recipe.id)
                    replans = replanRecipe != nil
                } label: {
                    Label("Neu planen", systemImage: "calendar")
                        .font(AppFont.footnote.weight(.semibold))
                }
                .buttonStyle(.borderless)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(Color.white.opacity(colorScheme == .dark ? 0.08 : 0.6), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 12)
        .padding(.top, 6)
    }

    /// The column header's picture: the recipe's list thumbnail when the
    /// recipe is on the device, else the public recipe's (a plan made from
    /// the database has no copy on the device).
    private func recipeImage(named name: String) -> Data? {
        recipeThumbnail(named: name)
    }

    var body: some View {
        let plans = self.plans
        return ZStack {
            WarmBackdrop()
                .ignoresSafeArea()

            if plans.isEmpty {
                VStack(spacing: 12) {
                    Text("Keine geplanten Schritte")
                        .font(AppFont.title2)
                        .foregroundStyle(Palette.accent(colorScheme))
                    Text("Öffne ein Rezept und tippe auf „Planen“.")
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                VStack(spacing: 0) {
                    Picker("Darstellung", selection: $showsChart) {
                        Text("Timeline").tag(true)
                        Text("Liste").tag(false)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 12)
                    .padding(.top, 4)
                    if reliability.showsHint(hasUpcomingReminders: model.scheduledSteps.contains { $0.data.date > now }) {
                        reminderBanner
                    }
                    ForEach(changedRecipes, id: \.id) { recipe in
                        changedBanner(recipe)
                    }
                    if showsChart {
                        let lanes = self.lanes
                        ChartControls(zoom: $zoom)
                        PlanChartView(lanes: lanes,
                                      scale: ChartMetrics.scale(for: lanes, pointsPerMinute: zoom.pointsPerMinute),
                                      now: now,
                                      recipeImage: recipeImage(named:),
                                      onTap: { key in
                                          detailStep = step(withKey: key)
                                          showsDetail = detailStep != nil
                                      },
                                      onDone: { key in
                                          if let step = step(withKey: key) { model.markDone(step) }
                                      },
                                      onShift: { key in
                                          stepToShift = step(withKey: key)
                                          shiftsStep = stepToShift != nil
                                      })
                    } else {
                        stepList(plans)
                    }
                }
            }
        }
        .navigationTitle("Nächste Schritte")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { refreshReliability() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshReliability() }
        }
        .toolbar {
            toolbarItems(plansEmpty: plans.isEmpty)
        }
        .appSheet(isPresented: $showsDetail) {
            if let step = detailStep {
                NavigationStack {
                    StepDetailSheet(step: step, component: component(of: step), onShift: {
                        // The shift sheet opens once this one has gone.
                        stepToShift = step
                        Task {
                            try? await Task.sleep(for: .milliseconds(400))
                            shiftsStep = true
                        }
                    }, onDone: {
                        model.markDone(step)
                    })
                }
            }
        }
        .appSheet(isPresented: $replans) {
            if let replanRecipe {
                NavigationStack {
                    PlanView(model: model, recipe: replanRecipe, scale: 1)
                }
            }
        }
        .appSheet(isPresented: $showsIngredients) {
            if let step = ingredientStep, let component = component(of: step) {
                NavigationStack {
                    StepIngredientsSheet(step: step, component: component)
                }
            }
        }
        .alert("Alle löschen", isPresented: $confirmsDeleteAll) {
            Button("Löschen", role: .destructive) {
                // Every step of every plan, those not shown yet included.
                model.deletePlan(model.scheduledSteps)
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Alle Pläne und ihre Erinnerungen werden entfernt.")
        }
        .task {
            // Once a minute, so the card and the red times move with the clock.
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                now = Date()
            }
        }
        .appSheet(isPresented: $showsBakeMode) {
            NavigationStack {
                BakeModeView(model: model, planKey: bakeModePlanKey)
            }
        }
        .task {
            model.loadScheduledSteps()
        }
        .appSheet(isPresented: $shiftsStep) {
            if let step = stepToShift {
                NavigationStack {
                    StepShiftSheet(step: step) { minutes, includeFollowing in
                        Task {
                            if await model.shift(step, byMinutes: minutes, includeFollowing: includeFollowing) == .dateInPast {
                                showsShiftError = true
                            }
                        }
                    }
                }
            }
        }
        .alert("Verschieben nicht möglich", isPresented: $showsShiftError) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text("Der verschobene Zeitpunkt muss in der Zukunft liegen.")
        }
        .alert("Bist Du sicher?", isPresented: $confirmsDeletion) {
            Button("Löschen", role: .destructive) {
                if let plan = planToDelete {
                    // Every step of the plan, those not shown yet included.
                    model.deletePlan(model.scheduledSteps.filter { Self.planKey(of: $0) == plan.id })
                }
                planToDelete = nil
            }
            Button("Abbrechen", role: .cancel) {
                planToDelete = nil
            }
        } message: {
            if let plan = planToDelete {
                Text(verbatim: plan.recipeName)
            }
        }
    }

    /// The steps plan by plan, as before the chart came.
    private func stepList(_ plans: [TimelinePlan]) -> some View {
                List {
                    // The one step that matters right now, as the iPhone's
                    // "Als Nächstes" bar in the main menu.
                    if let current = currentStep {
                        Section {
                            NextStepCard(step: current, now: now)
                        }
                    }
                    ForEach(plans) { plan in
                        Section {
                            ForEach(plan.steps, id: \.key) { step in
                                stepRow(step)
                            }
                            Button {
                                bakeModePlanKey = plan.id
                                showsBakeMode = true
                            } label: {
                                Label("Backmodus starten", systemImage: "play.fill")
                            }
                            Button("Geplante Schritte löschen", role: .destructive) {
                                planToDelete = plan
                                confirmsDeletion = true
                            }
                        } header: {
                            Text(verbatim: plan.recipeName)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
    }

    /// One step as the iPhone's card: the recipe's picture, its name with
    /// the three round actions (done, ingredients, shift), the time in a
    /// capsule with date and duration, and the instruction. A tap on the
    /// text opens the step's details.
    private func stepRow(_ step: StoredScheduledStep) -> some View {
        HStack(alignment: .top, spacing: 12) {
            RowThumbnail(data: recipeThumbnail(of: step.data), edge: 52)
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    Text(verbatim: step.data.recipeName)
                        .font(AppFont.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    actionButton("checkmark.circle", label: "Schritt als erledigt markieren") {
                        model.markDone(step)
                    }
                    if component(of: step) != nil {
                        actionButton("info.circle", label: "Zutaten der Komponente anzeigen") {
                            ingredientStep = step
                            showsIngredients = true
                        }
                    }
                    actionButton("calendar", label: "Schritt zeitlich verschieben") {
                        stepToShift = step
                        shiftsStep = true
                    }
                }
                HStack(spacing: 6) {
                    Text(verbatim: PlanText.time(step.data.date))
                        .font(AppFont.subheadline.weight(.semibold))
                        .foregroundStyle(step.data.date < now ? Color.red : Palette.accent(colorScheme))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Palette.accent(colorScheme).opacity(0.12), in: Capsule())
                    Text(verbatim: PlanText.day(step.data.date))
                        .font(AppFont.subheadline)
                        .foregroundStyle(.secondary)
                    if step.data.duration > 0 {
                        Text(verbatim: Rational.displayHoursMinutes(step.data.duration))
                            .font(AppFont.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                Button {
                    detailStep = step
                    showsDetail = true
                } label: {
                    Text(verbatim: step.data.instruction)
                        .font(AppFont.body.weight(.medium))
                        .foregroundStyle(Color.primary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }

    /// A round action on the card, as the iPhone has them.
    private func actionButton(_ systemImage: String, label: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(AppFont.subheadline.weight(.semibold))
                .foregroundStyle(Palette.accent(colorScheme))
                .frame(width: 32, height: 32)
                .background(Palette.accent(colorScheme).opacity(0.12), in: Circle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(Text(label))
    }

    /// The recipe's list thumbnail for a card: the recipe on the device,
    /// else the public recipe of that name.
    private func recipeThumbnail(named name: String) -> Data? {
        // Read so a picture that arrived redraws the timeline.
        _ = model.thumbnailsLoaded
        if let recipe = model.recipes.first(where: { $0.content.name == name }) {
            return model.thumbnail(forRecipe: recipe.id)
        }
        return publicThumbnail(named: name)
    }

    /// A step's thumbnail: its own recipe's (PlanTimelineView's rule in
    /// AppModel.ownRecipe), else the public recipe of its name.
    private func recipeThumbnail(of step: ScheduledStepData) -> Data? {
        _ = model.thumbnailsLoaded
        if let recipe = model.ownRecipe(of: step) {
            return model.thumbnail(forRecipe: recipe.id)
        }
        return publicThumbnail(named: step.recipeName)
    }

    private func publicThumbnail(named name: String) -> Data? {
        // Read so a picture that arrived redraws the timeline.
        _ = model.thumbnailsLoaded
        if let shared = model.visiblePublicRecipes.first(where: { $0.name == name }) {
            return model.publicThumbnail(of: shared)
        }
        return nil
    }

    @ToolbarContentBuilder private func toolbarItems(plansEmpty: Bool) -> some ToolbarContent {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    bakeModePlanKey = nil
                    showsBakeMode = true
                } label: {
                    Label("Backmodus starten", systemImage: "play.fill")
                }
                .disabled(plansEmpty)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    confirmsDeleteAll = true
                } label: {
                    Label("Alle löschen", systemImage: "trash")
                }
                .disabled(plansEmpty)
            }
    }
}

extension PlanTimelineView {
    /// The step due within the last hour, else the next one ahead — the rule
    /// of the iPhone's card, widget and bake mode (CurrentStepRule).
    var currentStep: StoredScheduledStep? {
        let visible = model.scheduledSteps.filter { $0.data.isVisible(at: now) }
        return CurrentStepRule.currentStep(in: visible, at: now, date: { $0.data.date })?.step
    }

    /// The component a step mixes, when its recipe is known (on the device
    /// or in the database) and the step names one of its components.
    func component(of step: StoredScheduledStep) -> ComponentColumn? {
        guard let recipe = model.plannedRecipeContent(of: step.data),
              let component = BakeModeText.component(of: step.data, in: recipe),
              !component.ingredients.isEmpty else { return nil }
        return component
    }
}

/// "Als Nächstes" or "Jetzt fällig": the step that matters right now, with
/// how far away it is, as the iPhone's NextStepCardView.
struct NextStepCard: View {
    let step: StoredScheduledStep
    let now: Date
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let isDue = step.data.date <= now
        let minutes = max(1, Int((abs(step.data.date.timeIntervalSince(now)) / 60).rounded(.up)))
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(isDue ? "Jetzt fällig" : "Als Nächstes")
                    .font(AppFont.bold(.caption))
                    .textCase(.uppercase)
                Spacer()
                if isDue {
                    Text("seit \(BakeHistoryFacts.durationText(minutes))")
                        .font(AppFont.bold(.caption))
                } else {
                    Text("in \(BakeHistoryFacts.durationText(minutes))")
                        .font(AppFont.bold(.caption))
                }
            }
            .foregroundStyle(Palette.accent(colorScheme))
            Text(verbatim: step.data.instruction)
                .font(AppFont.headline)
            Text(verbatim: step.data.recipeName + " · " + PlanText.dateTime(step.data.date))
                .font(AppFont.caption)
                .foregroundStyle(.secondary)
        }
    }
}

/// A planned step in full: recipe, start, step number, duration and the
/// whole text, the ingredients it mixes, and the two actions of the
/// iPhone's card — the iPhone's ScheduledTaskDetailView.
struct StepDetailSheet: View {
    let step: StoredScheduledStep
    let component: ComponentColumn?
    let onShift: () -> Void
    let onDone: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        Form {
            Section {
                HStack {
                    Text("Rezept")
                    Spacer()
                    Text(verbatim: step.data.recipeName)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
                HStack {
                    Text("Beginn")
                    Spacer()
                    Text(verbatim: PlanText.dateTime(step.data.date))
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Nummer")
                    Spacer()
                    Text(verbatim: Rational.decimalPlace(step.data.step, 10))
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Dauer")
                    Spacer()
                    Text(verbatim: Rational.displayHoursMinutes(step.data.duration))
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Nächster Schritt")
            }
            Section {
                Text(verbatim: step.data.instruction)
            } header: {
                Text("Beschreibung")
            }
            if let component {
                Section {
                    ForEach(Array(BakeModeText.ingredientLines(of: component, scale: step.data.effectiveServingScale).enumerated()),
                            id: \.offset) { _, line in
                        Text(verbatim: line)
                    }
                } header: {
                    Text("Zutaten für „\(component.name)“")
                }
            }
            Section {
                Button("Schritt verschieben") {
                    onShift()
                    dismiss()
                }
                Button("Erledigt") {
                    onDone()
                    dismiss()
                }
            }
        }
        .navigationTitle("Nächster Schritt")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
    }
}

/// The ingredients of the component a planned step mixes, in the amount
/// the plan was made for — the iPhone's sheet behind the "i" on a card.
struct StepIngredientsSheet: View {
    let step: StoredScheduledStep
    let component: ComponentColumn
    @Environment(\.dismiss) var dismiss

    var body: some View {
        List {
            Section {
                Text(verbatim: step.data.instruction)
                    .foregroundStyle(.secondary)
            } header: {
                Text(verbatim: step.data.recipeName)
            }
            Section {
                ForEach(Array(BakeModeText.ingredientLines(of: component, scale: step.data.effectiveServingScale).enumerated()),
                        id: \.offset) { _, line in
                    Text(verbatim: line)
                }
            } header: {
                Text("Zutaten für „\(component.name)“")
            }
        }
        .navigationTitle("Zutaten")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
    }
}

/// Moves one planned step by some minutes, earlier or later, alone or with
/// the later steps of its plan — the iPhone's "Schritt verschieben" sheet,
/// showing the step's time before and after.
struct StepShiftSheet: View {
    let step: StoredScheduledStep
    /// Minutes (negative for earlier) and whether the following steps move too.
    let onApply: (Int, Bool) -> Void
    @State var minutesText = ""
    @State var later = true
    @State var withFollowing = false
    @Environment(\.dismiss) var dismiss

    /// The minutes typed: a whole number above zero, at most a day.
    private var minutes: Int? {
        guard let value = Int(minutesText.trimmingCharacters(in: .whitespaces)), value > 0 else { return nil }
        return min(value, 1_440)
    }

    private var signedMinutes: Int? {
        minutes.map { later ? $0 : -$0 }
    }

    var body: some View {
        Form {
            Section {
                Text(verbatim: step.data.recipeName)
                    .font(AppFont.headline)
                Text(verbatim: step.data.instruction)
                    .foregroundStyle(.secondary)
                HStack {
                    Text("Bisher")
                    Spacer()
                    Text(verbatim: PlanText.dateTime(step.data.date))
                }
                if let signedMinutes {
                    HStack {
                        Text("Neu")
                        Spacer()
                        Text(verbatim: PlanText.dateTime(step.data.date.addingTimeInterval(TimeInterval(signedMinutes * 60))))
                            .bold()
                    }
                }
            }

            Section {
                TextField("Minuten", text: $minutesText)
                Picker("Richtung", selection: $later) {
                    Text("Früher").tag(false)
                    Text("Später").tag(true)
                }
                .pickerStyle(.segmented)
                Picker("Betroffene Schritte", selection: $withFollowing) {
                    Text("Nur dieser Schritt").tag(false)
                    Text("Alle nachfolgenden").tag(true)
                }
                .pickerStyle(.segmented)
                Text(withFollowing
                     ? LocalizedStringKey("Dieser Schritt und alle späteren Schritte desselben Plans werden um dieselbe Zeit verschoben.")
                     : LocalizedStringKey("Nur dieser Schritt wird verschoben; alle anderen Schritte des Plans bleiben, wo sie sind."))
                    .font(AppFont.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text("Zeitverschiebung")
            }
        }
        .navigationTitle("Schritt verschieben")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Übernehmen") {
                    if let signedMinutes {
                        onApply(signedMinutes, withFollowing)
                    }
                    dismiss()
                }
                .disabled(minutes == nil)
            }
        }
    }
}
