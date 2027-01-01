import BakePlannerCore
import SkipKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ContentView: View {
    @State var model = AppModel()
    @State var pro = BakePro.shared
    /// The device's language (or the one chosen for the app in Android's
    /// settings). The app speaks it when BakePlanner has it, else English
    /// (AppSettings.appLocale): all views get that locale, and so does the
    /// package — Swift's Locale.current does not follow the device on
    /// Android — for generated plan steps, plan hints and dates.
    @Environment(\.locale) var locale
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        // Read here, so a locked control's request reaches this view at
        // once (through the binding alone the sheet came only with the next
        // redraw, and without the feature it was asked for).
        let showsOffer = pro.showsOffer
        let offered = pro.offer
        TabView {
            NavigationStack {
                RecipeListView(model: model)
            }
            .tabItem {
                Label("Rezepte", systemImage: "list.bullet")
            }

            NavigationStack {
                ProLockedScreen(feature: .shoppingList) {
                    ShoppingListsView(model: model)
                }
            }
            .tabItem {
                // Short: with five tabs Material's bar broke "Einkaufslisten"
                // after "Einkaufsliste". The screen keeps the long title.
                Label("Einkauf", systemImage: "cart")
            }

            NavigationStack {
                BakeHistoryView(model: model)
            }
            .tabItem {
                // Skip has no clock symbol (it drew a warning triangle).
                Label("Backhistorie", systemImage: "checkmark.circle")
            }

            NavigationStack {
                PlanTimelineView(model: model)
            }
            .tabItem {
                Label("Zeitleiste", systemImage: "calendar")
            }

            // A tab of its own, as on the iPhone since 23 Nov 2026: what is
            // in the house, last so the order of the other four stays.
            // "shippingbox" is a symbolset in Module.xcassets (Skip has none).
            NavigationStack {
                ProLockedScreen(feature: .pantry) {
                    PantryView(model: model, showsDone: false)
                }
            }
            .tabItem {
                Label("Vorrat", systemImage: "shippingbox")
            }
        }
        // The iPhone's look: the brown accent on every control. Nunito comes
        // from the Material theme (Main.kt) and from AppFont (Theme.swift).
        .tint(Palette.accent(colorScheme))
        // Skip looks every text up in the environment's locale.
        .environment(\.locale, AppSettings.appLocale(forDevice: locale))
        .compactTextFields()
        // Coming to the foreground plans what is due on a rhythm, as on the
        // iPhone.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                // Purchases (a code redeemed in the Play Store) and the
                // switches read again.
                pro.start()
                // Plans that ended while the app was away are booked
                // against the pantry; the list's readings start over, as
                // time has moved on.
                model.reconcilePantry()
                model.clearListCaches()
                Task { await model.scheduleDueOccurrences() }
            }
        }
        .onChange(of: locale) { _, newLocale in
            let appLocale = AppSettings.appLocale(forDevice: newLocale)
            AppSettings.systemLocale = { appLocale }
            // Public recipes show the translation of the app's language.
            Task { await model.loadPublicRecipes() }
        }
        // Without Pro no "Fertig bis" narrows the list (it may have been
        // set before Pro was required).
        .onChange(of: pro.isUnlocked(.collections)) { _, open in
            if !open { model.finishBy = nil }
        }
        // The Pro page, whichever locked control asked for it.
        .appSheet(isPresented: Binding(get: { showsOffer }, set: { pro.showsOffer = $0 })) {
            ProPaywallView(highlighted: offered)
        }
        .task {
            let appLocale = AppSettings.appLocale(forDevice: locale)
            AppSettings.systemLocale = { appLocale }
            pro.start()
            model.load()
            model.loadShoppingLists()
            model.loadBakeHistory()
            model.loadScheduledSteps()
            // The reminders' alarms set again (a force stop takes them),
            // once taken over from WorkManager.
            await Reminders.startUp(steps: model.scheduledSteps.map(\.data),
                                    recipe: { model.plannedRecipeContent(of: $0) })
            model.loadPantry()
            model.reconcilePantry()
            await model.scheduleDueOccurrences()
            await model.loadPublicRecipes()
            // Pictures kept before the 200 KB limit, made small once.
            await model.fitStoredPictures()
        }
    }
}

