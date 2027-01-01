//
//  MenuComposerView.swift
//  CookPlanner
//
//  Several dishes into one plan: pick the courses — each a whole dish,
//  components of any dishes, or both — name them, say how long the guests
//  eat between them, see whether it fits, keep it as a dish. The combining
//  is the package's (KitchenMenuDraft, KitchenMenu); what comes out is an
//  ordinary dish in "Meine Gerichte", planned and cooked like any other,
//  carrying its courses (KitchenMenuRecipe) so it opens here again.
//

import BakePlannerCore
import SwiftUI

struct MenuComposerView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(DishLibrary.self) private var library
    @AppStorage(CookSettings.budgetKey) private var budget = CookSettings.defaultBudget
    @AppStorage(CookSettings.burnersKey) private var burners = CookSettings.defaultBurners
    @AppStorage(CookSettings.ovensKey) private var ovens = CookSettings.defaultOvens
    @AppStorage(CookSettings.managesBudgetKey) private var managesBudget = CookSettings.defaultManagesBudget

    @State private var name = ""
    /// The courses, reached by id (KitchenMenuDraft in the package).
    @State private var draft = KitchenMenuDraft()
    /// The course a component is being picked for.
    @State private var pickingFor: PickTarget?
    /// The Pro feature whose paywall is showing ("Ich esse mit").
    @State private var proOffer: CookProOffer?
    /// How many dishes or components of the kept menu are gone, once it
    /// was opened again.
    @State private var droppedParts = 0
    @State private var openedKept = false
    /// A kept menu opened again: its courses fill the composer, and saving
    /// replaces it under the same id.
    var editing: KitchenDish? = nil
    /// Called with the combined dish once it is kept.
    let onSave: (KitchenDish) -> Void

    private struct PickTarget: Identifiable {
        let id: UUID
    }

    /// Dishes to build courses from; menus (own or the example) are not.
    private var choices: [KitchenDish] {
        (library.dishes + KitchenSampleDishes.current).filter { $0.source != .menu && $0.menu == nil }
    }

    /// A dish at the portions the cook set for it.
    private func dish(_ id: String) -> KitchenDish? {
        choices.first { $0.id == id }.map { $0.scaled(by: CookSettings.portionFactor(for: $0.id)) }
    }

    /// A course's name when nothing is typed: its kind's, else its place's.
    private func defaultLabel(_ index: Int) -> String {
        guard draft.courses.indices.contains(index) else { return "" }
        return draft.courses[index].kind.map(Self.kindName) ?? String(localized: "\(index + 1). Gang")
    }

    private func label(_ course: KitchenMenuDraft.Course, at index: Int) -> String {
        draft.label(of: course.id, kindName: Self.kindName) { String(localized: "\($0 + 1). Gang") }
    }

    /// The words for the courses of a classic menu.
    nonisolated static func kindName(_ kind: KitchenCourseKind) -> String {
        switch kind {
        case .aperitif: return String(localized: "Aperitif")
        case .amuseBouche: return String(localized: "Amuse-Bouche")
        case .starter: return String(localized: "Vorspeise")
        case .soup: return String(localized: "Suppe")
        case .salad: return String(localized: "Salat")
        case .fish: return String(localized: "Fischgang")
        case .intermediate: return String(localized: "Zwischengang")
        case .sorbet: return String(localized: "Sorbet")
        case .main: return String(localized: "Hauptgang")
        case .cheese: return String(localized: "Käseauswahl")
        case .preDessert: return String(localized: "Vordessert")
        case .dessert: return String(localized: "Dessert")
        case .petitFours: return String(localized: "Kaffee und Petits Fours")
        }
    }

    /// The menu as a dish, once every course has something.
    private var combined: KitchenDish? {
        guard let courses = draft.menuCourses(label: defaultLabel, dish: dish,
                                              plateTitle: { String(localized: "\($0) anrichten") }) else { return nil }
        let title = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var menu = KitchenMenu.combined(name: title.isEmpty ? String(localized: "Menü") : title, courses: courses,
                                        id: editing?.id ?? UUID().uuidString,
                                        createdAt: editing?.createdAt ?? Date()) { course in
            String(localized: "\(course) servieren")
        }
        menu.menu = draft.recipe
        return menu
    }

    /// Fills the composer from the kept menu, once.
    private func openKept() {
        guard !openedKept else { return }
        openedKept = true
        guard let editing, let recipe = editing.menu else { return }
        name = editing.name
        let reopened = KitchenMenuDraft.reopened(recipe) { id in choices.first { $0.id == id } }
        draft = reopened.draft
        droppedParts = reopened.dropped
    }

    private func binding<Value>(_ id: UUID, _ keyPath: WritableKeyPath<KitchenMenuDraft.Course, Value>,
                                _ fallback: Value) -> Binding<Value> {
        Binding(get: { draft.course(id)?[keyPath: keyPath] ?? fallback },
                set: { value in draft.updateCourse(id) { $0[keyPath: keyPath] = value } })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name des Menüs", text: $name)
                        .submitLabel(.done)
                } footer: {
                    Text("Die Gänge werden zu einem Plan: Die Vorspeise kommt so viele Minuten vor dem Hauptgang auf den Tisch, wie Du angibst, und der Hauptgang wird gekocht, während die Gäste essen.")
                }
                if editing != nil {
                    Section {
                        if droppedParts > 0 {
                            Label("\(droppedParts) Gerichte oder Komponenten gibt es nicht mehr; bitte neu wählen.",
                                  systemImage: "exclamationmark.triangle")
                                .foregroundColor(Theme.warning)
                        }
                        Text("Beim Sichern wird das Menü aus den Gerichten neu zusammengesetzt, so wie sie jetzt sind. Was im Editor an seinen Schritten geändert wurde, wird dabei ersetzt.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
                ForEach(Array(draft.courses.enumerated()), id: \.element.id) { index, course in
                    courseSection(course, at: index)
                }
                Section {
                    Toggle(isOn: Binding(get: { draft.hostEats },
                                         set: { on in withCookPro(.hostEats, offer: $proOffer) { draft.hostEats = on } })) {
                        HStack(spacing: 6) {
                            Text("Ich esse mit")
                            if !CookPro.shared.isUnlocked(.hostEats) { CookProBadge() }
                        }
                    }
                } footer: {
                    Text("Der Plan erledigt vorher alles, was sich hält, damit Du mit Deinen Gästen am Tisch sitzt. Zwischen den Gängen bleibt nur, was kurz vor dem Servieren passieren muss.")
                }
                if draft.canAddCourse {
                    Section {
                        Menu {
                            ForEach(draft.missingKinds, id: \.self) { kind in
                                Button(Self.kindName(kind)) { draft.addCourse(kind) }
                            }
                            Divider()
                            Button("Eigener Gang") { draft.addCourse() }
                        } label: {
                            Label("Gang hinzufügen", systemImage: "plus.circle")
                        }
                    } footer: {
                        Text("Ein Gang aus den Vorschlägen kommt an seine Stelle in der Menüfolge, etwa die Käseauswahl vor das Dessert.")
                    }
                }
                planSection
            }
            .navigationTitle(editing == nil ? "Menü zusammenstellen" : "Menü bearbeiten")
            .onAppear(perform: openKept)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        if let combined {
                            onSave(combined)
                            dismiss()
                        }
                    }
                    .disabled(combined == nil)
                }
            }
            .sheet(item: $pickingFor) { target in
                ComponentPickerView(dishes: choices,
                                    chosen: Set(draft.course(target.id)?.parts ?? [])) { ref in
                    draft.addPart(ref, to: target.id)
                }
            }
        }
        .interactiveDismissDisabled()
        .cookProPaywall($proOffer)
    }

    @ViewBuilder
    private func courseSection(_ course: KitchenMenuDraft.Course, at index: Int) -> some View {
        Section {
            Picker("Gericht", selection: binding(course.id, \.dishID, "")) {
                Text(course.parts.isEmpty ? "Bitte wählen" : "Nur Komponenten").tag("")
                ForEach(choices) { dish in
                    Text(verbatim: dish.name).tag(dish.id)
                }
            }
            ForEach(course.parts, id: \.self) { ref in
                partRow(ref)
            }
            .onDelete { offsets in
                for ref in offsets.map({ course.parts[$0] }) { draft.removePart(ref, from: course.id) }
            }
            Button {
                pickingFor = PickTarget(id: course.id)
            } label: {
                Label("Komponente hinzufügen", systemImage: "plus.square.on.square")
            }
            LabeledContent("Bezeichnung") {
                HStack {
                    TextField("Bezeichnung", text: binding(course.id, \.label, ""), prompt: Text(defaultLabel(index)))
                        .multilineTextAlignment(.trailing)
                        .submitLabel(.done)
                    Menu {
                        ForEach(KitchenCourseKind.allCases, id: \.self) { kind in
                            Button(Self.kindName(kind)) {
                                draft.updateCourse(course.id) { $0.kind = kind; $0.label = "" }
                            }
                        }
                    } label: {
                        Image(systemName: "list.bullet")
                    }
                    .accessibilityLabel("Vorschläge")
                }
            }
            if !draft.isLast(course.id) {
                Stepper(value: binding(course.id, \.gapAfterMinutes, 0), in: KitchenMenuDraft.gapRange, step: 5) {
                    if course.gapAfterMinutes == 0 {
                        Text("Zusammen mit dem nächsten Gang")
                    } else {
                        Text("\(course.gapAfterMinutes) Min. bis zum nächsten Gang")
                    }
                }
            }
        } header: {
            HStack {
                Text(verbatim: label(course, at: index))
                Spacer()
                Button {
                    draft.moveCourse(course.id, by: -1)
                } label: {
                    Image(systemName: "chevron.up")
                }
                .disabled(!draft.canMove(course.id, by: -1))
                .accessibilityLabel("Nach oben")
                Button {
                    draft.moveCourse(course.id, by: 1)
                } label: {
                    Image(systemName: "chevron.down")
                }
                .disabled(!draft.canMove(course.id, by: 1))
                .accessibilityLabel("Nach unten")
                if draft.canRemoveCourse {
                    Button("Entfernen", role: .destructive) { draft.removeCourse(course.id) }
                        .font(.footnote)
                }
            }
        }
    }

    /// A chosen component: its name, its dish, and what it brings along.
    private func partRow(_ ref: KitchenComponentRef) -> some View {
        let source = choices.first { $0.id == ref.dishID }
        let part = source.flatMap { KitchenComponents.part(ref, in: $0) }
        return VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: ref.component)
            Text(verbatim: source?.name ?? "")
                .font(.footnote)
                .foregroundColor(.secondary)
            if let part, !part.requires.isEmpty {
                Text("Bringt \(part.requires.joined(separator: ", ")) mit")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }

    private var planSection: some View {
        Section("Plan") {
            if let combined {
                let planBudget = CookSettings.planBudget(budget, managesBudget: managesBudget)
                if let plan = DishPlan(dish: combined, budget: planBudget, burners: burners, ovens: ovens) {
                    if managesBudget {
                        Text(plan.verdict)
                            .font(Theme.bodyFont(17).weight(.semibold))
                            .foregroundColor(plan.fits ? Theme.good : Theme.danger)
                        Text(plan.reason)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                        Text("\(combined.tasks.count) Schritte, \(combined.ingredients.count) Zutaten, Plan \(plan.schedule.cookingMinutes) Min.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    } else {
                        Text("\(combined.tasks.count) Schritte, \(combined.ingredients.count) Zutaten")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    if draft.hostEats {
                        Text("Am Tisch noch \(plan.schedule.tableHandsMinutes) Min. Handarbeit")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                } else if let reason = DishPlan.failure(dish: combined, budget: planBudget, burners: burners, ovens: ovens) {
                    Text(reason)
                        .font(.footnote)
                        .foregroundColor(Theme.danger)
                }
            } else {
                Text("Wähle für jeden Gang ein Gericht oder Komponenten.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
}

/// The components of all dishes to pick from for one course: searchable,
/// narrowed to vegetarian, vegan or in season (KitchenComponentFilter),
/// grouped by dish. A tap adds the component and closes the list.
struct ComponentPickerView: View {

    @Environment(\.dismiss) private var dismiss
    let dishes: [KitchenDish]
    /// Already on this course's plate; marked, not offered twice.
    let chosen: Set<KitchenComponentRef>
    let onPick: (KitchenComponentRef) -> Void

    @State private var filter = KitchenComponentFilter()
    private let month = SeasonalProduce.month()

    private var groups: [KitchenComponentFilter.Group] {
        filter.groups(of: KitchenComponents.parts(of: dishes), month: month)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            chip("Vegetarisch", systemImage: "leaf", isOn: filter.diet == .vegetarian) {
                                filter.diet = filter.diet == .vegetarian ? nil : .vegetarian
                            }
                            chip("Vegan", systemImage: "leaf.fill", isOn: filter.diet == .vegan) {
                                filter.diet = filter.diet == .vegan ? nil : .vegan
                            }
                            chip("Saisonal", systemImage: "sun.max", isOn: filter.seasonalOnly) {
                                filter.seasonalOnly.toggle()
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                }
                if groups.isEmpty {
                    ContentUnavailableView("Keine passenden Komponenten", systemImage: "fork.knife")
                }
                ForEach(groups) { group in
                    Section {
                        ForEach(group.parts) { part in
                            Button {
                                onPick(part.ref)
                                dismiss()
                            } label: {
                                row(part)
                            }
                            .disabled(chosen.contains(part.ref))
                        }
                    } header: {
                        Text(verbatim: group.dishName)
                    }
                }
            }
            .searchable(text: $filter.searchText, prompt: Text("Komponente, Gericht oder Zutat"))
            .navigationTitle("Komponente wählen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
            }
        }
    }

    private func row(_ part: KitchenComponentPart) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: part.name)
                    .foregroundColor(Theme.cardTitle)
                Text("\(part.handsMinutes) Min. Handarbeit")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                if !part.requires.isEmpty {
                    Text("Bringt \(part.requires.joined(separator: ", ")) mit")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            if chosen.contains(part.ref) {
                Image(systemName: "checkmark")
                    .foregroundColor(Theme.accentText)
            }
            if part.diet == .vegan {
                Image(systemName: "leaf.fill")
                    .foregroundColor(Theme.good)
                    .accessibilityLabel("Vegan")
            } else if part.diet == .vegetarian {
                Image(systemName: "leaf")
                    .foregroundColor(Theme.good)
                    .accessibilityLabel("Vegetarisch")
            }
            if part.isSeasonal(month: month) {
                Image(systemName: "sun.max")
                    .foregroundColor(Theme.accentText)
                    .accessibilityLabel("Saisonal")
            }
        }
    }

    private func chip(_ title: LocalizedStringKey, systemImage: String, isOn: Bool,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.bodyFont(14).weight(isOn ? .semibold : .regular))
                .foregroundColor(isOn ? .white : Theme.cardTitle)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(isOn ? AnyShapeStyle(Theme.accentBottom) : AnyShapeStyle(Theme.card.opacity(0.8)),
                            in: Capsule())
                .overlay(Capsule().stroke(Theme.accentText.opacity(isOn ? 0 : 0.25), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
