//
//  ContentView.swift
//  BackPlaner
//
//  Created by Hans-Peter Müller on 08.02.24.
//
//  The root of the app: a tab bar with the four places a baker goes every
//  day — recipes, shopping lists, bake history, planned steps — each in its
//  own navigation stack, so a tab keeps its place when another is visited.
//  The calculators and the settings sit behind "Mehr" in the recipe list,
//  a new recipe behind "+". Until 2.2 the app opened on a menu of nine
//  cards; the tab bar is what the Android app had from the start and what
//  turned out to be the quicker way around.
//

import BakePlannerCore
import SwiftUI
import CoreData

/// The tabs of the root, in their order.
enum AppTab: Hashable {
    case recipes, shoppingLists, bakeHistory, scheduledSteps, pantry
}

struct ContentView: View {

    @State private var selectedTab = AppTab.recipes

    /// The recipe tab's stack. Pushed programmatically when the share
    /// extension hands a page over; the list's own links navigate by view.
    @State private var recipesPath = NavigationPath()
    @State private var recipeOpenRequest = RecipeOpenRequest.shared

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.scenePhase) private var scenePhase

    /// The last page handed over by the share extension and when: its deep
    /// link and the parked copy of the same address can both arrive within
    /// one launch, and the second must not start the import again.
    @State private var lastWebImportURL: URL?
    @State private var lastWebImportDate = Date.distantPast

    /// Shown once at launch when the store on disk could not be opened and
    /// the app runs on an empty one (see PersistenceController.loadError).
    @State private var showStoreError = PersistenceController.shared.loadError != nil

    /// Counts the ⌘F presses; the recipe list focuses its search field on
    /// each change.
    @State private var searchFocusRequest = 0

    /// The step the widget's "Verschieben" named, for the steps tab to open
    /// its shift sheet; a new token for every tap, also on the same step.
    @State private var shiftRequest: ScheduledStepShiftRequest?

    var manager:LocalNotificationManager = LocalNotificationManager()

    init() {
        manager.requestAuthorization()
    }

    var body: some View {

        // The tab titles come from their own table (Tabs.xcstrings): on the
        // iPad the tab bar shares the title bar with the toolbar, and the
        // French screen titles were too wide for both.
        TabView(selection: $selectedTab) {

            Tab(value: .recipes) {
                NavigationStack(path: $recipesPath) {
                    AllRecipesListView(searchFocusRequest: searchFocusRequest)
                        // The next planned step floats as a Liquid Glass
                        // bar over the bottom edge of the recipe list: the
                        // rows scroll underneath it, and the countdown stays
                        // in view. Only present while a step is ahead or
                        // just due. On the list, not the stack, so a recipe
                        // opened from the list is not covered by it.
                        .safeAreaBar(edge: .bottom) {
                            NextStepCardView {
                                selectedTab = .scheduledSteps
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 8)
                        }
                        .navigationDestination(for: MenuDestination.self) { destination in
                            MenuDestinationView(destination: destination)
                        }
                }
            } label: {
                Label { Text("Rezepte", tableName: "Tabs") } icon: { Image(systemName: "books.vertical.fill") }
            }

            Tab(value: .shoppingLists) {
                NavigationStack {
                    // Shopping lists are a Pro feature; locked, the tab offers Pro.
                    ProLockedScreen(.shoppingList) { ShoppingCartsView() }
                }
            } label: {
                Label { Text("Einkaufslisten", tableName: "Tabs") } icon: { Image(systemName: "cart.fill") }
            }

            Tab(value: .bakeHistory) {
                NavigationStack {
                    BakeHistoriesListView()
                }
            } label: {
                Label { Text("Backhistorie", tableName: "Tabs") } icon: { Image(systemName: "clock.arrow.circlepath") }
            }

            Tab(value: .scheduledSteps) {
                NavigationStack {
                    ScheduledTasksTabsView(shiftRequest: shiftRequest)
                }
            } label: {
                Label { Text("Zeitleiste", tableName: "Tabs") } icon: { Image(systemName: "calendar") }
            }

            // A place of its own rather than an entry in "Mehr": what is in
            // the house is looked at as often as the lists that fill it.
            // Last, so ⌘1–⌘4 keep their tabs. Pro; locked, it offers Pro.
            Tab(value: .pantry) {
                NavigationStack {
                    ProLockedScreen(.pantry) { PantryView() }
                }
            } label: {
                Label { Text("Vorrat", tableName: "Tabs") } icon: { Image(systemName: "shippingbox.fill") }
            }
        }
        // accentText, not accentBottom: the tab bar keeps the system's own
        // background, so the tint has to be light in dark mode, not dark.
        .tint(Theme.accentText)
        // The keyboard shortcuts (BakePlannerCommands) reach the window
        // that has the focus through this value.
        .focusedSceneValue(\.commandTarget, CommandTarget(
            showTab: { selectedTab = $0 },
            newRecipe: {
                selectedTab = .recipes
                recipesPath = NavigationPath([MenuDestination.newRecipe])
            },
            focusSearch: {
                selectedTab = .recipes
                recipesPath = NavigationPath()
                searchFocusRequest += 1
            },
            settings: {
                selectedTab = .recipes
                recipesPath = NavigationPath([MenuDestination.settings])
            }
        ))
        // The widget's deep link goes straight to the planned steps; the
        // share extension's carries a page address for the web import.
        .onOpenURL { url in
            if let stepID = PlanSnapshot.shiftStepID(from: url) {
                selectedTab = .scheduledSteps
                shiftRequest = ScheduledStepShiftRequest(stepID: stepID)
            } else if url == PlanSnapshot.scheduledStepsURL {
                selectedTab = .scheduledSteps
            } else if let recipeID = RecipeDeepLink.recipeID(from: url) {
                // Spotlight (OpenRecipeIntent) and links to a recipe.
                selectedTab = .recipes
                recipesPath = NavigationPath([MenuDestination.recipe(id: recipeID)])
            } else if let pageURL = PendingWebImport.url(fromDeepLink: url) {
                // The same address is parked in the App Group; take it so it
                // does not start a second import on the next activation. Only
                // then did the link come from the share extension: any web
                // page can open bakeplanner://import-web, and its address is
                // only filled in — the analysis, and with it a cloud import
                // of the month's allowance, waits for a tap.
                let fromShareSheet = PendingWebImport.takePending() == pageURL
                beginWebImport(of: pageURL, startsAutomatically: fromShareSheet)
            }
        }
        // Spotlight: OpenRecipeIntent asks for a recipe.
        .onChange(of: recipeOpenRequest.recipeID, initial: true) { _, id in
            guard let id else { return }
            recipeOpenRequest.recipeID = nil
            selectedTab = .recipes
            recipesPath = NavigationPath([MenuDestination.recipe(id: id)])
        }
        // The share extension may have been unable to open the app; the
        // address it parked is collected when the app comes forward.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active, let pageURL = PendingWebImport.takePending() {
                beginWebImport(of: pageURL)
            }
        }
        .alert("Rezepte konnten nicht geladen werden", isPresented: $showStoreError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("BakePlanner konnte seinen Datenspeicher nicht öffnen und läuft vorübergehend ohne Deine Rezepte, Pläne und Einkaufslisten. Was Du jetzt anlegst, wird nicht gespeichert. Deine Daten bleiben erhalten: Prüfe, ob auf dem Gerät genug Speicher frei ist, und starte die App neu.")
        }
        .environmentObject(RecipeModel())
        .environmentObject(RecipeFBModel())
    }

    /// Opens the web import on `pageURL` in the recipe tab, replacing
    /// whatever was on screen there. Sharing the same page again later
    /// starts a fresh import; only the echo of the same hand-off within a
    /// few seconds is dropped.
    private func beginWebImport(of pageURL: URL, startsAutomatically: Bool = true) {
        if pageURL == lastWebImportURL, Date().timeIntervalSince(lastWebImportDate) < 5 { return }
        lastWebImportURL = pageURL
        lastWebImportDate = Date()
        AppLog.recipeImport.info("Web import handed over from the share sheet: \(pageURL.absoluteString, privacy: .private)")
        selectedTab = .recipes
        recipesPath = NavigationPath([MenuDestination.webImport(pageURL, handoff: UUID(),
                                                                startsAutomatically: startsAutomatically)])
    }
}