/// The user's recipes by name, searchable, with the import of a backup file.
struct RecipeListView: View {
    let model: AppModel
    @State var searchText = ""
    /// Whether the search looks at the tags instead of the names, as the
    /// iPhone's search scopes "Name"/"Tags" do. SkipUI has no search scopes,
    /// so the choice sits in a row above the list.
    @State var searchesTags = false
    /// Only recipes rated this or better are listed; 0 lists all.
    @State var minimumRating = 0
    @State var showsPicker = false
    @State var pickedURL: URL?
    @State var pickedName: String?
    @State var pickedType: String?
    /// The recipe waiting for the user to confirm its removal. Kept apart
    /// from the dialog's visibility: closing the dialog — which Android does
    /// before running the chosen button — must not forget which recipe.
    @State var recipeToDelete: StoredRecipe?
    @State var confirmsDeletion = false
    @State var createsRecipe = false
    @State var importsFromWeb = false
    /// The page another app shared, for the web import it opens.
    @State var sharedAddress: String?
    @State var importsFromPhotos = false
    @State var importsFromText = false
    /// The recipe text another app shared, for the text import it opens.
    @State var sharedText: String?
    /// A recipe read from a web page or from photos, waiting for the editor. Kept apart
    /// from the editor's visibility, as the dialogs' data is.
    @State var importedRecipe: RecipeExportData?
    @State var importNotice: Text?
    @State var editsImportedRecipe = false
    @State var recipesToExport: [String]?
    /// Whether the export carries the bake history: always for the full
    /// backup, as chosen for a selection.
    @State var exportIncludesBakeHistory = true
    @State var exportsRecipes = false
    @State var showsSettings = false
    /// "Mehr" → "Rechner": the page with the four calculators.
    @State var showsCalculators = false
    @State var showsBakingDay = false
    /// The filter sheet, and the saved collection it opens for renaming.
    @State var showsFilter = false
    @State var renamingCollection: SavedRecipeCollection?
    @State var createsFromFormula = false
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            // Not ignoring the safe area here: the search field sits in the
            // area above the list, and a gradient reaching into it covered
            // the field (taps still went through, so one typed unseen).
            WarmBackdrop()

