import BakePlannerCore
import SwiftUI

/// What the stopwatch records say the steps really take, next to what the
/// dish has, to take over in one tap (the iPhone's LearnedTimesView). An
/// example is not the cook's to change: its learned times go into a copy.
struct LearnedTimesView: View {
    let dish: KitchenDish
    let suggestions: [KitchenTimeLearning.Suggestion]
    let onApply: (KitchenDish) -> Void
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    private var isExample: Bool { dish.source == .sample }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(suggestions, id: \.taskID) { suggestion in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(suggestion.name)
                            HStack(spacing: 6) {
                                Text(minutesText(suggestion.handsBefore, suggestion.unattendedBefore))
                                    .foregroundStyle(.secondary)
                                Text(verbatim: "→")
                                    .foregroundStyle(.secondary)
                                Text(minutesText(suggestion.hands, suggestion.unattended))
                                    .foregroundStyle(Palette.accentText(colorScheme))
                                Spacer()
                                Text(String(localized: "aus \(suggestion.runs) Durchgängen", bundle: .module))
                                    .foregroundStyle(.secondary)
                            }
                            .font(.footnote)
                        }
                    }
                } footer: {
                    Text(String(localized: "Der Mittelwert (Median) der abgehakten Zeiten aus den letzten bis zu fünf Durchgängen. Bei Töpfen und Ofenschritten bleibt die Handarbeit, die Zeit allein passt sich an.", bundle: .module))
                }
            }
            .navigationTitle(String(localized: "Gemessene Zeiten", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isExample ? String(localized: "Als eigenes Gericht", bundle: .module)
                                     : String(localized: "Übernehmen", bundle: .module)) {
                        let learned = KitchenTimeLearning.applying(suggestions, to: dish)
                        onApply(isExample ? learned.duplicate() : learned)
                        dismiss()
                    }
                }
            }
        }
        .tint(Palette.accent(colorScheme))
    }

    /// "4 Min." or "1 + 13 Min." for hands and unattended minutes.
    private func minutesText(_ hands: Int, _ unattended: Int) -> String {
        unattended > 0
            ? String(localized: "\(hands) + \(unattended) Min.", bundle: .module)
            : String(localized: "\(hands) Min.", bundle: .module)
    }
}

