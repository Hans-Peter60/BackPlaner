import BakePlannerCore
import SkipKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Every bake of every recipe, newest first — or summed up per recipe as
/// the hit list, most baked first. Tapping an entry changes it, swiping
/// removes it.
struct BakeHistoryView: View {
    let model: AppModel
    /// 0 list, 1 gallery, 2 hit list, 3 photo cloud, 4 statistics — the
    /// iPhone's five views.
    @State var mode = 0
    /// The entries with their photos, read when gallery or cloud is shown.
    @State var entriesWithImages: [StoredBakeHistory] = []
    /// The recipes' pictures for tiles without a photo, small.
    @State var recipeThumbnails: [String: Data] = [:]
    /// The recipe to open from the photo cloud. Kept apart from the
    /// destination's visibility, as the dialogs' data is.
    @State var cloudRecipeID: String?
    @State var opensCloudRecipe = false
    @State var editedEntry: StoredBakeHistory?
    @State var editsEntry = false
    /// "Backhistorie aus Fotos" from the toolbar.
    @State var importsPhotos = false
    /// The entry waiting for the user to confirm its removal. Kept apart
    /// from the dialog's visibility: Android closes the dialog before it
    /// runs the chosen button.
    @State var entryToDelete: StoredBakeHistory?
    @State var confirmsDeletion = false
    /// Search and rating filter, as the iPhone's history has them; they
    /// look at the recipe of an entry.
    @State var searchText = ""
    @State var searchesTags = false
    @State var minimumRating = 0
    @Environment(\.colorScheme) var colorScheme