            if let loadError = model.loadError {
                VStack(spacing: 12) {
                    Text("Die Rezepte konnten nicht geladen werden.")
                    Text(verbatim: loadError)
                        .font(AppFont.caption)
                }
                .padding()
            } else if model.recipes.isEmpty && model.publicRecipes.isEmpty {
                VStack(spacing: 12) {
                    Text("Noch keine Rezepte")
                        .font(AppFont.title2)
                        .foregroundStyle(Palette.accent(colorScheme))
                    Text("Importiere eine Sicherungsdatei, die Du auf einem anderen Gerät über „Rezepte exportieren“ erzeugt hast.")
                        .multilineTextAlignment(.center)
                    Button("Rezepte importieren") {
                        showsPicker = true
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.accent(colorScheme))
                }
                .padding()
            } else {
                List {
                    if model.showsPublicRecipes || model.showsOwnPublishedRecipes, model.publicRecipesError != nil {
                        Text("Die öffentlichen Rezepte konnten nicht geladen werden. Zum erneuten Versuch die Liste herunterziehen.")
                            .font(AppFont.caption)
                            .foregroundStyle(Color.red)
                    }
                    sourceChips
                    collectionChips
                    filterRow
                    if readingsPending {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    }
                    let rows = listedRows
                    if rows.isEmpty && !readingsPending {
                        Text("Keine passenden Rezepte")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(rows) { listed in
                        NavigationLink {
                            RecipeListDestination(model: model, row: listed.row)
                        } label: {
                            RecipeListLabel(model: model, row: listed.row, note: note(for: listed.row), depth: listed.depth)
                        }
                        // Only the own recipes can be deleted here.
                        .deleteDisabled(!listed.row.isLocal)
                    }
                    .onDelete { offsets in
                        if let index = offsets.first, rows.indices.contains(index), case .local(let recipe) = rows[index].row {
                            recipeToDelete = recipe
                        } else {
                            recipeToDelete = nil
                        }
                        confirmsDeletion = recipeToDelete != nil
                    }
                }
                .scrollContentBackground(.hidden)
                .searchable(text: $searchText, prompt: Text("Rezept suchen"))
                .refreshable {
                    model.load()
                    await model.loadPublicRecipes()
                }
                // The filters' readings, worked out in the background. A
                // moment's wait once some are there, so turning through the
                // "Fertig bis" picker does not plan every recipe per step.
                .task(id: readingsKey) {
                    let needs = readingsNeeds
                    guard !needs.isEmpty else { return }
                    if model.listReadings.needs == needs {
                        try? await Task.sleep(for: .milliseconds(300))
                        if Task.isCancelled { return }
                    }
                    await model.refreshListReadings(key: readingsKey, needs: needs)
                }
            }
        }
        .navigationTitle("Rezepte")
        // Inline, not Material's tall large-title bar: the header took a
        // third of the screen above the list, as on the other tabs.
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Android shows two items of the bar and drops further ones, so
            // reading and writing backups and the settings share one menu.
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Einstellungen") {
                        showsSettings = true
                    }
                    Button("Rezepte importieren") {
                        showsPicker = true
                    }
                    // With every recipe ticked this is the full backup.
                    Button("Rezepte exportieren") {
                        exportsRecipes = true
                    }
                    .disabled(model.recipes.isEmpty)
                    Button(BakePro.shared.title(String(localized: "Backtag planen", bundle: .module), for: .bakingDay)) {
                        proGated(.bakingDay) { showsBakingDay = true }
                    }
                    .disabled(model.recipes.isEmpty)
                    // The four calculators on one page, as on the iPhone.
                    Button("Rechner") {
                        showsCalculators = true
                    }
                } label: {
                    Text("Mehr")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Von Hand") {
                        createsRecipe = true
                    }
                    Button(BakePro.shared.title(String(localized: "Nach Bäckerprozent", bundle: .module), for: .bakersFormula)) {
                        proGated(.bakersFormula) { createsFromFormula = true }
                    }
                    Button("Von einer Internetseite") {
                        importsFromWeb = true
                    }
                    Button("Aus Fotos") {
                        importsFromPhotos = true
                    }
                    Button("Aus Text") {
                        sharedText = nil
                        importsFromText = true
                    }
                } label: {
                    Label("Neues Rezept", systemImage: "plus")
                }
            }
        }
        .recipeFileExporter(model: model, recipeIDs: $recipesToExport, fileName: AppModel.backupFileName,
                            includesBakeHistory: exportIncludesBakeHistory)
        .appSheet(isPresented: $exportsRecipes) {
            NavigationStack {
                RecipeExportSelectionView(model: model) { ids, history in
                    exportIncludesBakeHistory = history
                    // After the sheet has gone, so the system's "save as"
                    // does not open over it.
                    Task {
                        try? await Task.sleep(for: .milliseconds(400))
                        recipesToExport = ids
                    }
                }
            }
        }
        .appSheet(isPresented: $showsSettings) {
            NavigationStack {
                SettingsView(model: model)
            }
        }
        .appSheet(isPresented: $showsCalculators) {
            NavigationStack {
                CalculatorListView()
            }
        }
        .appSheet(isPresented: $showsBakingDay) {
            NavigationStack {
                BakingDayPlannerView(model: model)
            }
        }
        .appSheet(isPresented: $showsFilter) {
            NavigationStack {
                RecipeFilterSheet(model: model, renaming: renamingCollection)
            }
        }
        .appSheet(isPresented: $importsFromWeb) {
            NavigationStack {
                WebRecipeImportView(model: model, onImport: receiveImport, initialAddress: sharedAddress)
            }
        }
        // A page shared from the browser opens the web import with it, a
        // selected text the text import: while the app runs, and when the
        // share started the app (it then waits until this view is here).
        .task {
            AppModel.current = model
            SharedImport.shared.setHandler { kind in
                switch kind {
                case .page(let url):
                    sharedAddress = url.absoluteString
                    importsFromWeb = true
                case .text(let text):
                    sharedText = text
                    importsFromText = true
                }
            }
        }
        .appSheet(isPresented: $importsFromPhotos) {
            NavigationStack {
                PhotoRecipeImportView(model: model, onImport: receiveImport)
            }
        }
        .appSheet(isPresented: $importsFromText) {
            NavigationStack {
                TextRecipeImportView(model: model, onImport: receiveImport, initialText: sharedText)
            }
        }
        .appSheet(isPresented: $editsImportedRecipe) {
            if let importedRecipe {
                NavigationStack {
                    RecipeEditor(original: nil, template: importedRecipe, notice: importNotice) { _, content in
                        model.add(content)
                    }
                }
            }
        }
        .appSheet(isPresented: $createsRecipe) {
            NavigationStack {
                RecipeEditor(original: nil) { _, content in
                    model.add(content)
                }
            }
        }
        .appSheet(isPresented: $createsFromFormula) {
            NavigationStack {
                // The recipe in grams goes to the editor once this sheet has
                // gone, the way an import does.
                BakersFormulaView { content in
                    receiveImport(content, nil)
                }
            }
        }
        .withDocumentPicker(isPresented: $showsPicker,
                            allowedContentTypes: [.json],
                            selectedDocumentURL: $pickedURL,
                            selectedFilename: $pickedName,
                            selectedFileMimeType: $pickedType)
        .onChange(of: pickedURL) { _, url in
            guard let url else { return }
            pickedURL = nil
            model.importFile(at: url)
        }
        .alert("Rezept löschen?", isPresented: $confirmsDeletion) {
            Button("Löschen", role: .destructive) {
                if let recipe = recipeToDelete {
                    model.delete(id: recipe.id)
                }
                recipeToDelete = nil
            }
            Button("Abbrechen", role: .cancel) {
                recipeToDelete = nil
            }
        } message: {
            Text(verbatim: recipeToDelete?.content.name ?? "")
        }
        .alert(importTitle, isPresented: showsImportOutcome) {
            Button {
                model.importOutcome = nil
            } label: {
                Text(verbatim: "OK")
            }
        } message: {
            if case .failed(let reason) = model.importOutcome {
                Text(verbatim: reason)
            } else if let skipped = model.importSkippedNote {
                Text(verbatim: skipped)
            }
        }
    }

    /// Takes an imported recipe from the web or photo import and opens the
    /// editor with it once the import's sheet has gone.
    private func receiveImport(_ content: RecipeExportData, _ notice: Text?) {
        importedRecipe = content
        importNotice = notice
        Task {
            try? await Task.sleep(for: .milliseconds(400))
            editsImportedRecipe = true
        }
    }

    /// The iPhone's three filter chips: the own recipes on the device, the
    /// public ones published from this account, the public ones of everyone
    /// else. Independent switches, so any combination is possible; their
    /// state is kept under the iPhone's settings keys. Text only: SkipUI
    /// draws neither "globe" nor "person.crop.circle".
    private var sourceChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                sourceChip("Lokal", isOn: model.showsLocalRecipes) { model.showsLocalRecipes.toggle() }
                sourceChip("Von mir veröffentlicht", isOn: model.showsOwnPublishedRecipes) { model.showsOwnPublishedRecipes.toggle() }
                sourceChip("Öffentlich", isOn: model.showsPublicRecipes) { model.showsPublicRecipes.toggle() }
            }
            .padding(.vertical, 2)
        }
        .listRowBackground(Color.clear)
    }

    /// The preset collections as chips — each sets the facets that make it
    /// and clears the rest, a second tap clears — the chosen "Fertig bis",
    /// and the person's saved collections; a long press renames or removes
    /// a saved one.
    private var collectionChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if BakePro.shared.isUnlocked(.collections), let finishBy = model.finishBy {
                    chip(Text("Fertig bis \(RecipeFacetText.finish(finishBy))"), isOn: true) {
                        renamingCollection = nil
                        showsFilter = true
                    }
                }
                // The pantry collections only once the pantry has anything.
                ForEach(RecipeCollection.allCases.filter { !RecipeCollection.pantryCollections.contains($0) || !model.pantryItems.isEmpty }, id: \.rawValue) { collection in
                    chip(Text(RecipeFacetText.collection(collection)), isOn: model.facetFilter == collection.filter) {
                        model.toggleCollection(collection)
                    }
                }
                ForEach(BakePro.shared.isUnlocked(.collections) ? model.savedCollections : [], id: \.id) { saved in
                    chip(Text(verbatim: saved.name), isOn: model.facetFilter == saved.filter) {
                        model.toggleSavedCollection(saved)
                    }
                    .contextMenu {
                        Button("Umbenennen") {
                            renamingCollection = saved
                            showsFilter = true
                        }
                        Button("Löschen", role: .destructive) {
                            model.removeCollection(saved.id)
                        }
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .listRowBackground(Color.clear)
    }

    private func chip(_ title: Text, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            title
                .font(AppFont.subheadline)
                .lineLimit(1)
                .foregroundStyle(isOn ? Color.white : Color.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(isOn ? Palette.accent(colorScheme) : Palette.card(colorScheme)))
        }
        .buttonStyle(.plain)
    }

    /// The line under a row's name: under "Fertig bis" when to start, under
    /// "Vorrat aufbrauchen" what the recipe uses up.
    private func note(for row: Row) -> Text? {
        if model.finishBy != nil, let outcome = model.listReadings.finish[row.id] {
            let time = PlanText.time(outcome.start)
            var text: String
            if Calendar.current.isDateInToday(outcome.start) {
                text = String(localized: "Start heute \(time)", bundle: .module)
            } else if Calendar.current.isDateInTomorrow(outcome.start) {
                text = String(localized: "Start morgen \(time)", bundle: .module)
            } else {
                text = String(localized: "Start \(PlanText.day(outcome.start)), \(time)", bundle: .module)
            }
            if outcome.hasNightSteps {
                text += " · " + String(localized: "Schritte in der Nacht", bundle: .module)
            }
            return Text(verbatim: text)
        }
        if model.facetFilter.useUpOnly, let use = model.listReadings.useUp[row.id]?.first {
            let amount = PantryMatcher.baseText(use.usedBase, counted: use.item.isCounted, locale: AppSettings.locale)
            let day = ShoppingListText.date(use.item.bestBefore ?? Date())
            return Text("Verbraucht \(amount) \(use.item.name), haltbar bis \(day)")
        }
        return nil
    }

    private func sourceChip(_ title: LocalizedStringKey, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(AppFont.subheadline)
                .lineLimit(1)
                .foregroundStyle(isOn ? Color.white : Color.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(isOn ? Palette.accent(colorScheme) : Palette.card(colorScheme)))
        }
        .buttonStyle(.plain)
    }

    /// Where the search looks, and the least rating listed — the iPhone's
    /// search scopes and its filter menu, as one row above the recipes.
    private var filterRow: some View {
        HStack(spacing: 12) {
            Picker("Suchen in", selection: $searchesTags) {
                Text("Name").tag(false)
                Text("Tags").tag(true)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            Menu {
                Button("Alle Bewertungen") {
                    minimumRating = 0
                }
                // An array, not 1...5: Skip's ForEach over a ClosedRange hands
                // out range indices, and casting them to Int crashed the app.
                ForEach([1, 2, 3, 4, 5], id: \.self) { stars in
                    Button {
                        minimumRating = stars
                    } label: {
                        Text("\(stars) Sterne und mehr")
                    }
                }
                Divider()
                Button(model.showsVariantRecipes ? LocalizedStringKey("Varianten ausblenden") : LocalizedStringKey("Varianten anzeigen")) {
                    model.showsVariantRecipes.toggle()
                }
                Divider()
                // The facets, "Fertig bis" and the saved collections, as a
                // sheet: a menu holds no pickers on Android.
                Button("Filter …") {
                    renamingCollection = nil
                    showsFilter = true
                }
            } label: {
                // Skip draws "star.fill" but not the outlined "star" (it would
                // show a warning triangle), nor the iPhone's filter symbol; the
                // colour says whether a filter is on.
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                    if minimumRating > 0 {
                        Text(verbatim: "\(minimumRating)+")
                    }
                }
                .foregroundStyle(minimumRating > 0 || !model.showsVariantRecipes || model.facetFilter.isActive || model.finishBy != nil
                                 ? Palette.accent(colorScheme) : Color.secondary)
                .accessibilityLabel(Text("Nach Bewertung filtern"))
            }
        }
    }

    /// One line of the list: an own recipe or a public one.
    enum Row: Identifiable {
        case local(StoredRecipe)
        case shared(RecipeFB)

        var id: String {
            switch self {
            case .local(let recipe): return "local:" + recipe.id
            case .shared(let recipe): return "public:" + (recipe.id ?? "")
            }
        }

        var name: String {
            switch self {
            case .local(let recipe): return recipe.content.name
            case .shared(let recipe): return recipe.name
            }
        }

        var tags: [String] {
            switch self {
            case .local(let recipe): return recipe.content.tags
            case .shared(let recipe): return recipe.tags
            }
        }

        var rating: Int {
            switch self {
            case .local(let recipe): return recipe.content.rating
            case .shared(let recipe): return recipe.rating
            }
        }

        var isLocal: Bool {
            if case .local = self { return true }
            return false
        }

        /// The recipe as plain content, for the package's readings.
        var content: RecipeExportData {
            switch self {
            case .local(let recipe): return recipe.content
            case .shared(let recipe): return RecipeExportData(recipeFB: recipe, imageData: nil)
            }
        }
    }

    /// Own and public recipes together, as the settings choose, by name —
    /// as on the iPhone.
    private var filteredRows: [Row] {
        var rows: [Row] = []
        if model.showsLocalRecipes {
            rows += model.recipes
                .filter { model.showsVariantRecipes || $0.originID == nil }
                .map { Row.local($0) }
        }
        // A public recipe answers to exactly one of the two cloud chips,
        // depending on who published it.
        rows += model.visiblePublicRecipes
            .filter { model.isOwn($0) ? model.showsOwnPublishedRecipes : model.showsPublicRecipes }
            .map { Row.shared($0) }
        if minimumRating > 0 {
            rows = rows.filter { $0.rating >= minimumRating }
        }
        let filter = model.facetFilter
        // The readings come from the background (`readingsKey`); until the
        // first ones for these filters are there, no row passes.
        let readings = model.listReadings
        let usable = readings.needs == readingsNeeds
        if filter.isActive {
            let histories = recipeHistories()
            rows = rows.filter { row in
                guard usable, let facets = readings.facets[row.id] else { return false }
                return filter.matches(facets, history: history(of: row, in: histories))
            }
        }
        if filter.pantryOnly {
            // The pantry at the recipe as stored; the facet filter itself
            // knows no pantry.
            rows = rows.filter { usable && readings.pantryComplete.contains($0.id) }
        }
        if filter.useUpOnly {
            rows = rows.filter { usable && readings.useUp[$0.id] != nil }
        }
        if model.finishBy != nil {
            rows = rows.filter { usable && readings.finish[$0.id] != nil }
        }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            if searchesTags {
                rows = rows.filter { row in row.tags.contains { $0.localizedCaseInsensitiveContains(query) } }
            } else {
                rows = rows.filter { $0.name.localizedCaseInsensitiveContains(query) }
            }
        }
        // Under "Vorrat aufbrauchen" the recipe that uses most of what runs
        // out soon comes first; under "Fertig bis" the one that must start
        // first.
        if filter.useUpOnly {
            return rows.sorted { a, b in
                let scoreA = PantryMatcher.useUpScore(readings.useUp[a.id] ?? [])
                let scoreB = PantryMatcher.useUpScore(readings.useUp[b.id] ?? [])
                if scoreA != scoreB { return scoreA > scoreB }
                return a.name.localizedStandardCompare(b.name) == .orderedAscending
            }
        }
        if model.finishBy != nil {
            return rows.sorted { a, b in
                let startA = readings.finish[a.id]?.start ?? Date.distantFuture
                let startB = readings.finish[b.id]?.start ?? Date.distantFuture
                if startA != startB { return startA < startB }
                return a.name.localizedStandardCompare(b.name) == .orderedAscending
            }
        }
        return rows.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// A row of the list and how far it is indented under its origin.
    struct ListedRow: Identifiable {
        let row: Row
        let depth: Int
        var id: String { row.id }
    }

    /// The rows as the list shows them. In the order by name, each own
    /// recipe is followed by its variants, indented — as on the iPhone and
    /// in the CremePlanner list; ordered by pantry use or by start, every
    /// row stays where that order puts it.
    private var listedRows: [ListedRow] {
        let rows = filteredRows
        guard !model.facetFilter.useUpOnly, model.finishBy == nil else {
            return rows.map { ListedRow(row: $0, depth: 0) }
        }
        var originOf = [String: String]()
        for row in rows {
            if case .local(let recipe) = row, let originID = recipe.originID {
                originOf[row.id] = "local:" + originID
            }
        }
        guard !originOf.isEmpty else { return rows.map { ListedRow(row: $0, depth: 0) } }
        var byID = [String: Row]()
        for row in rows where byID[row.id] == nil { byID[row.id] = row }
        return RecipeVariantFamily.listOrder(ids: rows.map { $0.id }, originOf: originOf).compactMap { entry in
            byID[entry.id].map { ListedRow(row: $0, depth: entry.depth) }
        }
    }

    /// How often and when the row's recipe was baked — own recipes only; a
    /// public recipe has no history here.
    private func history(of row: Row, in histories: [String: [Date]]) -> RecipeFacetFilter.History {
        switch row {
        case .local(let recipe):
            let dates = histories[recipe.id] ?? []
            return RecipeFacetFilter.History(count: dates.count, lastDate: dates.max(), rating: recipe.content.rating)
        case .shared(let recipe): return RecipeFacetFilter.History(count: 0, lastDate: nil, rating: recipe.rating)
        }
    }

    /// The dates each own recipe was baked, bakes still ahead left out —
    /// read once per list, not once per row.
    private func recipeHistories(now: Date = Date()) -> [String: [Date]] {
        var dates: [String: [Date]] = [:]
        for entry in model.bakeHistory where entry.date <= now {
            dates[entry.recipeID, default: []].append(entry.date)
        }
        return dates
    }

    /// Which readings the active filters need.
    private var readingsNeeds: ListReadings.Needs {
        let filter = model.facetFilter
        return ListReadings.Needs(facets: filter.isActive, finish: model.finishBy != nil,
                                  useUp: filter.useUpOnly, pantry: filter.pantryOnly)
    }

    /// What the readings are made for: a change asks for new ones.
    private var readingsKey: String {
        let needs = readingsNeeds
        return "\(model.listInputsRevision)|\(model.finishBy?.timeIntervalSince1970 ?? 0)|"
            + "\(needs.facets)\(needs.finish)\(needs.useUp)\(needs.pantry)"
    }

    /// Whether newer readings are being worked out for the active filters.
    private var readingsPending: Bool {
        !readingsNeeds.isEmpty && model.listReadings.key != readingsKey
    }

    private var showsImportOutcome: Binding<Bool> {
        Binding(get: { model.importOutcome != nil },
                set: { if !$0 { model.importOutcome = nil } })
    }

    private var importTitle: Text {
        switch model.importOutcome {
        case .imported(let count, let pantryItems, _):
            if pantryItems > 0 {
                return Text("Rezepte importiert: \(count), Posten im Vorrat ergänzt: \(pantryItems)")
            }
            return Text("Rezepte importiert: \(count)")
        case .failed, nil: return Text("Import fehlgeschlagen")
        }
    }
}

