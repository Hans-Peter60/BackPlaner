//
//  InstructionsFBView.swift
//  PetersBackPlaner
//
//  Created by Hans-Peter Müller on 24.11.21.
//

import BakePlannerCore
import SwiftUI
import CoreData

struct InstructionsFBView: View {
    
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var modelFB:      RecipeFBModel
    @EnvironmentObject var model:        RecipeModel
    
    /// Shown as a sheet over the recipe's page (PublicRecipePageView): the
    /// date and mode, the plan's findings, the steps with their start times,
    /// and "Erinnerungen setzen". Picture and ingredients are on the page.
    var recipeFB: RecipeFB
    var languageCode = ""
    
    @State private var dateTime = GlobalVariables.dateTimePicker
    // 0 = "Starten ab", 1 = "Fertig bis"; the UI tests may ask for the latter.
    @State private var dateTimeStartSelection     = UITestSupport.plansToFinish ? 1 : 0
    /// The oven this plan is made for, the settings' oven to begin with;
    /// empty without profiles.
    @State private var ovenProfileID = OvenProfiles.selected?.id.uuidString ?? ""
    /// Whether this bake runs with the fan on.
    @State private var usesConvection = false
    /// Appointments that fall on the plan's hands-on moments, read from
    /// the calendar when the setting is on; hints beside the plan's own.
    @State private var calendarIssues: [BakePlanIssue] = []
    private var ovenProfiles: [OvenProfile] { OvenProfiles.stored }
    private var chosenOven: OvenProfile? { OvenProfiles.selected(from: ovenProfiles, selectedID: ovenProfileID) }
    /// Owned by PublicRecipePageView and chosen on the page, so the plan's
    /// reminders carry the amounts shown there.
    @Binding var         selectedServingSize: Int
    /// A target dough weight in grams; overrides the serving-size factor.
    @Binding var         targetWeight: Int?
    @State private var showingNotificationMessage = false
    @State private var changeDurationsFlag        = false
    @State private var showingAlert               = false
    // Summary shown after reminders are scheduled, so the action is no longer opaque.
    @State private var reminderCount              = 0
    @State private var reminderOvenOnText         = ""
    @State private var reminderOvenTemperature    = ""
    @State private var reminderFinishText         = ""

    /// 1.0 is the recipe as stored.
    private var servingScale: Double {
        ServingScale.factor(servingSize: selectedServingSize, targetWeight: targetWeight, baseWeight: recipeFB.totalWeight)
    }
    // Findings of the bake-plan check (day window, overlapping bakes, bake pause).
    @State private var planIssues                 = [BakePlanIssue]()
    // Dates at which no step falls into the night (BakePlanAdvisor).
    @State private var planHasNightSteps          = false
    @State private var nightFreeDates             = [NightFreeDate]()
    @State private var planHasOvenConflict = false
    @State private var ovenFreeDates = [PlanDateSuggestion]()
    // How the plan fits by stretching or shortening steps with a time window.
    @State private var windowSuggestion: PlanWindowSuggestion?
    @State private var showingPlanError           = false
    @State private var planErrorMessage           = ""
    @State private var pendingReplaceExisting     = false
    @State private var reminderHintText           = ""
    /// Asks whether a new plan replaces the recipe's existing one or joins it.
    @State private var showingPlanChoice = false
    /// Why the bake-history entry of the plan could not be written.
    @State private var saveErrorMessage: String?

    /// Whether the recipe already has planned steps.
    private var hasExistingPlan: Bool {
        BakePlanScheduler.hasPlan(recipeName: recipeFB.name, in: viewContext)
    }

    /// The two halves of the step table's header row; see the ViewThatFits
    /// in body for how they are arranged.
    private var instructionsHeader: some View {
        Text("Verarbeitungsschritte")
            .font(Theme.brandFont(16))
            .foregroundColor(Theme.title)
            .padding([.bottom, .top], 5)
    }

    private var processingTimeText: some View {
        Text("Bearbeitungsdauer: \(Rational.displayHoursMinutes(recipeFB.prepTime))")
            .font(Theme.bodyFont(16))
            .padding([.trailing], 5)
    }