    /// The entries that pass search and rating, newest first.
    private var filteredEntries: [StoredBakeHistory] {
        let recipes = Dictionary(model.recipes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return model.shownBakeHistory.filter { entry in
            let recipe = recipes[entry.recipeID]?.content
            if minimumRating > 0, (recipe?.rating ?? 0) < minimumRating { return false }
            if query.isEmpty { return true }
            if searchesTags {
                return recipe?.tags.contains { $0.localizedCaseInsensitiveContains(query) } ?? false
            }
            return model.recipeName(id: entry.recipeID).localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        ZStack {
            // Not ignoring the safe area: the search field sits above the
            // list, and a gradient reaching into it covered the field.
            WarmBackdrop()

            if model.shownBakeHistory.isEmpty {
                VStack(spacing: 12) {
                    Text("Noch keine Backhistorie")
                        .font(AppFont.title2)
                        .foregroundStyle(Palette.accent(colorScheme))
                    Text("Öffne ein Rezept und tippe auf „Backvorgang eintragen“.")
                        .multilineTextAlignment(.center)
                }
                .padding()
            } else {
                let entries = filteredEntries
                List {
                    // Four views do not fit as segments on a phone; a menu
                    // picker names the one shown.
                    Picker("Darstellung", selection: $mode) {
                        Text("Liste").tag(0)
                        Text("Galerie").tag(1)
                        Text("Hit-Liste").tag(2)
                        Text("Fotowolke").tag(3)
                        Text("Statistik").tag(4)
                    }
                    filterRow

                    if entries.isEmpty {
                        Text("Keine passenden Backvorgänge")
                            .foregroundStyle(.secondary)
                    } else if mode == 1 {
                        gallery(of: entries)
                    } else if mode == 3 {
                        cloud
                    } else if mode == 4 {
                        ProLockedScreen(feature: .statistics) {
                            BakeStatisticsView(statistics: statistics(of: entries))
                        }
                            .listRowBackground(Color.clear)
                    } else if mode == 2 {
                        ForEach(hitList, id: \.id) { summary in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(verbatim: summary.name)
                                    .font(AppFont.headline)
                                Text("\(summary.count)× gebacken · zuletzt \(BakeHistoryText.date(summary.lastDate))")
                                    .font(AppFont.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } else {
                        ForEach(entries, id: \.id) { entry in
                            Button {
                                editedEntry = model.bakeEntry(id: entry.id)
                                editsEntry = editedEntry != nil
                            } label: {
                                BakeHistoryRow(entry: entry, recipeName: model.recipeName(id: entry.recipeID))
                                    .foregroundStyle(Color.primary)
                            }
                        }
                        .onDelete { offsets in
                            entryToDelete = offsets.first.map { entries[$0] }
                            confirmsDeletion = entryToDelete != nil
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .searchable(text: $searchText, prompt: Text("Rezept suchen"))
            }
        }
        .navigationTitle("Backhistorie")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // Old photos as bakes.
                Button {
                    proGated(.historyImport) { importsPhotos = true }
                } label: {
                    Label("Backhistorie aus Fotos", systemImage: "photo.badge.plus")
                }
            }
        }
        .appSheet(isPresented: $importsPhotos) {
            NavigationStack {
                BakeHistoryPhotoImportView(model: model)
            }
        }
        // Gallery and cloud need the photos; read once per switch, and
        // again after an entry was changed.
        .task(id: mode) {
            if mode == 1 || mode == 3 {
                await loadPictures()
            }
        }
        .onChange(of: model.bakeHistory.count) { _, _ in
            if mode == 1 || mode == 3 {
                Task { await loadPictures() }
            }
        }
        .navigationDestination(isPresented: $opensCloudRecipe) {
            RecipeDetailView(model: model, recipeID: cloudRecipeID ?? "")
        }
        .appSheet(isPresented: $editsEntry) {
            if let entry = editedEntry {
                NavigationStack {
                    BakeEntryEditor(model: model, recipeID: entry.recipeID, original: entry)
                }
            }
        }
        .alert("Backvorgang löschen?", isPresented: $confirmsDeletion) {
            Button("Löschen", role: .destructive) {
                if let entry = entryToDelete {
                    model.deleteBakeEntry(id: entry.id)
                }
                entryToDelete = nil
            }
            Button("Abbrechen", role: .cancel) {
                entryToDelete = nil
            }
        } message: {
            if let entry = entryToDelete {
                Text(verbatim: model.recipeName(id: entry.recipeID) + " · " + BakeHistoryText.date(entry.date))
            }
        }
    }

    /// Where the search looks, and the least rating listed — as in the
    /// recipe list.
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
                ForEach([1, 2, 3, 4, 5], id: \.self) { stars in
                    Button {
                        minimumRating = stars
                    } label: {
                        Text("\(stars) Sterne und mehr")
                    }
                }
            } label: {
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                    if minimumRating > 0 {
                        Text(verbatim: "\(minimumRating)+")
                    }
                }
                .foregroundStyle(minimumRating > 0 ? Palette.accent(colorScheme) : Color.secondary)
                .accessibilityLabel(Text("Nach Bewertung filtern"))
            }
        }
    }

    /// The recipes, most baked first, as the iPhone's hit list has them —
    /// of the entries that pass search and rating. With the photos where
    /// they were read (gallery, cloud).
    /// What the shown entries add up to; only bakes that are over count,
    /// as on the iPhone (a planned bake in the future does not yet).
    private func statistics(of entries: [StoredBakeHistory]) -> BakeStatistics {
        let now = Date()
        return BakeStatistics.compute(entries: entries.filter { $0.date <= now }.map { entry in
            BakeStatistics.Entry(recipeName: model.recipeName(id: entry.recipeID), date: entry.date, facts: entry.facts)
        }, now: now)
    }

    private var hitList: [BakeHistoryTally.Recipe] {
        let ratings = Dictionary(model.recipes.map { ($0.id, $0.content.rating) }, uniquingKeysWith: { first, _ in first })
        let photos = Dictionary(entriesWithImages.map { ($0.id, $0.images) }, uniquingKeysWith: { first, _ in first })
        return BakeHistoryTally.recipes(from: filteredEntries.map { entry in
            BakeHistoryTally.Entry(recipeID: entry.recipeID, recipeName: model.recipeName(id: entry.recipeID),
                                   rating: ratings[entry.recipeID] ?? 0, date: entry.date, photos: photos[entry.id] ?? [])
        })
    }

    /// The photos of every entry and the pictures of their recipes, as
    /// thumbnails. Read and made small on a connection of its own away from
    /// the main thread, one entry at a time: all full photos at once were
    /// hundreds of megabytes, read while the screen stood still.
    private func loadPictures() async {
        let loaded: UncheckedSendable<([StoredBakeHistory], [String: Data])>?
        do {
            loaded = try await AppModel.inBackground { stores -> UncheckedSendable<([StoredBakeHistory], [String: Data])> in
            var entries: [StoredBakeHistory] = []
            for listed in try stores.history.entries(includingImages: false) {
                guard var entry = try stores.history.entry(id: listed.id) else { continue }
                entry.images = entry.images.compactMap { PhotoShrinker.thumbnail($0, edge: 480) }
                entries.append(entry)
            }
            var thumbnails = [String: Data]()
            for id in Set(entries.map(\.recipeID)) {
                if let picture = try stores.recipes.recipe(id: id)?.content.image,
                   let thumbnail = PhotoShrinker.thumbnail(picture, edge: 480) {
                    thumbnails[id] = thumbnail
                }
            }
            return UncheckedSendable((entries, thumbnails))
            }
        } catch {
            logger.error("could not read the gallery's photos: \(error)")
            return
        }
        // Kept even when the view's task was cancelled meanwhile: the photos
        // are still the right ones, and an empty gallery is the worse outcome.
        guard let loaded else { return }
        entriesWithImages = loaded.value.0.filter { !$0.images.isEmpty }
        recipeThumbnails = loaded.value.1
    }

    // MARK: - Gallery

    /// Tiles with the first photo of each bake (or the recipe's picture),
    /// name, date and comment, two to a row — the iPhone's gallery.
    private func gallery(of entries: [StoredBakeHistory]) -> some View {
        let photos = Dictionary(entriesWithImages.map { ($0.id, $0.images) }, uniquingKeysWith: { first, _ in first })
        // Rows of two, not a LazyVGrid: a lazy grid inside a List row gets
        // no height from Skip and showed nothing.
        let rows = stride(from: 0, to: entries.count, by: 2).map { Array(entries[$0..<min($0 + 2, entries.count)]) }
        return ForEach(Array(rows.enumerated()), id: \.offset) { _, pair in
            HStack(alignment: .top, spacing: 12) {
                ForEach(pair, id: \.id) { entry in
                    Button {
                        editedEntry = model.bakeEntry(id: entry.id)
                        editsEntry = editedEntry != nil
                    } label: {
                        GalleryTile(entry: entry, recipeName: model.recipeName(id: entry.recipeID),
                                    photos: photos[entry.id] ?? [],
                                    recipeImage: recipeThumbnails[entry.recipeID])
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
                if pair.count == 1 {
                    Spacer()
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Photo cloud

    /// One circle per recipe with its newest bake photo, as big as the
    /// recipe is often baked, the most baked in the middle and the others
    /// wound around it (CirclePacking); the cloud scaled to fit. A tap
    /// opens the recipe.
    private var cloud: some View {
        let recipes = hitList
        let maxCount = recipes.first?.count ?? 1
        let radii = recipes.map {
            CirclePacking.radius(count: $0.count, maxCount: maxCount, minimum: 34, maximum: 100)
        }
        let packing = CirclePacking(radii: radii, spacing: 6)
        return GeometryReader { geo in
            let width = Double(geo.size.width)
            let height = Double(geo.size.height)
            let boundsWidth = max(Double(packing.bounds.width), 1)
            let boundsHeight = max(Double(packing.bounds.height), 1)
            let scale = min((width - 32) / boundsWidth, (height - 32) / boundsHeight, 1.3)
            let originX = width / 2 - Double(packing.bounds.midX) * scale
            let originY = height / 2 - Double(packing.bounds.midY) * scale
            ZStack(alignment: .topLeading) {
                ForEach(Array(zip(recipes, packing.placements).enumerated()), id: \.offset) { _, pair in
                    let (summary, placement) = pair
                    let diameter = Double(placement.radius) * 2 * scale
                    Button {
                        if let id = summary.id.base as? String {
                            cloudRecipeID = id
                            opensCloudRecipe = true
                        }
                    } label: {
                        CloudBubble(summary: summary, diameter: diameter,
                                    recipeImage: (summary.id.base as? String).flatMap { recipeThumbnails[$0] })
                    }
                    .buttonStyle(.plain)
                    .position(x: originX + Double(placement.center.x) * scale,
                              y: originY + Double(placement.center.y) * scale)
                }
            }
            .frame(width: width, height: height, alignment: .topLeading)
        }
        .frame(height: 460)
    }
}

/// One bake as a square tile: the first photo, or the recipe's picture
/// faded, or a placeholder; under it the recipe, the date and the comment.
struct GalleryTile: View {
    let entry: StoredBakeHistory
    let recipeName: String
    let photos: [Data]
    let recipeImage: Data?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                tilePicture
                    .frame(maxWidth: .infinity)
                    .frame(height: 150)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                if photos.count > 1 {
                    Text(verbatim: "\(photos.count)")
                        .font(AppFont.bold(.caption))
                        .foregroundStyle(Color.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.55), in: Capsule())
                        .padding(8)
                }
            }
            Text(verbatim: recipeName)
                .font(AppFont.headline)
                .lineLimit(2)
            Text(verbatim: BakeHistoryText.date(entry.date))
                .font(AppFont.caption)
                .foregroundStyle(.secondary)
            if !BakeHistoryFacts.isPlaceholderComment(entry.comment), !entry.comment.isEmpty {
                Text(verbatim: entry.comment)
                    .font(AppFont.caption)
                    .lineLimit(2)
            }
        }
        .foregroundStyle(Color.primary)
    }

    @ViewBuilder
    private var tilePicture: some View {
        #if canImport(UIKit) || os(Android)
        if let data = photos.first, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else if let recipeImage, let image = UIImage(data: recipeImage) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .opacity(0.6)
        } else {
            Color.gray.opacity(0.2)
        }
        #else
        Color.gray.opacity(0.2)
        #endif
    }
}

/// A recipe's circle in the photo cloud: its newest bake photo (or the
/// recipe's picture), the count at the top, the name on a dark band when
/// the circle has room for it.
struct CloudBubble: View {
    let summary: BakeHistoryTally.Recipe
    let diameter: Double
    let recipeImage: Data?
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            picture
                .frame(width: diameter, height: diameter)
                .clipShape(Circle())
            if diameter >= 64 {
                VStack {
                    Spacer(minLength: 0)
                    Text(verbatim: summary.name)
                        .font(AppFont.bold(.caption))
                        .foregroundStyle(Color.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.black.opacity(0.45), in: Capsule())
                        .frame(maxWidth: diameter * 0.9)
                        .padding(.bottom, diameter * 0.12)
                }
                .frame(width: diameter, height: diameter)
            }
            VStack {
                Text(verbatim: "\(summary.count)")
                    .font(AppFont.bold(.caption))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Palette.accent(colorScheme), in: Capsule())
                    .padding(.top, diameter * 0.06)
                Spacer(minLength: 0)
            }
            .frame(width: diameter, height: diameter)
        }
        .frame(width: diameter, height: diameter)
        .overlay(Circle().strokeBorder(Color.white, lineWidth: 3))
    }

    @ViewBuilder
    private var picture: some View {
        #if canImport(UIKit) || os(Android)
        if let data = summary.photos.first, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else if let recipeImage, let image = UIImage(data: recipeImage) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            Color.gray.opacity(0.3)
        }
        #else
        Color.gray.opacity(0.3)
        #endif
    }
}