/// One recipe in the list: its picture small, name, rating, and its tags.
struct RecipeRow: View {
    let model: AppModel
    let recipe: StoredRecipe
    var note: Text? = nil
    /// How far the row stands under its origin: a variant listed under the
    /// recipe it came from is indented with an arrow, as in CremePlanner.
    var depth = 0
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        // Read so a picture that arrived redraws the row.
        let _ = model.thumbnailsLoaded
        HStack(spacing: 12) {
            if depth > 0 {
                // No arrow.turn.down.right symbol on Android: a glyph instead.
                Text(verbatim: "↳")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .padding(.leading, Double(min(depth, 3) - 1) * 18)
            }
            RowThumbnail(data: model.thumbnail(forRecipe: recipe.id))
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: recipe.content.name)
                    .font(AppFont.headline)
                if let note {
                    note
                        .font(AppFont.caption)
                        .foregroundStyle(Palette.accentText(colorScheme))
                }
                // Under its origin the indent says it; on its own the line does.
                if depth == 0, let originID = recipe.originID,
                   let origin = model.recipes.first(where: { $0.id == originID }) {
                    Text("Variante von „\(origin.content.name)“")
                        .font(AppFont.caption)
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 8) {
                    if recipe.content.rating > 0 {
                        Text(verbatim: String(repeating: "★", count: min(recipe.content.rating, 5)))
                            .foregroundStyle(.orange)
                    }
                    if !recipe.content.tags.isEmpty {
                        Text(verbatim: recipe.content.tags.joined(separator: ", "))
                            .font(AppFont.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }

    }
}

/// The small picture at the start of a list row, or a plain square
/// without one, so the names line up.
struct RowThumbnail: View {
    let data: Data?
    var edge = 48.0