    var startDates = [Double:Date]()

    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "date", ascending: false)])
    private var shoppingCarts: FetchedResults<ShoppingCart>
    
    @State private var oldName       = ""
    @State private var ingredientsFB = [IngredientFB]()
    @State private var index         = -1

    @State private var durations: [String] = []
    /// Today's room temperature for the proofing steps ("Gare heute").
    @State private var proofTemperature = 22
    /// Temperatures set for single proofing phases in "Gare heute".
    @State private var proofPhaseTemperatures: [ProofTiming.Phase: Int] = [:]
    /// The durations the proof estimate starts from: the recipe's, or as
    /// last typed under "Dauer übernehmen". An adjustment for today changes
    /// the copy planned here only, as every duration change of a public
    /// recipe does. Empty until the first adjustment.
    @State private var referenceDurations: [Int] = []

    // Narrow the step ("S."), duration and start columns so the description column stays as wide as possible.
    var gridItemLayoutInstructions = [GridItem(scaledColumnSize(40), alignment: .topLeading), GridItem(.flexible(minimum: 100), alignment: .topLeading), GridItem(scaledColumnSize(60), alignment: .topTrailing), GridItem(scaledColumnSize(90), alignment: .topTrailing)]

    let dateRange: ClosedRange<Date> = GlobalVariables.planningDateRange()
    
    var manager:LocalNotificationManager = LocalNotificationManager()

    /// The minutes typed into the duration field of step `index`. The list
    /// grows with the first entry into a field instead of having a fixed
    /// length: at 24 (own recipes) and 34 (public ones) entries, longer
    /// recipes lost their duration fields, and the public screen hid every
    /// step after the 34th.
    private func durationBinding(_ index: Int) -> Binding<String> {
        Binding(
            get: { index < durations.count ? durations[index] : "" },
            set: { value in
                if durations.count <= index {
                    durations.append(contentsOf: Array(repeating: "", count: index - durations.count + 1))
                }
                durations[index] = value
            }
        )
    }

    var body: some View {
        
        GeometryReader { fullView in
            ScrollViewReader { scrollProxy in
            ScrollView(.vertical, showsIndicators: false) {

                VStack (alignment: .leading) {

                    // The amount the plan is made for, chosen on the recipe's page.
                    Text("Gewicht: \(Plausible.roundedInt(recipeFB.totalWeight * servingScale), format: .number) g")
                        .font(Theme.bodyFont(15))
                        .foregroundColor(Theme.subtitle)

                    // MARK: Selections
                    InstructionSchedulingControlsView(
                        changeDurations: $changeDurationsFlag,
                        startSelection: $dateTimeStartSelection,
                        dateTime: $dateTime,
                        dateRange: dateRange,
                        onDateTapped: showNotificationMessage,
                        onDateChanged: setGlobalDateTime,
                        ovenProfiles: ovenProfiles,
                        ovenProfileID: $ovenProfileID,
                        usesConvection: $usesConvection
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                    .id(Self.planControlsAnchor)
                    .onChange(of: dateTimeStartSelection) { _, _ in
                        refreshPlanIssues()
                    }
                    .onChange(of: ovenProfileID) { _, _ in
                        refreshPlanIssues()
                    }
                    .onChange(of: usesConvection) { _, _ in
                        refreshPlanIssues()
                    }

                    BakePlanIssuesView(issues: planIssues + calendarIssues,
                                       hasNightSteps: planHasNightSteps,
                                       suggestions: nightFreeDates,
                                       hasOvenConflict: planHasOvenConflict,
                                       ovenSuggestions: ovenFreeDates,
                                       anchor: PlanAnchor(selection: dateTimeStartSelection),
                                       onApply: { dateTime = $0 },
                                       windowSuggestion: windowSuggestion,
                                       onApplyDurations: { durations in
                                           setPlanDurations { durations[$0] ?? recipeFB.instructions[$0].duration }
                                       })

                    // MARK: Proof today — the fermentation steps at today's temperature
                    if !proofAdjustments.isEmpty {
                        ProofTodayCardView(temperature: $proofTemperature,
                                           phaseTemperatures: $proofPhaseTemperatures,
                                           adjustments: proofAdjustments,
                                           isApplied: isProofApplied,
                                           isAdjusted: proofIsAdjusted,
                                           recipeDurations: [],
                                           onApplyToday: applyProofToday,
                                           onReset: resetProof,
                                           onApplyHistory: { })
                    }

                    // MARK: Cold proof today — fridge steps in the baker's fridge
                    if !coldSteps.isEmpty {
                        ColdProofTodayCardView(steps: coldSteps,
                                               currentMinutes: { recipeFB.instructions[$0].duration },
                                               isAdjusted: proofIsAdjusted,
                                               onApply: applyColdProof,
                                               onReset: proofAdjustments.isEmpty ? resetProof : nil)
                    }

                    // MARK: Instructions
                    VStack(alignment: .leading) {
                        // Side by side only while both fit on one line each; on
                        // an iPhone the header next to "Bearbeitungsdauer: 18h
                        // 56m" used to break both, leaving the colon on a line
                        // of its own.
                        ViewThatFits(in: .horizontal) {
                            HStack {
                                instructionsHeader
                                Spacer()
                                processingTimeText
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                instructionsHeader
                                processingTimeText
                            }
                        }

                        LazyVGrid(columns: gridItemLayoutInstructions, spacing: 6) {
                            Text("Nr.").bold()
                            Text("Beschreibung").bold()
                            // The fixed columns are sized for the German words;
                            // "Duration" shrinks a little instead of breaking mid-word.
                            Text("Dauer").bold()
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)

                            if changeDurationsFlag {

                                Text("Dauer").bold()
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                                
                                ForEach(recipeFB.instructions.indices, id: \.self) { index in

                                    let step = Rational.decimalPlace(recipeFB.instructions[index].step, 10)

                                    Text(step)
                                    Text(recipeFB.instructions[index].instruction)
                                    Text(Rational.displayHoursMinutes(recipeFB.instructions[index].duration))
                                    TextField(String(recipeFB.instructions[index].duration), text: durationBinding(index))
                                        // Minutes, "1:30" or "1h 30" — see DurationInput.
                                        .keyboardType(.numbersAndPunctuation)
                                        .autocorrectionDisabled()
                                        // The placeholder is the current number
                                        // of minutes, which says nothing on its
                                        // own when read aloud.
                                        .accessibilityLabel("Dauer")
                                }
                                .font(Theme.bodyFont(15))
                            }
                            else {

                                Text("Beginn").bold()
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)

                                ForEach(recipeFB.instructions.sorted(by: { $0.step < $1.step })) { i in
                                    
                                    let step = Rational.decimalPlace(i.step, 10)
                                    
                                    Text(step)
                                    Text(i.instruction)
                                    Text(Rational.displayHoursMinutes(i.duration))
                                    
                                    if dateTimeStartSelection == 0 {

                                        let date = manager.setNotification(recipeFB.id ?? "", i.instruction, step, i.startTime ?? 0, dateTime, false)
                                        StackedDateTime(date: date, alignment: .trailing)
                                    }
                                    else {
                                        let date = manager.setNotification(recipeFB.id ?? "", i.instruction, step, (i.startTime ?? 0) - recipeFB.prepTime, dateTime, false)
                                        StackedDateTime(date: date, alignment: .trailing)
                                    }
                                }
                                .font(Theme.bodyFont(15))
                                
                                Group {
                                    Text(verbatim: "99")
                                    Text("Fertig")
                                    Text(verbatim: "")
                                    if dateTimeStartSelection == 0 {
                                        let date = Calendar.current.date(byAdding: .minute, value: recipeFB.prepTime, to: dateTime) ?? dateTime
                                        StackedDateTime(date: date, alignment: .trailing)
                                    }
                                    else {
                                        StackedDateTime(date: dateTime, alignment: .trailing)
                                    }
                                }
                                .font(Theme.bodyFont(15))
                            }
                        }
                        .scrollsSidewaysAtLargeText()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                    
                    // MARK: Reminder setzen
                    HStack {
                        
                        IconActionButton(systemImage: "bell.badge", style: .primary, accessibilityLabel: "Erinnerungen setzen", title: "Erinnerungen setzen", controlSize: .regular) {
                        if hasExistingPlan {
                            showingPlanChoice = true
                        } else {
                            scheduleReminders(replaceExisting: true)
                        }
                    }
                    .accessibilityIdentifier("plan.setReminders")
                    .padding()
                    .confirmationDialog("Für dieses Rezept gibt es schon einen Plan", isPresented: $showingPlanChoice, titleVisibility: .visible) {
                        Button("Bestehenden Plan ersetzen", role: .destructive) {
                            scheduleReminders(replaceExisting: true)
                        }
                        .accessibilityIdentifier("plan.replace")
                        Button("Zusätzlich planen") {
                            scheduleReminders(replaceExisting: false)
                        }
                        Button("Abbrechen", role: .cancel) { }
                    } message: {
                        Text("Du kannst den bestehenden Plan ersetzen oder beide behalten – etwa für zwei Backtage.")
                    }
                        .alert("Erinnerungen wurden gesetzt", isPresented: $showingAlert) {
                            // The plan is set; the planned steps show it.
                            Button("OK", role: .cancel) { dismiss() }
                        } message: {
                            ReminderSummary.text(count: reminderCount, ovenOn: reminderOvenOnText,
                                                 temperature: reminderOvenTemperature,
                                                 finish: reminderFinishText, hints: reminderHintText)
                        }
                        .confirmationDialog("Backzeiten überschneiden sich", isPresented: $showingPlanError, titleVisibility: .visible) {
                            Button("Trotzdem planen") {
                                scheduleReminders(replaceExisting: pendingReplaceExisting, ignoringOverlap: true)
                            }
                            Button("Abbrechen", role: .cancel) { }
                        } message: {
                            Text(planErrorMessage)
                        }

                        if changeDurationsFlag {
                            
                            IconActionButton(systemImage: "checkmark", style: .primary, accessibilityLabel: "Dauer übernehmen", title: "Dauer übernehmen", controlSize: .regular) {
                                
                                for i in 0..<min(recipeFB.instructions.count, durations.count) {

                                    let cleanedDuration = durations[i].trimmingCharacters(in: .whitespacesAndNewlines)
                                    if let minutes = DurationInput.minutes(from: cleanedDuration), minutes > 0 { recipeFB.instructions[i].duration = minutes }
                                }
                                recipeFB.instructions = Rational.calculateStartTimes(
                                    recipeFB.instructions,
                                    dateTime,
                                    dependencies: Rational.ComponentDependency.from(recipeFB.components)
                                )
                                
                                if let lastInstruction = recipeFB.instructions.last {
                                    recipeFB.prepTime = (lastInstruction.startTime ?? 0) + lastInstruction.duration
                                }
                                // Typed durations are what the proof estimate
                                // starts from now.
                                referenceDurations = recipeFB.instructions.map(\.duration)

                                changeDurationsFlag = false
                                refreshPlanIssues()
                            }
                            .padding()
                        }
                    }
                }
                .padding()
                // A vertical ScrollView takes its content's ideal width in the
                // cross axis, so one over-long label used to stretch this whole
                // screen to 615 pt on a 402 pt phone and clip it at both edges.
                // A definite width forces that proposal back down so the labels
                // wrap; `maxWidth` is not enough — it caps the frame and then
                // centres the too-wide content inside it, which is exactly how
                // the content came to hang over both edges. This is what the
                // GeometryReader above is for: it bound `fullView` and used it
                // nowhere.
                .frame(width: fullView.size.width, alignment: .leading)
            }
            .warmBackground()
            .navigationTitle(recipeFB.name)
            .navigationBarTitleDisplayMode(.inline)
            .alert("Speichern fehlgeschlagen", isPresented: Binding(
                get: { saveErrorMessage != nil },
                set: { if !$0 { saveErrorMessage = nil } }
            )) {
                Button("OK", role: .cancel) { saveErrorMessage = nil }
            } message: {
                Text(saveErrorMessage ?? "")
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") {
                        dismiss()
                    }
                    .accessibilityIdentifier("plan.close")
                }
            }
            .onAppear {
                refreshPlanIssues()
                if UITestSupport.scrollsToPlanControls {
                    // Once the schedule has been laid out; without animation,
                    // so the screenshot never catches the page on its way.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        var transaction = Transaction()
                        transaction.disablesAnimations = true
                        withTransaction(transaction) {
                            scrollProxy.scrollTo(Self.planControlsAnchor, anchor: UnitPoint(x: 0.5, y: 0.13))
                        }
                    }
                }
            }
            }
        }
    }

    /// The scroll anchor of the date controls (see `UITestSupport.scrollsToPlanControls`).
    private static let planControlsAnchor = "plan.controls.anchor"

    // MARK: - Backplanung

    /// The plan for the date and mode chosen above. Worked out in BakePlan,
    /// which the baking view of own recipes shares; the generated steps are
    /// worded in the language the recipe is shown in.
    private var bakePlan: BakePlan {
        BakePlan(recipeName: recipeFB.name,
                 steps: recipeFB.instructions.map {
                     PlanStep(instruction: $0.instruction, step: $0.step,
                              startTime: $0.startTime ?? 0, duration: $0.duration,
                              componentName: $0.componentName,
                              durationWindow: DurationWindow.effective(stored: $0.durationWindow,
                                                                       instruction: $0.instruction,
                                                                       duration: $0.duration),
                              oven: $0.oven)
                 },
                 prepTime: recipeFB.prepTime,
                 anchor: PlanAnchor(selection: dateTimeStartSelection),
                 date: dateTime,
                 languageCode: languageCode.isEmpty ? locale.identifier : languageCode,
                 isStarterFeeding: StarterRecipe.isStarterFeeding(recipeFB))
        .using(chosenOven, convection: usesConvection)
    }

    // MARK: Proof today

    /// The recipe's durations the proof estimate starts from.
    private var baseDurations: [Int] {
        referenceDurations.isEmpty ? recipeFB.instructions.map(\.duration) : referenceDurations
    }

    /// The recipe's fermentation steps; none for a starter.
    private var proofSteps: [ProofTiming.Step] {
        guard !StarterRecipe.isStarterFeeding(recipeFB) else { return [] }
        return ProofTiming.steps(instructions: recipeFB.instructions.map(\.instruction), durations: baseDurations,
                                 stepNumbers: recipeFB.instructions.map(\.step))
    }

    /// A public recipe has no bakes to learn from: its durations, scaled.
    private var proofAdjustments: [ProofTiming.Adjustment] {
        ProofTiming.adjustments(steps: proofSteps, history: [], at: Double(proofTemperature),
                                phaseTemperatures: proofPhaseTemperatures.mapValues(Double.init))
    }

    private var proofIsAdjusted: Bool {
        recipeFB.instructions.map(\.duration) != baseDurations
    }

    private func isProofApplied(_ adjustment: ProofTiming.Adjustment) -> Bool {
        adjustment.minutesByIndex.allSatisfy { index, minutes in
            index < recipeFB.instructions.count && recipeFB.instructions[index].duration == minutes
        }
    }

    /// Gives the copy planned here the durations of today's proof.
    private func applyProofToday() {
        let base = baseDurations
        referenceDurations = base
        var byIndex = [Int: Int]()
        for adjustment in proofAdjustments {
            byIndex.merge(adjustment.minutesByIndex) { _, new in new }
        }
        setPlanDurations { index in byIndex[index] ?? (index < base.count ? base[index] : recipeFB.instructions[index].duration) }
    }

    /// The recipe's fridge steps that name their temperature, at the
    /// recipe's own durations.
    private var coldSteps: [ColdProof.Step] {
        guard !StarterRecipe.isStarterFeeding(recipeFB) else { return [] }
        return ColdProof.steps(instructions: recipeFB.instructions.map(\.instruction), durations: baseDurations)
    }

    /// Gives the copy planned here the fridge steps' times in the baker's
    /// fridge, keeping what else was adjusted.
    private func applyColdProof(_ byIndex: [Int: Int]) {
        referenceDurations = baseDurations
        setPlanDurations { index in byIndex[index] ?? recipeFB.instructions[index].duration }
    }

    /// Back to the recipe's durations.
    private func resetProof() {
        let base = baseDurations
        setPlanDurations { index in index < base.count ? base[index] : recipeFB.instructions[index].duration }
    }

    /// New durations for the copy planned here, start times and total
    /// worked out again — what "Dauer übernehmen" does with typed ones.
    private func setPlanDurations(_ minutes: (Int) -> Int) {
        for index in recipeFB.instructions.indices {
            recipeFB.instructions[index].duration = minutes(index)
        }
        recipeFB.instructions = Rational.calculateStartTimes(
            recipeFB.instructions,
            dateTime,
            dependencies: Rational.ComponentDependency.from(recipeFB.components)
        )
        if let lastInstruction = recipeFB.instructions.last {
            recipeFB.prepTime = (lastInstruction.startTime ?? 0) + lastInstruction.duration
        }
        refreshPlanIssues()
    }

    private func refreshPlanIssues() {
        let plan = bakePlan
        planIssues = plan.issues(in: viewContext)
        planHasNightSteps = BakePlanAdvisor.hasNightSteps(plan)
        nightFreeDates = planHasNightSteps ? BakePlanAdvisor.nightFreeDates(for: plan, in: viewContext) : []
        planHasOvenConflict = BakePlanAdvisor.hasOvenConflict(plan, in: viewContext)
        ovenFreeDates = planHasOvenConflict ? BakePlanAdvisor.ovenFreeDates(for: plan, in: viewContext) : []
        windowSuggestion = BakePlanAdvisor.windowSuggestion(
            for: plan, dependencies: Rational.ComponentDependency.from(recipeFB.components), in: viewContext)
        refreshCalendarIssues(for: plan)
    }

    /// The calendar read asynchronously; a result for an older plan is
    /// dropped when the date moved on meanwhile.
    private func refreshCalendarIssues(for plan: BakePlan) {
        guard CalendarConflictCheck.isEnabled else {
            calendarIssues = []
            return
        }
        let date = plan.date
        Task {
            let outcome = await CalendarConflictCheck.check(plan)
            if bakePlan.date == date {
                calendarIssues = CalendarConflictCheck.issues(for: outcome)
            }
        }
    }

    /// Sets the reminders and the planned steps for the date chosen above.
    /// `replaceExisting` drops the recipe's earlier plans first; otherwise
    /// the new plan stands beside them — Saturday's and Sunday's loaf.
    private func scheduleReminders(replaceExisting: Bool, ignoringOverlap: Bool = false) {
        // Check the plan before anything changes: overlapping bakes are an
        // error and stop the scheduling (and leave an existing plan alone);
        // the remaining findings are hints and travel with the summary. The
        // user can accept the overlap and proceed anyway — several doughs
        // sharing one oven at a low proofing temperature is a valid case.
        let plan = bakePlan
        // Planned in addition, the recipe's earlier plans stay and need an
        // oven too, so they count; a replaced plan does not.
        let issues = replaceExisting ? plan.issues(in: viewContext) : plan.additionalPlanIssues(in: viewContext)
        planIssues = issues

        let planErrors = issues.filter { $0.severity == .error }
        if !planErrors.isEmpty && !ignoringOverlap {
            planErrorMessage = planErrors.map(\.message).joined(separator: "\n\n")
            pendingReplaceExisting = replaceExisting
            showingPlanError = true
            return
        }

        reminderHintText = (issues.filter { $0.severity == .hint } + calendarIssues)
            .map(\.message)
            .joined(separator: "\n\n")

        let planID = UUID()
        let reminderPrefix = recipeFB.id ?? ""
        if replaceExisting {
            BakePlanScheduler.removePlans(recipeName: recipeFB.name, reminderPrefix: reminderPrefix,
                                          keeping: planID, in: viewContext)
        }

        showingNotificationMessage = true

        // A step that mixes a component carries that component's
        // ingredients in its reminder, in the serving size chosen above.
        let instructions = recipeFB.instructions
        let scheduler = BakePlanScheduler(plan: plan,
                                          reminderID: "\(reminderPrefix)-\(planID.uuidString)",
                                          manager: manager)
        let result = scheduler.scheduleReminders { index in
            let instruction = instructions[index]
            return ScheduledStepComponent.column(for: recipeFB,
                                                 instruction: instruction,
                                                 instructionText: instruction.instruction)
                .flatMap { ScheduledStepComponent.ingredientsText(for: $0, scale: servingScale) }
        }
        scheduler.writeScheduledSteps(planID: planID, servingScale: servingScale, in: viewContext)

        recipeFB.bakeHistoryFlag = true

        // The reminders themselves are already set; this writes the
        // bake-history entry that belongs to them, to the own copy of the
        // recipe. Confirm only if that actually worked.
        do {
            try model.recordPlannedBake(of: recipeFB, on: plan.baseDate, context: viewContext)

            // A human-readable summary of what was scheduled.
            let timeFormatter  = TimeCalculation()
            reminderCount      = result.reminderCount
            reminderOvenOnText = result.ovenOnDate.map { timeFormatter.calculateTime(t: $0) } ?? ""
            reminderOvenTemperature = result.ovenTemperature ?? ""
            reminderFinishText = timeFormatter.calculateTime(t: result.finishDate)
            showingAlert       = true
        } catch {
            saveErrorMessage = error.localizedDescription
        }

        showingNotificationMessage = false
    }

    func showNotificationMessage() {
        showingNotificationMessage = true
    }
    
    func setGlobalDateTime(_ date: Date) {
        GlobalVariables.dateTimePicker = date
        refreshPlanIssues()
    }
}
