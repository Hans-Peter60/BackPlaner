//
//  BakingDayPlannerView.swift
//  BackPlaner
//
//  "Backtag planen" from the recipe list's "Mehr" menu: pick the breads,
//  say when the last one is to be finished and how many ovens there are,
//  and the optimizer (BakingDayOptimizer in the package) lays the start
//  times so that the ovens and the pause between bakes fit. "Alle planen"
//  puts every plan into effect the way "Jetzt planen" does for one.
//

import BakePlannerCore
import CoreData
import SwiftUI

struct BakingDayPlannerView: View {

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "name", ascending: true)])
    private var recipes: FetchedResults<Recipe>
    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "name", ascending: true)])
    private var pantryItems: FetchedResults<PantryItem>
    @FetchRequest(sortDescriptors: [])
    private var pantryReservations: FetchedResults<PantryReservation>
    /// What the chosen breads need beyond the available pantry.
    @State private var shortfalls: [PantryNeed] = []

    // The App Store screenshots preset the finish (-UITestingPlanFinish);
    // the switch is nil in the shipped app.
    @State private var finishBy: Date = UITestSupport.bakingDayFinish() ?? BakingDayPlannerView.defaultFinish()
    @State private var ovenCount = AppSettings.storedOvenCount
    /// The oven profile of each placed bread (by placement id), as the
    /// optimizer assigned them and as the baker changes them; empty
    /// without profiles.
    @State private var ovenChoices: [String: String] = [:]
    /// Whether each placed bread bakes with the fan on, preset from the
    /// recipe's last choice.
    @State private var convectionChoices: [String: Bool] = [:]
    private var ovenProfiles: [OvenProfile] { OvenProfiles.stored }
    @State private var selection: Set<NSManagedObjectID> = []
    @State private var searchText = ""
    @State private var schedule: BakingDaySchedule?
    /// Calendar appointments per placed bread (by placement id), read
    /// after the schedule when the calendar check is on.
    @State private var calendarNotes: [String: [String]] = [:]
    /// The breads that had a plan when the day was worked out; noted then,
    /// not read live, or the rows would flip while "Alle planen" runs.
    /// The chosen recipes, by their placement id, that have a plan already.
    @State private var alreadyPlanned: Set<String> = []
    @State private var plannedCount: Int?

    private let timeText = TimeCalculation()
    private let dateText = DateFormat()

    /// Tomorrow at noon: a baking day usually ends with lunch.
    private static func defaultFinish(now: Date = Date()) -> Date {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now)) ?? now
        return Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }

    /// Starters are fed, not baked; they have no place on a baking day.
    private var breads: [Recipe] {
        recipes.filter { !StarterRecipe.isStarterFeeding($0) && !$0.instructionsArray.isEmpty }
    }

    private var shownBreads: [Recipe] {
        let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !search.isEmpty else { return breads }
        return breads.filter { $0.name.localizedCaseInsensitiveContains(search) }
    }

    private var selectedRecipes: [Recipe] {
        breads.filter { selection.contains($0.objectID) }
    }

    var body: some View {
        Form {
            Section {
                DatePicker("Fertig bis", selection: $finishBy, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    .accessibilityIdentifier("bakingDay.finish")
                Stepper(value: $ovenCount, in: 1...6) {
                    Text("Backöfen: \(ovenCount)")
                }
                .accessibilityIdentifier("bakingDay.ovens")
            } footer: {
                Text("Das Brot mit dem längsten Backen ist zur Wunschzeit fertig, die anderen davor – so, dass die Öfen reichen, die Backpause von \(AppSettings.storedBakePause) Minuten gewahrt bleibt und nie zwei Teige zugleich geknetet oder geformt werden.")
            }

            Section {
                TextField("Rezept suchen", text: $searchText)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .accessibilityIdentifier("bakingDay.search")
                ForEach(shownBreads, id: \.objectID) { recipe in
                    Button {
                        if selection.contains(recipe.objectID) {
                            selection.remove(recipe.objectID)
                        } else {
                            selection.insert(recipe.objectID)
                        }
                        schedule = nil
                    } label: {
                        HStack {
                            Image(systemName: selection.contains(recipe.objectID) ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(selection.contains(recipe.objectID) ? Theme.accentText : Theme.subtitle)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(recipe.name)
                                    .font(Theme.bodyFont(15))
                                    .foregroundColor(Theme.cardTitle)
                                Text(Rational.displayHoursMinutes(RecurringBakePlanner.planDuration(of: recipe)))
                                    .font(Theme.bodyFont(12))
                                    .foregroundColor(Theme.subtitle)
                            }
                            Spacer()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selection.contains(recipe.objectID) ? [.isButton, .isSelected] : [.isButton])
                    .accessibilityIdentifier("bakingDay.recipe")
                }
            } header: {
                if selection.isEmpty {
                    Text("Rezepte")
                } else {
                    Text("Rezepte – \(selection.count) ausgewählt")
                }
            } footer: {
                if selection.isEmpty {
                    Text("Wähle mindestens ein Rezept.")
                }
            }

            Section {
                Button {
                    compute()
                } label: {
                    Label("Backtag berechnen", systemImage: "wand.and.stars")
                }
                .disabled(selection.isEmpty)
                .accessibilityIdentifier("bakingDay.compute")
            }

            if let schedule {
                if !shortfalls.isEmpty {
                    Section {
                        ForEach(shortfalls, id: \.name) { need in
                            let amount = PantryMatcher.baseText(need.missingBase, counted: need.isCounted, locale: AppSettings.locale)
                            Label {
                                Text("Es fehlen \(amount) \(need.name)")
                            } icon: {
                                Image(systemName: "minus.circle")
                            }
                            .font(Theme.bodyFont(13))
                            .foregroundColor(Theme.warning)
                        }
                    } header: {
                        Label("Vorrat reicht nicht für alle Brote", systemImage: "shippingbox")
                    } footer: {
                        Text("Gerechnet über alle gewählten Brote gegen den verfügbaren Vorrat, Reservierungen anderer Pläne schon abgezogen. Planen geht trotzdem – die Einkaufsliste eines Rezepts mit „Vorrat abziehen“ holt das Fehlende.")
                    }
                }
                Section("Backtag") {
                    ForEach(schedule.placements) { placement in
                        placementRow(placement)
                    }
                    if !schedule.unplaced.isEmpty {
                        Label {
                            Text("Ohne Zeitangaben: \(schedule.unplaced.map(\.recipe.name).joined(separator: ", "))")
                        } icon: {
                            Image(systemName: "exclamationmark.circle")
                        }
                        .font(Theme.bodyFont(13))
                        .foregroundColor(Theme.warning)
                    }
                }
                Section {
                    Button {
                        planAll(schedule)
                    } label: {
                        Label("Alle planen", systemImage: "calendar.badge.plus")
                    }
                    .disabled(schedule.placements.isEmpty || schedule.placements.contains { $0.startsInThePast(now: Date()) })
                    .accessibilityIdentifier("bakingDay.planAll")
                } footer: {
                    Text("Legt für jedes Brot die Schritte und Erinnerungen an, wie „Jetzt planen“ auf der Rezeptseite. Ein Brot, das schon einen Plan hat, bekommt den neuen an dessen Stelle.")
                }
            }
        }
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .warmBackground()
        .navigationTitle("Backtag planen")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: finishBy) { _, _ in schedule = nil }
        .onChange(of: ovenCount) { _, _ in schedule = nil }
        .alert("Backtag geplant", isPresented: Binding(
            get: { plannedCount != nil },
            set: { if !$0 { plannedCount = nil } }
        )) {
            Button("OK", role: .cancel) { dismiss() }
        } message: {
            Text("\(plannedCount ?? 0) Brote geplant. Die Schritte stehen unter „Nächste Schritte“, die Erinnerungen sind gesetzt.")
        }
    }

    /// One bread of the baking day: when it starts and finishes, its oven
    /// phase, and what to watch.
    @ViewBuilder private func placementRow(_ placement: BakingDayPlacement) -> some View {
        let now = Date()
        VStack(alignment: .leading, spacing: 3) {
            Text(placement.recipeName)
                .font(Theme.brandFont(15))
                .foregroundColor(Theme.cardTitle)
            // The finish carries its date when it is not the chosen day.
            if Calendar.current.isDate(placement.finish, inSameDayAs: finishBy) {
                Text("Start \(dateText.calculateDate(dT: placement.start)), \(timeText.calculateTime(t: placement.start)) · Fertig \(timeText.calculateTime(t: placement.finish))")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
            } else {
                Text("Start \(dateText.calculateDate(dT: placement.start)), \(timeText.calculateTime(t: placement.start)) · Fertig \(dateText.calculateDate(dT: placement.finish)), \(timeText.calculateTime(t: placement.finish))")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
            }
            // Which oven: a menu with two or more profiles, the name alone with one.
            if placement.bakeWindow != nil, let chosen = chosenOven(for: placement) {
                HStack(spacing: 12) {
                    if ovenProfiles.count > 1 {
                        OvenChoiceMenu(profiles: ovenProfiles, selection: Binding(
                            get: { chosen.id.uuidString },
                            set: { ovenChoices[placement.id] = $0 }
                        ))
                    } else {
                        Label(chosen.name, systemImage: "oven")
                            .foregroundColor(Theme.subtitle)
                    }
                    Toggle(isOn: Binding(
                        get: { convectionChoices[placement.id] ?? false },
                        set: { convectionChoices[placement.id] = $0 }
                    )) {
                        Label("Umluft", systemImage: "fan")
                    }
                    .controlSize(.mini)
                    .fixedSize()
                }
                .font(Theme.bodyFont(13))
            }
            if let window = placement.bakeWindow {
                Label {
                    Text("Ofen \(timeText.calculateTime(t: window.start)) bis \(timeText.calculateTime(t: window.end))")
                } icon: {
                    Image(systemName: "oven")
                }
                .font(Theme.bodyFont(13))
                .foregroundColor(Theme.subtitle)
            }
            if placement.hasNightSteps {
                Label("Schritte in der Nacht", systemImage: "moon.zzz")
                    .font(Theme.bodyFont(12))
                    .foregroundColor(Theme.warning)
            }
            if placement.overlapsWork {
                Label("Handarbeit fällt mit einem anderen Brot zusammen", systemImage: "hands.sparkles")
                    .font(Theme.bodyFont(12))
                    .foregroundColor(Theme.warning)
            }
            ForEach(calendarNotes[placement.id] ?? [], id: \.self) { note in
                Label(String(localized: "Kalender: \(note)"), systemImage: "calendar.badge.exclamationmark")
                    .font(Theme.bodyFont(12))
                    .foregroundColor(Theme.warning)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if placement.conflictsWithOvens {
                Label("Kein Ofen frei – überschneidet sich mit einem anderen Backen", systemImage: "exclamationmark.triangle")
                    .font(Theme.bodyFont(12))
                    .foregroundColor(Theme.danger)
            }
            if placement.startsInThePast(now: now) {
                Label("Müsste schon laufen – Wunschzeit später wählen", systemImage: "clock.badge.exclamationmark")
                    .font(Theme.bodyFont(12))
                    .foregroundColor(Theme.danger)
            }
            if alreadyPlanned.contains(placement.id) {
                Label("Hat schon einen Plan – wird ersetzt", systemImage: "arrow.triangle.2.circlepath")
                    .font(Theme.bodyFont(12))
                    .foregroundColor(Theme.subtitle)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("bakingDay.placement")
    }

    private func compute() {
        let chosen = selectedRecipes
        // The plans of the chosen breads are replaced, so their bakes do not
        // block the ovens; everything else scheduled does. Theirs by the
        // recipe, not by its name (another recipe may share it).
        let store = CoreDataScheduledStepStore(context: viewContext)
        let replacedKeys = Set(chosen.flatMap { store.steps(of: $0) }.map(\.key))
        let replacedPlans = Set(chosen.flatMap { store.steps(of: $0) }.compactMap(\.data.planID))
        let kept = store.allSteps().filter { !replacedKeys.contains($0.key) }.map(\.data)
        let existing = BakePlanValidator.scheduledBakeWindows(from: InMemoryScheduledStepStore(kept))
        // The hands-on steps of plans that stay: kneading two doughs at once
        // is no plan.
        let now = Date()
        let busy = kept
            .filter { $0.date >= now }
            .compactMap { BakingDayOptimizer.workInterval(instruction: $0.instruction, duration: $0.duration, date: $0.date) }
        let candidates = chosen.map {
            BakingDayCandidate(id: $0.objectID.uriRepresentation().absoluteString,
                               recipe: RecipeExportData(recipe: $0, includingImage: false))
        }
        let (dayStart, dayEnd) = BakePlanValidator.dayWindow()
        alreadyPlanned = Set(chosen.filter { BakePlanScheduler.hasPendingPlan(of: $0, in: viewContext) }
            .map { $0.objectID.uriRepresentation().absoluteString })
        // The pantry over all chosen breads: the stock less the reservations
        // of the plans that stay (the chosen breads' own plans are replaced).
        if Entitlements.shared.isUnlocked(.pantry) {
            let keptReservations = pantryReservations.compactMap(CoreDataPantryReservationStore.stored)
                .filter { !replacedPlans.contains($0.planID) }
            let available = PantryLedger.available(pantryItems.map(CoreDataPantryStore.stored), reservations: keptReservations)
            let scale = { (recipe: Recipe) in ServingScale.factor(servingSize: AppSettings.storedServingSize, targetWeight: nil, baseWeight: recipe.totalWeight) }
            shortfalls = PantryLedger.shortfalls(for: chosen.map { (RecipeExportData(recipe: $0, includingImage: false), scale($0)) },
                                                  available: available)
        } else {
            shortfalls = []
        }
        let result = BakingDayOptimizer.schedule(candidates, finishBy: finishBy, now: Date(),
                                                 ovenCount: ovenCount, bakePause: AppSettings.storedBakePause,
                                                 dayStart: dayStart, dayEnd: dayEnd, existingWindows: existing,
                                                 existingWork: busy, languageCode: AppSettings.locale.identifier)
        schedule = result
        refreshCalendarNotes(for: result)
        // Each bread gets the profile of the oven the optimizer put it in;
        // more breads than profiles fall back to the first.
        let profiles = ovenProfiles
        ovenChoices = [:]
        convectionChoices = [:]
        for placement in result.placements {
            if let recipe = selectedRecipes.first(where: { $0.objectID.uriRepresentation().absoluteString == placement.id }) {
                convectionChoices[placement.id] = recipe.usesConvection
            }
        }
        if !profiles.isEmpty {
            for (id, index) in result.ovenAssignment(ovenCount: ovenCount, bakePause: AppSettings.storedBakePause) {
                ovenChoices[id] = profiles[min(index, profiles.count - 1)].id.uuidString
            }
        }
    }

    /// Each bread's appointments, read once per schedule.
    private func refreshCalendarNotes(for result: BakingDaySchedule) {
        calendarNotes = [:]
        guard CalendarConflictCheck.isEnabled else { return }
        Task {
            var notes: [String: [String]] = [:]
            for placement in result.placements {
                let found = CalendarConflictCheck.notes(for: await CalendarConflictCheck.check(placement.plan))
                if !found.isEmpty { notes[placement.id] = found }
            }
            if schedule?.placements.map(\.id) == result.placements.map(\.id) {
                calendarNotes = notes
            }
        }
    }

    /// The oven profile a bread is planned in, nil without profiles.
    private func chosenOven(for placement: BakingDayPlacement) -> OvenProfile? {
        OvenProfiles.selected(from: ovenProfiles, selectedID: ovenChoices[placement.id])
    }

    /// Every placement becomes a plan: the recipe's earlier plan goes, the
    /// new one is put into effect at the serving size of the settings.
    private func planAll(_ schedule: BakingDaySchedule) {
        let manager = LocalNotificationManager()
        var count = 0
        for placement in schedule.placements {
            guard let recipe = selectedRecipes.first(where: { $0.objectID.uriRepresentation().absoluteString == placement.id }) else { continue }
            let planID = UUID()
            if BakePlanScheduler.hasPlan(of: recipe, in: viewContext) {
                BakePlanScheduler.removePlans(of: recipe, keeping: planID, in: viewContext)
                BakePlanScheduler.removePlannedBakeEntries(of: recipe, in: viewContext)
            }
            let scale = ServingScale.factor(servingSize: AppSettings.storedServingSize, targetWeight: nil,
                                            baseWeight: recipe.totalWeight)
            let oven = chosenOven(for: placement)
            let convection = convectionChoices[placement.id] ?? false
            if let oven, recipe.ovenProfileID != oven.id {
                recipe.ovenProfileID = oven.id
            }
            if recipe.usesConvection != convection {
                recipe.usesConvection = convection
            }
            BakePlanScheduler.putIntoEffect(placement.plan.using(oven, convection: convection), for: recipe, planID: planID,
                                            servingScale: scale, manager: manager, in: viewContext)
            count += 1
        }
        plannedCount = count
    }
}