    var body: some View {
        Group {
            #if canImport(UIKit) || os(Android)
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Color.gray.opacity(0.15)
            }
            #else
            Color.gray.opacity(0.15)
            #endif
        }
        .frame(width: edge, height: edge)
        .clipShape(RoundedRectangle(cornerRadius: edge / 6))
    }
}

/// The page a list entry opens. Its own view type, so the link's page is a
/// single view: Skip opened an own recipe as an empty page when the link's
/// page switched between the two kinds itself, and lost the back button
/// when the list entry switched between two links.
struct RecipeListDestination: View {
    let model: AppModel
    let row: RecipeListView.Row

    var body: some View {
        switch row {
        case .local(let recipe):
            RecipeDetailView(model: model, recipeID: recipe.id)
        case .shared(let recipe):
            PublicRecipeDetailView(model: model, recipe: recipe)
        }
    }
}

/// A list entry's line, for either kind of recipe.
struct RecipeListLabel: View {
    let model: AppModel
    let row: RecipeListView.Row
    /// A line under the name the list adds: the start under "Fertig bis",
    /// the use under "Vorrat aufbrauchen".
    var note: Text? = nil
    /// How far the row stands under its origin; 0 for a recipe of its own.
    var depth = 0

    var body: some View {
        switch row {
        case .local(let recipe):
            RecipeRow(model: model, recipe: recipe, note: note, depth: depth)
        case .shared(let recipe):
            PublicRecipeRow(model: model, recipe: recipe, note: note)
        }
    }
}