/// The cooking history in figures: how often, how many dishes, the stars,
/// against the plan, the last twelve months, the dishes cooked most.
struct CookStatisticsView: View {
    let runs: [KitchenCookRun]
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let statistics = KitchenCookStatistics(runs: runs)
        let highest = max(1, statistics.months.map { $0.count }.max() ?? 1)
        return List {
            Section {
                LabeledContent(String(localized: "Gekocht", bundle: .module)) { Text("\(statistics.total)") }
                LabeledContent(String(localized: "Verschiedene Gerichte", bundle: .module)) { Text("\(statistics.dishCount)") }
                if let average = statistics.averageRating {
                    LabeledContent(String(localized: "Sterne im Schnitt", bundle: .module)) {
                        Text(IngredientDraft.text(for: (average * 10).rounded() / 10))
                    }
                }
                if let over = statistics.averageMinutesOverPlan {
                    LabeledContent(String(localized: "Gegen den Plan", bundle: .module)) {
                        Text(againstPlan(over))
                            .foregroundStyle(over >= 0.5 ? Palette.danger(colorScheme) : Palette.good(colorScheme))
                    }
                }
            }
            Section(String(localized: "Die letzten zwölf Monate", bundle: .module)) {
                // Bars of our own: Swift Charts is not on Android.
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(statistics.months, id: \.id) { month in
                        VStack(spacing: 3) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Palette.accent(colorScheme))
                                .frame(height: max(2, 110 * Double(month.count) / Double(highest)))
                            Text(month.month.formatted(.dateTime.month(.narrow).locale(AppSettings.locale)))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 140, alignment: .bottom)
                .padding(.vertical, 6)
            }
            Section(String(localized: "Am häufigsten gekocht", bundle: .module)) {
                ForEach(Array(statistics.mostCooked.prefix(5)), id: \.id) { dish in
                    HStack {
                        Text(dish.name)
                            .lineLimit(2)
                        Spacer()
                        // The count keeps its room; a long name wrapped it to "1" and "×".
                        // (Skip has no layoutPriority.)
                        Text(String(localized: "\(dish.count)×", bundle: .module))
                            .frame(minWidth: 40, alignment: .trailing)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
    }

    /// "3 Min. langsamer", "2 Min. schneller" or "wie geplant".
    private func againstPlan(_ over: Double) -> String {
        let minutes = Int(abs(over).rounded())
        if over >= 0.5 { return String(localized: "\(minutes) Min. langsamer", bundle: .module) }
        if over <= -0.5 { return String(localized: "\(minutes) Min. schneller", bundle: .module) }
        return String(localized: "wie geplant", bundle: .module)
    }
}

/// Several dishes as one menu: the starter on the table so many minutes
/// before the main, the main cooked while the guests eat; a course is a
/// whole dish, components of any dishes, or both (the iPhone's
/// MenuComposerView; KitchenMenuDraft and KitchenMenu in the package).
struct MenuComposerView: View {
    let library: CookLibrary
    /// A kept menu opened again: its courses fill the composer, and saving
    /// replaces it under the same id.
    var editing: KitchenDish? = nil
    let onSave: (KitchenDish) -> Void
    /// How many dishes or components of the kept menu are gone.
    @State var droppedParts = 0
    @State var openedKept = false
    @State var name = ""
    /// The courses, reached by id (KitchenMenuDraft in the package): an
    /// index crashed once a removed course was drawn once more.
    @State var draft = KitchenMenuDraft()
    /// The course a component is being picked for.
    @State var pickingFor: UUID?
    @State var pro = CookPro.shared
    @State var showsPro = false
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    /// Dishes to build courses from; menus (own or the example) are not.
    private var choices: [KitchenDish] {
        (library.ownDishes + library.samples).filter { $0.source != .menu && $0.menu == nil }
    }

    /// A course's name when nothing is typed: its kind's, else its place's.
    private func defaultLabel(_ index: Int) -> String {
        guard draft.courses.indices.contains(index) else { return "" }
        if let kind = draft.courses[index].kind { return MenuComposerView.kindName(kind) }
        return String(localized: "\(index + 1). Gang", bundle: .module)
    }

    /// The course's label as typed, else its default; empty once it is gone.
    private func label(_ id: UUID) -> String {
        draft.label(of: id, kindName: { MenuComposerView.kindName($0) }) { index in
            String(localized: "\(index + 1). Gang", bundle: .module)
        }
    }

    /// The words for the courses of a classic menu.
    static func kindName(_ kind: KitchenCourseKind) -> String {
        switch kind {
        case .aperitif: return String(localized: "Aperitif", bundle: .module)
        case .amuseBouche: return String(localized: "Amuse-Bouche", bundle: .module)
        case .starter: return String(localized: "Vorspeise", bundle: .module)
        case .soup: return String(localized: "Suppe", bundle: .module)
        case .salad: return String(localized: "Salat", bundle: .module)
        case .fish: return String(localized: "Fischgang", bundle: .module)
        case .intermediate: return String(localized: "Zwischengang", bundle: .module)
        case .sorbet: return String(localized: "Sorbet", bundle: .module)
        case .main: return String(localized: "Hauptgang", bundle: .module)
        case .cheese: return String(localized: "Käseauswahl", bundle: .module)
        case .preDessert: return String(localized: "Vordessert", bundle: .module)
        case .dessert: return String(localized: "Dessert", bundle: .module)
        case .petitFours: return String(localized: "Kaffee und Petits Fours", bundle: .module)
        }
    }

    private func course<Value>(_ id: UUID, _ keyPath: WritableKeyPath<KitchenMenuDraft.Course, Value>,
                               _ fallback: Value) -> Binding<Value> {
        Binding(get: { draft.course(id)?[keyPath: keyPath] ?? fallback },
                set: { value in draft.updateCourse(id) { $0[keyPath: keyPath] = value } })
    }

    /// The menu's plan (or why there is none), worked out in the
    /// background when the courses, the gaps or the kitchen change — not on
    /// every keystroke in the name and label fields.
    @State var menuPlan: MenuPlanResult?

    struct MenuPlanResult {
        let key: String
        let plan: DishPlan?
        let failure: String?
    }

    private var menuPlanKey: String {
        draft.planKey
            + "|\(library.planBudget ?? 0)|\(library.burners)|\(library.ovens)|\(library.portionsRevision)"
    }

    /// The menu as a dish, once every course has one.
    private var combined: KitchenDish? {
        let choices = self.choices
        guard let courses = draft.menuCourses(label: defaultLabel, dish: { id in
            choices.first { $0.id == id }.map { $0.scaled(by: library.portionFactor(for: $0.id)) }
        }, plateTitle: { label in
            String(localized: "\(label /*%@*/) anrichten", bundle: .module)
        }) else { return nil }
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var menu = KitchenMenu.combined(name: title.isEmpty ? String(localized: "Menü", bundle: .module) : title,
                                        courses: courses, id: editing?.id ?? UUID().uuidString,
                                        createdAt: editing?.createdAt ?? Date()) { course in
            String(localized: "\(course /*%@*/) servieren", bundle: .module)
        }
        // The courses go with the menu, so it opens here again.
        menu.menu = draft.recipe
        return menu
    }

    /// Fills the composer from the kept menu, once.
    private func openKept() {
        guard !openedKept else { return }
        openedKept = true
        guard let editing, let recipe = editing.menu else { return }
        name = editing.name
        let choices = self.choices
        let reopened = KitchenMenuDraft.reopened(recipe) { id in choices.first { $0.id == id } }
        draft = reopened.draft
        droppedParts = reopened.dropped
    }

    /// A chosen component with its dish, what it brings along, and a
    /// button to take it off the plate.
    private func partRow(_ ref: KitchenComponentRef, course id: UUID) -> some View {
        let source = choices.first { $0.id == ref.dishID }
        let part = source.flatMap { KitchenComponents.part(ref, in: $0) }
        return HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(ref.component)
                Text(source?.name ?? "")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if let part, !part.requires.isEmpty {
                    let names = part.requires.joined(separator: ", ")
                    Text(String(localized: "Bringt \(names /*%@*/) mit", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button(String(localized: "Entfernen", bundle: .module), role: .destructive) {
                draft.removePart(ref, from: id)
            }
            .font(.footnote)
        }
    }

    /// One course's section; nothing once it is gone (Compose draws a
    /// removed section once more).
    @ViewBuilder
    private func courseSection(_ id: UUID) -> some View {
        if let course = draft.course(id), let index = draft.index(of: id) {
            Section(label(id)) {
                Picker(String(localized: "Gericht", bundle: .module), selection: self.course(id, \.dishID, "")) {
                    Text(course.parts.isEmpty
                         ? String(localized: "Bitte wählen", bundle: .module)
                         : String(localized: "Nur Komponenten", bundle: .module)).tag("")
                    ForEach(choices, id: \.id) { dish in
                        Text(dish.name).tag(dish.id)
                    }
                }
                .labelsHidden()
                ForEach(course.parts, id: \.self) { ref in
                    partRow(ref, course: id)
                }
                Button(String(localized: "Komponente hinzufügen", bundle: .module)) {
                    pickingFor = id
                }
                LabeledContent(String(localized: "Bezeichnung", bundle: .module)) {
                    TextField(defaultLabel(index), text: self.course(id, \.label, ""))
                }
                Menu(String(localized: "Bezeichnung aus Vorschlägen", bundle: .module)) {
                    ForEach(KitchenCourseKind.allCases, id: \.rawValue) { kind in
                        Button(MenuComposerView.kindName(kind)) {
                            draft.updateCourse(id) { $0.kind = kind; $0.label = "" }
                        }
                    }
                }
                if !draft.isLast(id) {
                    let gap = course.gapAfterMinutes
                    Stepper(gap == 0
                            ? String(localized: "Zusammen mit dem nächsten Gang", bundle: .module)
                            : String(localized: "\(gap) Min. bis zum nächsten Gang", bundle: .module),
                            value: self.course(id, \.gapAfterMinutes, 0), in: KitchenMenuDraft.gapRange, step: 5)
                }
                if draft.canMove(id, by: -1) {
                    Button(String(localized: "Nach oben", bundle: .module)) {
                        draft.moveCourse(id, by: -1)
                    }
                }
                if draft.canMove(id, by: 1) {
                    Button(String(localized: "Nach unten", bundle: .module)) {
                        draft.moveCourse(id, by: 1)
                    }
                }
                if draft.canRemoveCourse {
                    Button(String(localized: "Entfernen", bundle: .module), role: .destructive) {
                        draft.removeCourse(id)
                    }
                }
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(String(localized: "Name des Menüs", bundle: .module), text: $name)
                } footer: {
                    Text(String(localized: "Die Gänge werden zu einem Plan: Die Vorspeise kommt so viele Minuten vor dem Hauptgang auf den Tisch, wie Du angibst, und der Hauptgang wird gekocht, während die Gäste essen.", bundle: .module))
                }
                if editing != nil {
                    Section {
                        if droppedParts > 0 {
                            Text(String(localized: "\(droppedParts) Gerichte oder Komponenten gibt es nicht mehr; bitte neu wählen.", bundle: .module))
                                .foregroundStyle(Palette.danger(colorScheme))
                        }
                        Text(String(localized: "Beim Sichern wird das Menü aus den Gerichten neu zusammengesetzt, so wie sie jetzt sind. Was im Editor an seinen Schritten geändert wurde, wird dabei ersetzt.", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                ForEach(draft.courses.map { $0.id }, id: \.self) { id in
                    courseSection(id)
                }
                Section {
                    // Switching needs Pro; a menu that has it on keeps it.
                    Toggle(isOn: Binding(get: { draft.hostEats },
                                         set: { on in
                                             if pro.isUnlocked(.hostEats) { draft.hostEats = on } else { showsPro = true }
                                         })) {
                        HStack(spacing: 6) {
                            Text(String(localized: "Ich esse mit", bundle: .module))
                            if !pro.isUnlocked(.hostEats) { CookProBadge() }
                        }
                    }
                } footer: {
                    Text(String(localized: "Der Plan erledigt vorher alles, was sich hält, damit Du mit Deinen Gästen am Tisch sitzt. Zwischen den Gängen bleibt nur, was kurz vor dem Servieren passieren muss.", bundle: .module))
                }
                if draft.canAddCourse {
                    Section {
                        Menu(String(localized: "Gang hinzufügen", bundle: .module)) {
                            ForEach(draft.missingKinds, id: \.rawValue) { kind in
                                Button(MenuComposerView.kindName(kind)) { draft.addCourse(kind) }
                            }
                            Button(String(localized: "Eigener Gang", bundle: .module)) { draft.addCourse() }
                        }
                    } footer: {
                        Text(String(localized: "Ein Gang aus den Vorschlägen kommt an seine Stelle in der Menüfolge, etwa die Käseauswahl vor das Dessert.", bundle: .module))
                    }
                }
                Section(String(localized: "Plan", bundle: .module)) {
                    if let combined {
                        if menuPlan?.key != menuPlanKey {
                            ProgressView()
                        } else if menuPlan?.plan != nil, !library.managesBudget {
                            Text(String(localized: "\(combined.tasks.count) Schritte, \(combined.ingredients.count) Zutaten", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } else if let plan = menuPlan?.plan {
                            Text(plan.verdict)
                                .fontWeight(.semibold)
                                .foregroundStyle(plan.fits ? Palette.good(colorScheme) : Palette.danger(colorScheme))
                            Text(plan.reason)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Text(String(localized: "\(combined.tasks.count) Schritte, \(combined.ingredients.count) Zutaten, Plan \(plan.schedule.cookingMinutes) Min.", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } else if let reason = menuPlan?.failure {
                            Text(reason)
                                .font(.footnote)
                                .foregroundStyle(Palette.danger(colorScheme))
                        }
                        if draft.hostEats, menuPlan?.key == menuPlanKey, let plan = menuPlan?.plan {
                            Text(String(localized: "Am Tisch noch \(plan.schedule.tableHandsMinutes) Min. Handarbeit", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text(String(localized: "Wähle für jeden Gang ein Gericht oder Komponenten.", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .task(id: menuPlanKey) {
                guard let combined else { return }
                if menuPlan != nil {
                    try? await Task.sleep(for: .milliseconds(200))
                    if Task.isCancelled { return }
                }
                let key = menuPlanKey
                let budget = library.planBudget, burners = library.burners, ovens = library.ovens
                let result = await Task.detached { () -> (DishPlan?, String?) in
                    if let plan = DishPlan(dish: combined, budget: budget, burners: burners, ovens: ovens) {
                        return (plan, nil)
                    }
                    return (nil, DishPlan.failure(dish: combined, budget: budget, burners: burners, ovens: ovens))
                }.value
                if Task.isCancelled { return }
                menuPlan = MenuPlanResult(key: key, plan: result.0, failure: result.1)
            }
            .appSheet(isPresented: $showsPro) {
                CookProPaywallView(highlighted: .hostEats)
            }
            .sheet(isPresented: Binding(get: { pickingFor != nil }, set: { if !$0 { pickingFor = nil } })) {
                if let target = pickingFor {
                    ComponentPickerSheet(dishes: choices, chosen: draft.course(target)?.parts ?? []) { ref in
                        draft.addPart(ref, to: target)
                        pickingFor = nil
                    }
                }
            }
            .navigationTitle(editing == nil
                             ? String(localized: "Menü zusammenstellen", bundle: .module)
                             : String(localized: "Menü bearbeiten", bundle: .module))
            .onAppear { openKept() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Sichern", bundle: .module)) {
                        if let combined {
                            onSave(combined)
                            dismiss()
                        }
                    }
                    .disabled(combined == nil)
                }
            }
        }
        .tint(Palette.accent(colorScheme))
    }
}

/// The components of all dishes for one course of the menu: a search, the
/// diet and season choices, grouped by dish (KitchenComponentFilter in the
/// package). A tap adds the component and closes the sheet.
struct ComponentPickerSheet: View {
    let dishes: [KitchenDish]
    /// Already on this course's plate; shown, not offered twice.
    let chosen: [KitchenComponentRef]
    let onPick: (KitchenComponentRef) -> Void
    @State var filter = KitchenComponentFilter()
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    private let month = SeasonalProduce.month()

    private var groups: [KitchenComponentFilter.Group] {
        filter.groups(of: KitchenComponents.parts(of: dishes), month: month)
    }

    /// "Vegan · Saisonal" for the row.
    private func marks(_ part: KitchenComponentPart) -> String {
        var marks: [String] = []
        switch part.diet {
        case .vegan: marks.append(String(localized: "Vegan", bundle: .module))
        case .vegetarian: marks.append(String(localized: "Vegetarisch", bundle: .module))
        default: break
        }
        if part.isSeasonal(month: month) { marks.append(String(localized: "Saisonal", bundle: .module)) }
        return marks.joined(separator: " · ")
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(String(localized: "Komponente, Gericht oder Zutat", bundle: .module), text: $filter.searchText)
                    Picker(String(localized: "Ernährung", bundle: .module),
                           selection: Binding(get: { filter.diet?.rawValue ?? "" },
                                              set: { filter.diet = KitchenDiet(rawValue: $0) })) {
                        Text(String(localized: "Alle", bundle: .module)).tag("")
                        Text(String(localized: "Vegetarisch", bundle: .module)).tag(KitchenDiet.vegetarian.rawValue)
                        Text(String(localized: "Vegan", bundle: .module)).tag(KitchenDiet.vegan.rawValue)
                    }
                    Toggle(String(localized: "Saisonal", bundle: .module), isOn: $filter.seasonalOnly)
                }
                if groups.isEmpty {
                    Text(String(localized: "Keine passenden Komponenten", bundle: .module))
                        .foregroundStyle(.secondary)
                }
                ForEach(groups, id: \.dishID) { group in
                    Section(group.dishName) {
                        ForEach(group.parts, id: \.id) { part in
                            let isChosen = chosen.contains(part.ref)
                            Button {
                                onPick(part.ref)
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(part.name)
                                        .foregroundStyle(isChosen ? Palette.subtitle(colorScheme) : Palette.title(colorScheme))
                                    Text(String(localized: "\(part.handsMinutes) Min. Handarbeit", bundle: .module))
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                    if !part.requires.isEmpty {
                                        let names = part.requires.joined(separator: ", ")
                                        Text(String(localized: "Bringt \(names /*%@*/) mit", bundle: .module))
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                    let marks = marks(part)
                                    if !marks.isEmpty {
                                        Text(marks)
                                            .font(.footnote)
                                            .foregroundStyle(Palette.good(colorScheme))
                                    }
                                }
                            }
                            .disabled(isChosen)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Komponente wählen", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) { dismiss() }
                }
            }
        }
        .tint(Palette.accent(colorScheme))
    }
}
