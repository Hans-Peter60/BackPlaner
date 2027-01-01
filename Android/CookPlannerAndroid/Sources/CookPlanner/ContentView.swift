import BakePlannerCore
import BakePlannerMedia
import SkipKit
import SwiftUI

/// The root: the dish list in a navigation stack, in the app's language.
struct ContentView: View {
    @State var library = CookLibrary()
    /// A run the last launch left under way, opened again.
    @State var resumed: CookRunState?
    @State var showsResumed = false
    @Environment(\.locale) var locale
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        TabView {
            NavigationStack {
                DishListView(library: library)
            }
            .tabItem { Label(String(localized: "Gerichte", bundle: .module), systemImage: "list.bullet") }
            NavigationStack {
                CookHistoryView(library: library)
            }
            .tabItem { Label(String(localized: "Gekocht", bundle: .module), systemImage: "checkmark.circle") }
        }
        .tint(Palette.accent(colorScheme))
        // Skip looks every text up in the environment's locale; the
        // package takes the same language (AppSettings.locale).
        .environment(\.locale, AppSettings.appLocale(forDevice: locale))
        .compactTextFields()
        .onChange(of: locale) { _, newLocale in
            let appLocale = AppSettings.appLocale(forDevice: newLocale)
            AppSettings.systemLocale = { appLocale }
            library.sampleLanguage = AppSettings.languageCode
        }
        .task {
            let appLocale = AppSettings.appLocale(forDevice: locale)
            AppSettings.systemLocale = { appLocale }
            library.sampleLanguage = AppSettings.languageCode
            library.load()
            if let state = CookRunState.load() {
                if state.isResumable, let dish = library.dish(id: state.dishID), library.plan(for: dish) != nil {
                    resumed = state
                    showsResumed = true
                } else {
                    CookRunState.clear()
                    CookReminders.cancelAll()
                }
            } else {
                CookReminders.cancelAll()
            }
            // Photos kept before the 200 KB limit, made small once.
            await CookRunLog.shared.fitStoredPhotos()
        }
        .appSheet(isPresented: $showsResumed, backDismissDisabled: true) {
            if let state = resumed, let dish = library.dish(id: state.dishID), let plan = library.plan(for: dish) {
                CookModeView(plan: plan, restoring: state)
            }
        }
    }
}

/// The cook's own dishes, then the examples, each with its verdict.
struct DishListView: View {
    let library: CookLibrary
    @State var showsSettings = false
    /// The dish in the editor; kept apart from the sheet's visibility.
    @State var editing = KitchenDish(name: "", tasks: [])
    @State var showsEditor = false
    @State var showsPicker = false
    @State var pickedURL: URL?
    @State var pickedName: String?
    @State var pickedType: String?
    @State var exportURL: URL?
    @State var showsExporter = false
    /// While a backup is written or read: a note on screen, no second start.
    @State var busyNote: String?
    @State var report = ""
    @State var showsReport = false
    @State var searchText = ""
    @State var filter = KitchenDishFilter()
    @State var log = CookRunLog.shared
    @State var composesMenu = false
    @State var pro = CookPro.shared
    @State var showsPro = false
    @State var proFeature = KitchenProFeature.menu
    @State var showsImport = false
    @State var importsFromWeb = false
    @State var importsFromPhotos = false
    /// New for every import: Skip keeps a sheet's state between
    /// openings, and the last result would show again.
    @State var importID = UUID()
    @State var showsFilter = false
    @State var collections = SavedCollectionStore.shared
    /// The dish a swipe in the list asked to delete, for the question.
    @State var dishToDelete: String?
    @State var confirmsDeletion = false
    @Environment(\.colorScheme) var colorScheme

    /// Whether the dish passes the search and the facets; the facets are
    /// read from its plan with the current kitchen (as on the iPhone).
    private func passes(_ dish: KitchenDish) -> Bool {
        guard KitchenDishFilter.matches(dish, searchText: searchText, locale: AppSettings.locale) else { return false }
        // Without a time budget the duration and "fits" facets do not count.
        let filter = library.managesBudget ? filter : filter.withoutTime
        guard filter.isActive else { return true }
        guard let plan = library.plan(for: dish) else { return false }
        return filter.matches(KitchenDishFacets(dish: plan.dish, schedule: plan.schedule),
                              history: KitchenDishFilter.History(dishID: dish.id, runs: log.runs))
    }

    private var shownOwn: [KitchenDish] { library.ownDishes.filter(passes) }
    private var shownSamples: [KitchenDish] { library.samples.filter(passes) }