/// One public recipe in the list: its picture small (loaded as the row
/// appears), name, tags, and that it is public.
struct PublicRecipeRow: View {
    let model: AppModel
    let recipe: RecipeFB
    var note: Text? = nil
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        // Read so a picture that arrived redraws the row.
        let _ = model.thumbnailsLoaded
        HStack(spacing: 12) {
            RowThumbnail(data: model.publicThumbnail(of: recipe))
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: recipe.name)
                    .font(AppFont.headline)
                if let note {
                    note
                        .font(AppFont.caption)
                        .foregroundStyle(Palette.accentText(colorScheme))
                }
                HStack(spacing: 8) {
                    // Which chip the row answers to.
                    (model.isOwn(recipe) ? Text("Von mir veröffentlicht") : Text("Öffentlich"))
                        .font(AppFont.caption)
                        .foregroundStyle(.secondary)
                    if !recipe.tags.isEmpty {
                        Text(verbatim: recipe.tags.joined(separator: ", "))
                            .font(AppFont.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

/// The colours of BakePlanner on iOS (Theme.swift in the iOS app): warm
/// flour and crust tones, darker at night.
enum Palette {
    static func backgroundTop(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.16, green: 0.12, blue: 0.09) : Color(red: 0.98, green: 0.93, blue: 0.82)
    }

    static func backgroundBottom(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.09, green: 0.07, blue: 0.05) : Color(red: 0.93, green: 0.80, blue: 0.62)
    }

    static func accent(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(red: 0.61, green: 0.41, blue: 0.22) : Color(red: 0.62, green: 0.41, blue: 0.21)
    }
}