/// Where a screen reached from the recipe list leads: the entries of its
/// "Mehr" menu and "+", and the web import the share extension opens.
/// Named rather than positional so the entries can be reordered without
/// the destinations following along by accident.
enum MenuDestination: Hashable {
    case newRecipe
    case doughTemperature
    case flourSubstitution
    case starterYield
    case doughWeightFromTin
    case coldProof
    case settings
    /// Not a menu entry: reached through the share extension, with the page
    /// to import. The hand-off id makes every share a new screen, so the
    /// same page shared twice is analysed twice instead of being ignored.
    case webImport(URL, handoff: UUID, startsAutomatically: Bool)
    /// Not a menu entry either: a recipe opened from Spotlight or a link,
    /// by its id (`Recipe.reminderId`).
    case recipe(id: String)
    /// "Planen ab …" on a row of the recipe list under "Fertig bis": the
    /// page opens with the plan sheet; the start is in GlobalVariables.dateTimePicker.
    case planRecipe(id: String)
    /// What is in the house; a tab of its own since 23 Nov 2026, kept as a
    /// destination for links into the recipe tab.
    case pantry
    /// "Rechner" in the "Mehr" menu: the five calculators on one page.
    case calculators
    /// "Backtag planen" in the "Mehr" menu: several breads before one finish.
    case bakingDay
}