/// One entry: date (and recipe, in the history of all recipes), the facts
/// in one line, and the comment — as the iPhone's recipe screen shows it.
struct BakeHistoryRow: View {
    let entry: StoredBakeHistory
    /// The recipe's name, or nil where the recipe goes without saying.
    let recipeName: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if let recipeName {
                Text(verbatim: recipeName)
                    .font(AppFont.headline)
            }
            HStack(spacing: 8) {
                Text(verbatim: BakeHistoryText.date(entry.date))
                    .bold()
                if entry.date > Date() {
                    Text("geplant")
                        .font(AppFont.caption)
                        .foregroundStyle(.secondary)
                }
            }
            let summary = entry.facts.summaryLine()
            if !summary.isEmpty {
                Text(verbatim: summary)
                    .font(AppFont.caption)
                    .foregroundStyle(.secondary)
            }
            if !BakeHistoryFacts.isPlaceholderComment(entry.comment) {
                Text(verbatim: entry.comment)
            } else if summary.isEmpty && entry.date <= Date() {
                Text("Noch nichts notiert")
                    .font(AppFont.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// The bakes of one recipe in its detail screen, with the button that
/// records a new one.
struct RecipeBakeHistorySection: View {
    let model: AppModel
    let recipeID: String
    @State var editedEntry: StoredBakeHistory?
    @State var editsEntry = false
    @State var addsEntry = false
    @Environment(\.colorScheme) var colorScheme

    private var entries: [StoredBakeHistory] {
        model.bakeHistory.filter { $0.recipeID == recipeID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                addsEntry = true
            } label: {
                Label("Backvorgang eintragen", systemImage: "plus")
            }
            .buttonStyle(.bordered)
            .tint(Palette.accent(colorScheme))

            // "How did it go last time?" — the newest bake that already
            // happened, as the iPhone's LastBakeCardView shows it.
            if let last = BakeHistoryFacts.lastCompleted(entries, date: { $0.date }, now: Date()) {
                LastBakeCard(entry: last) {
                    editedEntry = model.bakeEntry(id: last.id)
                    editsEntry = editedEntry != nil
                }
            }

            if !entries.isEmpty {
                Text("Bisherige Backvorgänge")
                    .font(AppFont.bold(.title3))
                    .foregroundStyle(Palette.accent(colorScheme))
                ForEach(entries, id: \.id) { entry in
                    Button {
                        editedEntry = model.bakeEntry(id: entry.id)
                        editsEntry = editedEntry != nil
                    } label: {
                        BakeHistoryRow(entry: entry, recipeName: nil)
                            .foregroundStyle(Color.primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        }
        .appSheet(isPresented: $addsEntry) {
            NavigationStack {
                BakeEntryEditor(model: model, recipeID: recipeID, original: nil)
            }
        }
        .appSheet(isPresented: $editsEntry) {
            if let entry = editedEntry {
                NavigationStack {
                    BakeEntryEditor(model: model, recipeID: recipeID, original: entry)
                }
            }
        }
    }
}

/// The last bake that already happened: its date, facts and comment, one
/// tap away from adding what is still missing (the iPhone's
/// LastBakeCardView). The entries of the list carry no photos, so a bake
/// with only photos counts as not noted yet.
struct LastBakeCard: View {
    let entry: StoredBakeHistory
    let onEdit: () -> Void
    @Environment(\.colorScheme) var colorScheme

    private var hasNotes: Bool {
        !entry.facts.isEmpty || !BakeHistoryFacts.isPlaceholderComment(entry.comment)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Letztes Mal")
                    .font(AppFont.bold(.caption))
                    .textCase(.uppercase)
                    .foregroundStyle(Palette.accent(colorScheme))
                Spacer()
                Text(verbatim: BakeHistoryText.date(entry.date))
                    .font(AppFont.caption)
                    .foregroundStyle(.secondary)
            }
            if hasNotes {
                let summary = entry.facts.summaryLine()
                if !summary.isEmpty {
                    Text(verbatim: summary)
                        .font(AppFont.subheadline)
                }
                if !BakeHistoryFacts.isPlaceholderComment(entry.comment) {
                    Text(verbatim: entry.comment)
                }
                if entry.facts.isEmpty {
                    Text("Temperaturen, Gare und Mehl sind noch nicht notiert.")
                        .font(AppFont.caption)
                        .foregroundStyle(.secondary)
                }
                Button("Ergänzen", action: onEdit)
                    .font(AppFont.subheadline)
            } else {
                Text("Noch nichts notiert. Wie lief es – Raum- und Teigtemperatur, Gare, Mehl, Krume?")
                Button("Jetzt eintragen", action: onEdit)
                    .font(AppFont.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white.opacity(colorScheme == .dark ? 0.08 : 0.6), in: RoundedRectangle(cornerRadius: 12))
    }
}

/// Records a bake, or changes one: when, a comment, the measurements and
/// the result as on the iPhone, and photos.
struct BakeEntryEditor: View {
    let model: AppModel
    let recipeID: String
    /// The entry as it was, or nil for a new one.
    let original: StoredBakeHistory?
    @State var date: Date
    @State var comment: String
    @State var images: [Data]
    // The numbers are edited as text and read on saving, so "22," on the
    // way to "22,5" is never rejected.
    @State var roomText: String
    @State var doughText: String
    @State var bulkText: String
    @State var finalText: String
    @State var flour: String
    @State var outcome: String
    /// 0 for "not rated".
    @State var rating: Int
    @State var picksImage = false
    @State var takesPhoto = false
    /// The photo shown large after a tap. Kept apart from the sheet's
    /// visibility, as the dialogs are.
    @State var largePhoto: Data?
    @State var showsLargePhoto = false
    /// The photos small, for the tiles; made once in the background, not
    /// decoded whole on every keystroke in the fields above.
    @State var thumbnails: [Data] = []
    @State var pickedImageURL: URL?
    @State var pickedImageName: String?
    @State var pickedImageType: String?
    @State var confirmsDeletion = false
    /// The recipe the entry belongs to; changeable for an existing entry.
    @State var targetRecipeID: String
    /// What a new entry's bake took from the pantry, asked about before
    /// the editor closes ("Vorrat abbuchen?", as on the iPhone).
    @State var pendingDeductions: [PantryDeduction] = []
    @State var asksDeduction = false
    @Environment(\.dismiss) var dismiss

    init(model: AppModel, recipeID: String, original: StoredBakeHistory?) {
        self.model = model
        self.recipeID = recipeID
        self.original = original
        _targetRecipeID = State(initialValue: recipeID)
        let facts = original?.facts ?? BakeHistoryFacts()
        _date = State(initialValue: original?.date ?? Date())
        _comment = State(initialValue: original.map { BakeHistoryFacts.isPlaceholderComment($0.comment) ? "" : $0.comment } ?? "")
        _images = State(initialValue: original?.images ?? [])
        _roomText = State(initialValue: BakeHistoryFacts.temperatureInput(facts.roomTemperature))
        _doughText = State(initialValue: BakeHistoryFacts.temperatureInput(facts.doughTemperature))
        _bulkText = State(initialValue: BakeHistoryFacts.minutesInput(facts.bulkProofMinutes))
        _finalText = State(initialValue: BakeHistoryFacts.minutesInput(facts.finalProofMinutes))
        _flour = State(initialValue: facts.flour)
        _outcome = State(initialValue: facts.outcome)
        _rating = State(initialValue: facts.rating ?? 0)
    }

    var body: some View {
        Form {
            Section {
                // Another recipe for this bake — one filed under the wrong
                // bread, or an import that guessed wrong.
                if original != nil {
                    Picker("Rezept", selection: $targetRecipeID) {
                        ForEach(model.recipes, id: \.id) { recipe in
                            Text(verbatim: recipe.content.name).tag(recipe.id)
                        }
                    }
                }
                DatePicker("Backdatum", selection: $date, displayedComponents: [.date, .hourAndMinute])
                TextField("Kommentar", text: $comment, axis: .vertical)
            }

            Section {
                // How the bake turned out, first: the one figure that lets
                // the variants of a recipe be compared. Tapping the chosen
                // star again takes the rating back, as in the recipe editor.
                HStack {
                    Text("Bewertung")
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach([1, 2, 3, 4, 5], id: \.self) { number in
                            Button {
                                rating = rating == number ? 0 : number
                            } label: {
                                Text(verbatim: number <= rating ? "★" : "☆")
                                    .font(AppFont.title3)
                                    .foregroundStyle(.orange)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                numberRow("Raumtemperatur", text: $roomText, unit: "°C")
                numberRow("Teigtemperatur", text: $doughText, unit: "°C")
                numberRow("Stockgare", text: $bulkText, unit: "min")
                numberRow("Stückgare", text: $finalText, unit: "min")
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mehl")
                    TextField("z. B. Weizen 550, Dinkel 630", text: $flour)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Krume / Ofentrieb")
                    TextField("Stichworte, durch Komma getrennt", text: $outcome)
                    keywordRow("Krume", keywords: BakeHistoryFacts.OutcomeKeyword.crumb)
                    keywordRow("Ofentrieb", keywords: BakeHistoryFacts.OutcomeKeyword.ovenSpring)
                }
            } header: {
                Text("Messwerte und Ergebnis")
            }

            Section {
                ForEach(Array(images.enumerated()), id: \.offset) { index, data in
                    HStack {
                        // A tap shows the photo large, as on the iPhone.
                        Button {
                            largePhoto = data
                            showsLargePhoto = true
                        } label: {
                            photo(index < thumbnails.count && thumbnails.count == images.count ? thumbnails[index] : nil)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Button("Bild entfernen", role: .destructive) {
                            images.remove(at: index)
                        }
                    }
                }
                HStack(spacing: 16) {
                    Button("Bild hinzufügen") {
                        picksImage = true
                    }
                    Button("Kamera") {
                        takesPhoto = true
                    }
                }
                // The tiles' small versions, made in the background whenever
                // the photos change (on this row, which is always there).
                .task(id: images.map { String($0.count) }.joined(separator: ",")) {
                    let photos = images
                    thumbnails = await Task.detached {
                        photos.map { PhotoShrinker.thumbnail($0, edge: 216) ?? Data() }
                    }.value
                }
            } header: {
                Text("Fotos")
            }

            if original != nil {
                Section {
                    Button("Löschen", role: .destructive) {
                        confirmsDeletion = true
                    }
                }
            }
        }
        .navigationTitle("Backanmerkungen- / hinweise")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Speichern") {
                    save()
                }
            }
        }
        .appSheet(isPresented: $showsLargePhoto) {
            #if canImport(UIKit) || os(Android)
            if let largePhoto, let image = UIImage(data: largePhoto) {
                NavigationStack {
                    LargePictureView(image: image)
                }
            }
            #endif
        }
        .withDocumentPicker(isPresented: $picksImage,
                            allowedContentTypes: [.image],
                            selectedDocumentURL: $pickedImageURL,
                            selectedFilename: $pickedImageName,
                            selectedFileMimeType: $pickedImageType)
        .onChange(of: pickedImageURL) { _, url in
            guard let url else { return }
            pickedImageURL = nil
            // A file that is no picture adds nothing.
            Task {
                if let data = await RecipeDetailView.pictureDataInBackground(at: url) {
                    images.append(data)
                }
            }
        }
        .cameraPicker(isPresented: $takesPhoto) { data in
            images.append(data)
        }
        .alert("Backvorgang löschen?", isPresented: $confirmsDeletion) {
            Button("Löschen", role: .destructive) {
                if let original {
                    model.deleteBakeEntry(id: original.id)
                }
                dismiss()
            }
            Button("Abbrechen", role: .cancel) { }
        }
        .alert("Vorrat abbuchen?", isPresented: $asksDeduction) {
            Button("Abbuchen") {
                model.applyPantryDeductions(pendingDeductions)
                dismiss()
            }
            Button("Nicht abbuchen", role: .cancel) {
                dismiss()
            }
        } message: {
            Text(verbatim: String(localized: "Die verwendeten Mengen werden abgezogen:", bundle: .module) + "\n" + deductionLines)
        }
    }

    /// "Weizenmehl: 1 kg → 500 g", one line per item.
    private var deductionLines: String {
        pendingDeductions.map { deduction in
            "\(deduction.item.name): \(PantryText.amountText(amount: deduction.item.amount, unit: deduction.item.unit)) → \(PantryText.amountText(amount: deduction.remaining, unit: deduction.item.unit))"
        }.joined(separator: "\n")
    }

    /// What the bake took from the pantry (Pro): only for a bread entered
    /// without a plan — a planned bread books through its reservations —
    /// and only when the pantry has something of it.
    private func pantryDeductions() -> [PantryDeduction] {
        guard BakePro.shared.isUnlocked(.pantry), !model.pantryItems.isEmpty,
              let recipe = model.recipes.first(where: { $0.id == recipeID }),
              !model.hasPlan(recipe) else { return [] }
        let scale = ServingScale.factor(servingSize: AppSettings.storedServingSize, targetWeight: nil,
                                        baseWeight: recipe.content.totalWeight)
        return PantryMatcher.deductions(for: recipe.content, scale: scale, pantry: model.pantryItems)
    }

    private var facts: BakeHistoryFacts {
        BakeHistoryFacts(roomTemperature: BakeHistoryFacts.parseTemperature(roomText),
                         doughTemperature: BakeHistoryFacts.parseTemperature(doughText),
                         bulkProofMinutes: BakeHistoryFacts.parseMinutes(bulkText),
                         finalProofMinutes: BakeHistoryFacts.parseMinutes(finalText),
                         flour: flour,
                         outcome: outcome,
                         rating: rating > 0 ? rating : nil)
    }

    private func save() {
        let text = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        if var entry = original {
            // A placeholder left untouched stays the placeholder.
            if !(text.isEmpty && BakeHistoryFacts.isPlaceholderComment(entry.comment)) {
                entry.comment = text
            }
            entry.date = date
            entry.images = images
            entry.facts = facts
            model.updateBakeEntry(entry)
            if targetRecipeID != entry.recipeID {
                model.moveBakeEntry(id: entry.id, toRecipe: targetRecipeID)
            }
        } else {
            model.addBakeEntry(toRecipe: recipeID, date: date, comment: text, images: images, facts: facts)
            // The pantry is asked about once the entry is saved; the editor
            // closes with the answer.
            pendingDeductions = pantryDeductions()
            if !pendingDeductions.isEmpty {
                asksDeduction = true
                return
            }
        }
        dismiss()
    }

    private func numberRow(_ title: LocalizedStringKey, text: Binding<String>, unit: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField(title, text: text)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text(verbatim: unit)
                .foregroundStyle(.secondary)
        }
    }

    /// The words offered under the outcome field; a tap puts one in or
    /// takes it out again, as on the iPhone.
    private func keywordRow(_ title: LocalizedStringKey, keywords: [BakeHistoryFacts.OutcomeKeyword]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(AppFont.caption)
                .foregroundStyle(.secondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(keywords, id: \.text) { keyword in
                        let selected = BakeHistoryFacts.contains(keyword.text, in: outcome)
                        Button {
                            outcome = BakeHistoryFacts.toggling(keyword.text, in: outcome)
                        } label: {
                            Text(verbatim: (selected ? "✓ " : "") + keyword.text)
                                .font(AppFont.caption)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func photo(_ data: Data?) -> some View {
        #if canImport(UIKit) || os(Android)
        if let data, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.15))
                .frame(width: 72, height: 72)
        }
        #endif
    }
}

/// How dates of the bake history read, as on the iPhone.
enum BakeHistoryText {
    static func date(_ date: Date) -> String {
        PlanText.shortDate(date)
    }
}