    var body: some View {
        ZStack {
            // Not into the safe area: the search field sits above the list,
            // and a gradient reaching there covered it (BakePlanner's finding).
            WarmBackground()
            list
        }
        .searchable(text: $searchText, prompt: String(localized: "Gericht, Komponente oder Zutat", bundle: .module))
        .navigationTitle(String(localized: "Gerichte", bundle: .module))
        .toolbar {
            // Android shows two items at the top; the rest goes in the menu.
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(String(localized: "Neues Gericht", bundle: .module)) {
                        editing = KitchenDish(name: "", createdAt: Date(), tasks: [])
                        showsEditor = true
                    }
                    Button(String(localized: "Aus Text importieren", bundle: .module)) {
                        importsFromWeb = false
                        importsFromPhotos = false
                        importID = UUID()
                        showsImport = true
                    }
                    Button(String(localized: "Aus Fotos importieren", bundle: .module)) {
                        importsFromWeb = false
                        importsFromPhotos = true
                        importID = UUID()
                        showsImport = true
                    }
                    Button(String(localized: "Aus Webseite importieren", bundle: .module)) {
                        importsFromWeb = true
                        importsFromPhotos = false
                        importID = UUID()
                        showsImport = true
                    }
                    Button(pro.title(String(localized: "Menü zusammenstellen", bundle: .module), for: .menu)) {
                        if pro.isUnlocked(.menu) {
                            composesMenu = true
                        } else {
                            proFeature = .menu
                            showsPro = true
                        }
                    }
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(Text(String(localized: "Hinzufügen", bundle: .module)))
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button(String(localized: "Gerichte und Protokolle sichern", bundle: .module)) {
                        busyNote = String(localized: "Wird gesichert …", bundle: .module)
                        Task {
                            exportURL = await library.exportFile(of: library.ownDishes, includesRecords: true)
                            busyNote = nil
                            if exportURL != nil { showsExporter = true }
                        }
                    }
                    .disabled((library.ownDishes.isEmpty && CookRunLog.shared.runs.isEmpty) || busyNote != nil)
                    Button(String(localized: "Gerichte importieren", bundle: .module)) {
                        showsPicker = true
                    }
                    Button(String(localized: "Filter", bundle: .module)) {
                        showsFilter = true
                    }
                    Button(String(localized: "Einstellungen", bundle: .module)) {
                        showsSettings = true
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
                .accessibilityLabel(Text(String(localized: "Mehr", bundle: .module)))
            }
        }
        .appSheet(isPresented: $showsSettings) {
            KitchenSettingsView(library: library)
        }
        .appSheet(isPresented: $showsFilter) {
            DishFilterSheet(filter: $filter, managesBudget: library.managesBudget)
        }
        .appSheet(isPresented: $showsPro) {
            CookProPaywallView(highlighted: proFeature)
        }
        .appSheet(isPresented: $composesMenu) {
            MenuComposerView(library: library) { menu in
                library.save(menu)
            }
        }
        .appSheet(isPresented: $showsImport) {
            DishImportView(fromWeb: importsFromWeb, fromPhotos: importsFromPhotos, onImported: { dish in
                editing = dish
                // The editor opens once the import sheet has gone.
                Task {
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    showsEditor = true
                }
            })
            .id(importID)
        }
        .appSheet(isPresented: $showsEditor) {
            DishEditorView(library: library, dish: editing) { dish in
                library.save(dish)
            }
        }
        .withDocumentPicker(isPresented: $showsPicker,
                            allowedContentTypes: [.json, .data],
                            selectedDocumentURL: $pickedURL,
                            selectedFilename: $pickedName,
                            selectedFileMimeType: $pickedType)
        .onChange(of: pickedURL) { _, url in
            guard let url else { return }
            pickedURL = nil
            busyNote = String(localized: "Wird gelesen …", bundle: .module)
            Task {
                report = await library.importFile(at: url)
                busyNote = nil
                showsReport = true
            }
        }
        .overlay {
            if let busyNote {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(busyNote)
                }
                .padding(20)
                .background(RoundedRectangle(cornerRadius: 12).fill(Palette.card(colorScheme)))
            }
        }
        // No completion: handing SkipKit's Result back from Kotlin to Swift
        // crashed the app (SIGTRAP in SkipBridge's Pair bridging, skip-kit
        // 1.1.6/1.1.7, 26.11.2026). The system's "save as" confirms itself.
        .withDocumentExporter(isPresented: $showsExporter, contentType: .data, documentURL: exportURL)
        // The database's refusal, whenever the library hit one (load, save,
        // import), so a change that was not kept never passes unnoticed.
        .alert(String(localized: "Speichern nicht möglich", bundle: .module),
               isPresented: Binding(get: { library.lastError != nil }, set: { if !$0 { library.lastError = nil } })) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text(library.lastError ?? "")
        }
        .alert(String(localized: "Gerichte", bundle: .module), isPresented: $showsReport) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            Text(report)
        }
    }

    private var list: some View {
        List {
            Section {
                Text(library.managesBudget
                     ? String(localized: "Ein Gericht, eine Person, \(library.budget) Minuten", bundle: .module)
                     : String(localized: "Ein Gericht, eine Person, ganz entspannt", bundle: .module))
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(KitchenDishCollection.shown(managesTime: library.managesBudget), id: \.self) { collection in
                            let isOn = filter == collection.filter
                            Button {
                                filter = isOn ? KitchenDishFilter() : collection.filter
                            } label: {
                                Text(collection.chipTitle)
                                    .font(.footnote)
                                    .fontWeight(isOn ? .semibold : .regular)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .foregroundStyle(isOn ? Color.white : Palette.title(colorScheme))
                                    .background(Capsule().fill(isOn ? Palette.accent(colorScheme) : Palette.card(colorScheme)))
                                    .overlay(Capsule().stroke(Palette.accentText(colorScheme).opacity(isOn ? 0 : 0.3), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                        ForEach(collections.collections, id: \.id) { collection in
                            let isOn = filter == collection.filter
                            Button {
                                filter = isOn ? KitchenDishFilter() : collection.filter
                            } label: {
                                Text(collection.name)
                                    .font(.footnote)
                                    .fontWeight(isOn ? .semibold : .regular)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .foregroundStyle(isOn ? Color.white : Palette.title(colorScheme))
                                    .background(Capsule().fill(isOn ? Palette.accent(colorScheme) : Palette.card(colorScheme)))
                                    .overlay(Capsule().stroke(Palette.accentText(colorScheme).opacity(isOn ? 0 : 0.3), lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            if shownOwn.isEmpty && shownSamples.isEmpty {
                Section {
                    Text(String(localized: "Keine passenden Gerichte", bundle: .module))
                        .foregroundStyle(.secondary)
                }
            }
            if !shownOwn.isEmpty {
                Section(String(localized: "Meine Gerichte", bundle: .module)) {
                    let own = shownOwn
                    ForEach(own, id: \.id) { dish in
                        NavigationLink {
                            DishPlanView(library: library, dishID: dish.id)
                        } label: {
                            DishRow(library: library, dish: dish)
                        }
                    }
                    // Swiped away: asked first, as on the plan page. The
                    // examples cannot be deleted.
                    .onDelete { offsets in
                        dishToDelete = offsets.first.flatMap { own.indices.contains($0) ? own[$0].id : nil }
                        confirmsDeletion = dishToDelete != nil
                    }
                }
            }
            if !shownSamples.isEmpty {
            Section(String(localized: "Beispiele", bundle: .module)) {
                ForEach(shownSamples, id: \.id) { dish in
                    NavigationLink {
                        DishPlanView(library: library, dishID: dish.id)
                    } label: {
                        DishRow(library: library, dish: dish)
                    }
                }
            }
            }
        }
        .scrollContentBackground(.hidden)
        .alert(String(localized: "Gericht löschen?", bundle: .module), isPresented: $confirmsDeletion) {
            Button(String(localized: "Löschen", bundle: .module), role: .destructive) {
                if let id = dishToDelete { library.delete(id: id) }
                dishToDelete = nil
            }
            Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { dishToDelete = nil }
        }
    }
}

/// A dish in the list: its name, its components and how it fares.
struct DishRow: View {
    let library: CookLibrary
    let dish: KitchenDish
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(dish.name)
                .font(.headline)
                .foregroundStyle(Palette.title(colorScheme))
            if !dish.components.isEmpty {
                Text(dish.components.joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(Palette.subtitle(colorScheme))
                    .lineLimit(2)
            }
            if let plan = library.plan(for: dish), !library.managesBudget {
                Text(String(localized: "\(plan.dish.tasks.count) Schritte", bundle: .module))
                    .font(.caption)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            } else if let plan = library.plan(for: dish) {
                Text(plan.verdict)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(plan.fits ? Palette.good(colorScheme) : Palette.danger(colorScheme))
            } else if let failure = library.failure(for: dish) {
                Text(failure)
                    .font(.caption)
                    .foregroundStyle(Palette.danger(colorScheme))
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

/// Budget and kitchen, as on the iPhone.
struct KitchenSettingsView: View {
    let library: CookLibrary
    @Environment(\.dismiss) var dismiss
    @Environment(\.scenePhase) var scenePhase
    /// Whether Android allows exact alarms; read again on coming back from
    /// its settings page.
    @State var exactReminders = ExactReminders.areExact
    @State var pro = CookPro.shared

    var body: some View {
        NavigationStack {
            Form {
                if pro.storeVisible {
                    CookProSection()
                }
                OtherAppsSection(current: .cookPlanner)
                Section {
                    Toggle(String(localized: "Zeitbudget verwalten", bundle: .module),
                           isOn: Binding(get: { library.managesBudget }, set: { library.managesBudget = $0 }))
                    if library.managesBudget {
                        Stepper(String(localized: "\(library.budget) Minuten", bundle: .module),
                                value: Binding(get: { library.budget }, set: { library.budget = $0 }),
                                in: 10...180, step: 5)
                    }
                } header: {
                    Text(String(localized: "Zeitbudget", bundle: .module))
                } footer: {
                    Text(library.managesBudget
                         ? String(localized: "Jedes Gericht wird gegen das Budget geplant, der Kochmodus bietet Challenge, Training und Entspannt.", bundle: .module)
                         : String(localized: "Ohne Zeitbudget entfallen Minuten, Prognosen und die Uhr: Die Schritte kommen der Reihe nach, gekocht wird entspannt. Topf und Ofen behalten ihre Zeit.", bundle: .module))
                }
                Section(String(localized: "Küche", bundle: .module)) {
                    Stepper(String(localized: "Platten: \(library.burners)", bundle: .module),
                            value: Binding(get: { library.burners }, set: { library.burners = $0 }),
                            in: 1...8)
                    Stepper(String(localized: "Öfen: \(library.ovens)", bundle: .module),
                            value: Binding(get: { library.ovens }, set: { library.ovens = $0 }),
                            in: 0...3)
                    Text(String(localized: "Vor jedem Ofenschritt heizt der Plan den Ofen 15 Minuten vor. Braucht ein Gericht den Ofen gleich, wird er vor dem Kochen eingeschaltet; diese Minuten zählen nicht zur Kochzeit.", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                // Step reminders come as alarms; to the minute only where
                // Android allows exact alarms (from Android 14 on it starts off).
                if ExactReminders.canAskForExact {
                    Section {
                        Button {
                            _ = ExactReminders.openExactSettings()
                        } label: {
                            HStack {
                                Text(String(localized: "Auf die Minute", bundle: .module))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(exactReminders ? String(localized: "Erlaubt", bundle: .module)
                                                    : String(localized: "Nicht erlaubt", bundle: .module))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } header: {
                        Text(String(localized: "Erinnerungen", bundle: .module))
                    } footer: {
                        Text(exactReminders
                             ? String(localized: "Erinnerungen kommen zur geplanten Minute, auch wenn das Telefon ruht.", bundle: .module)
                             : String(localized: "Ohne diese Erlaubnis zeigt Android eine Erinnerung manchmal einige Minuten später, wenn das Telefon ruht. Tippe hier und erlaube „Alarme & Erinnerungen“.", bundle: .module))
                    }
                }
                // The website's pages, in the app's language, in the browser —
                // as BakePlanner has them. Privacy policy and legal notice have
                // to be reachable from inside the app.
                Section {
                    helpLink(String(localized: "Benutzerhandbuch", bundle: .module), systemImage: "book", url: HelpLinks.cookPlannerAndroidManual)
                    helpLink(String(localized: "Hilfe und Kontakt", bundle: .module), systemImage: "questionmark.circle", url: HelpLinks.cookPlannerSupport)
                    helpLink(String(localized: "Datenschutzerklärung", bundle: .module), systemImage: "lock", url: HelpLinks.cookPlannerPrivacy)
                    helpLink(String(localized: "Impressum", bundle: .module), systemImage: "building.columns", url: HelpLinks.imprint)
                    SupportIDRow()
                    VersionRow()
                } header: {
                    Text(String(localized: "Hilfe", bundle: .module))
                } footer: {
                    Text(String(localized: "Öffnet die Seiten im Browser.", bundle: .module))
                }
            }
            .navigationTitle(String(localized: "Einstellungen", bundle: .module))
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { exactReminders = ExactReminders.areExact }
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
            }
        }
    }
}

extension KitchenDishCollection {
    /// The chip's name, as on the iPhone.
    var chipTitle: String {
        switch self {
        case .fits: String(localized: "Passt ins Budget", bundle: .module)
        case .quick: String(localized: "Schnell", bundle: .module)
        case .noOven: String(localized: "Ohne Ofen", bundle: .module)
        case .vegetarian: String(localized: "Vegetarisch", bundle: .module)
        case .vegan: String(localized: "Vegan", bundle: .module)
        case .seasonal: String(localized: "Saisonal", bundle: .module)
        case .favourites: String(localized: "Lieblinge", bundle: .module)
        case .never: String(localized: "Noch nie gekocht", bundle: .module)
        case .longAgo: String(localized: "Lange nicht gekocht", bundle: .module)
        }
    }
}