/// The screen behind a `MenuDestination`.
struct MenuDestinationView: View {
    let destination: MenuDestination

    var body: some View {
        switch destination {
        case .newRecipe:         AddNewRecipeDataView()
        case .doughTemperature:  DoughTemperatureCalculatorView()
        case .flourSubstitution: FlourSubstitutionCalculatorView()
        case .starterYield:      StarterYieldCalculatorView()
        case .doughWeightFromTin: DoughWeightFromTinView()
        case .coldProof:         ColdProofCalculatorView()
        case .settings:          SettingsView()
        case .webImport(let pageURL, let handoff, let startsAutomatically):
            // Without an explicit identity the stack keeps the previous
            // import screen's state when one hand-off replaces another, and
            // the new address is never analysed.
            RecipeWebImportView(initialURL: pageURL, startsAutomatically: startsAutomatically).id(handoff)
        // A fresh page per recipe: a link to another recipe must not keep
        // the page state of the one shown before.
        case .recipe(let id):
            LinkedRecipeView(recipeID: id).id(id)
        case .planRecipe(let id):
            LinkedRecipeView(recipeID: id, startsInBakingView: true).id(id)
        case .pantry:
            ProLockedScreen(.pantry) { PantryView() }
        case .calculators:
            CalculatorsView()
        case .bakingDay:
            ProLockedScreen(.bakingDay) { BakingDayPlannerView() }
        }
    }
}

/// The page of the recipe a link names, or a word when it is gone.
struct LinkedRecipeView: View {
    let recipeID: String
    var startsInBakingView = false

    var body: some View {
        if let recipe = try? RecipeLookup.recipe(withID: recipeID) {
            RecipePageView(recipe: recipe, startsInBakingView: startsInBakingView)
        } else {
            ContentUnavailableView("Rezept nicht gefunden", systemImage: "magnifyingglass",
                                   description: Text("Das Rezept gibt es nicht mehr oder es ist noch nicht auf diesem Gerät angekommen."))
        }
    }
}

/// The calculators, used now and then: one page behind "Mehr" → "Rechner"
/// instead of four entries in the menu. The links carry their screens
/// themselves: the page is pushed with `navigationDestination(item:)` from
/// the recipe list, and a value link would land in the path underneath it,
/// so the calculator opened behind the list.
struct CalculatorsView: View {
    var body: some View {
        List {
            NavigationLink {
                MenuDestinationView(destination: MenuDestination.doughTemperature)
            } label: {
                Label("Teigtemperatur", systemImage: "thermometer.medium")
            }
            .accessibilityIdentifier("calculators.doughTemperature")
            NavigationLink {
                MenuDestinationView(destination: MenuDestination.flourSubstitution)
            } label: {
                Label("Mehl ersetzen", systemImage: "arrow.left.arrow.right.circle")
            }
            .accessibilityIdentifier("calculators.flourSubstitution")
            NavigationLink {
                MenuDestinationView(destination: MenuDestination.starterYield)
            } label: {
                Label("Anstellgut-TA", systemImage: "drop.circle")
            }
            .accessibilityIdentifier("calculators.starterYield")
            NavigationLink {
                MenuDestinationView(destination: MenuDestination.doughWeightFromTin)
            } label: {
                Label("Teigeinlage", systemImage: "scalemass")
            }
            .accessibilityIdentifier("calculators.doughWeightFromTin")
            NavigationLink {
                MenuDestinationView(destination: MenuDestination.coldProof)
            } label: {
                Label("Kühlgare", systemImage: "snowflake")
            }
            .accessibilityIdentifier("calculators.coldProof")
        }
        .navigationTitle("Rechner")
    }
}
