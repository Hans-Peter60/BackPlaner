import BakePlannerCore
import SwiftUI

/// Everything stirred, as on the iPhone: the stock of intermediates (the
/// fat phase in the fridge) with the grams left, then the products by
/// date, then the used-up ones. A batch shows until when it keeps,
/// warning a week ahead. "Rührtag" plans several recipes stirred together.
struct BatchListView: View {
    let library: CareLibrary
    @Environment(\.colorScheme) var colorScheme

    var stock: [CosmeticBatch] {
        library.batches.filter { ($0.remainingGrams ?? 0) > 0 }.sorted { $0.bestBefore < $1.bestBefore }
    }
    var products: [CosmeticBatch] { library.batches.filter { $0.remainingGrams == nil && !$0.isUsedUp } }
    var usedUp: [CosmeticBatch] { library.batches.filter { $0.isUsedUp } }

    @State var plansDay = false
    @State var dayID = UUID()
    /// Batches and raw materials due within two weeks, soonest first.
    var expiring: [CosmeticExpiryEntry] {
        CosmeticExpiry.soon(batches: library.batches, stock: library.stockItems, materials: library.materialsByID)
    }

    var body: some View {
        ZStack {
            WarmBackground()
            List {
                if library.batches.isEmpty {
                    Section {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(String(localized: "Noch keine Chargen", bundle: .module))
                                .font(.headline)
                            Text(String(localized: "Auf der Seite eines Rezepts „Charge herstellen“ tippen. Hier steht dann, bis wann sie haltbar ist.", bundle: .module))
                                .font(.footnote)
                                .foregroundStyle(Palette.subtitle(colorScheme))
                        }
                    }
                }
                if !expiring.isEmpty {
                    Section {
                        // The same batch also stands under "Vorrat" or
                        // "Hergestellt", and Compose wants each key once in
                        // the whole list: these rows get keys of their own.
                        ForEach(expiring.map { (key: "soon:" + ($0.kind == .batch ? "batch:" : "stock:") + $0.id, entry: $0) },
                                id: \.key) { row in
                            let entry = row.entry
                            if entry.kind == .batch {
                                NavigationLink {
                                    BatchDetailView(library: library, batchID: entry.id)
                                } label: {
                                    ExpiringRow(entry: entry)
                                }
                            } else {
                                ExpiringRow(entry: entry)
                            }
                        }
                    } header: {
                        Text(String(localized: "Läuft bald ab", bundle: .module))
                    } footer: {
                        Text(String(localized: "Chargen und Rohstoffe, die in den nächsten zwei Wochen ablaufen.", bundle: .module))
                    }
                }
                if !stock.isEmpty {
                    Section(String(localized: "Vorrat", bundle: .module)) {
                        ForEach(stock, id: \.id) { batch in
                            NavigationLink {
                                BatchDetailView(library: library, batchID: batch.id)
                            } label: {
                                BatchRow(batch: batch)
                            }
                        }
                    }
                }
                if !products.isEmpty {
                    Section(String(localized: "Hergestellt", bundle: .module)) {
                        ForEach(products, id: \.id) { batch in
                            NavigationLink {
                                BatchDetailView(library: library, batchID: batch.id)
                            } label: {
                                BatchRow(batch: batch)
                            }
                        }
                    }
                }
                if !usedUp.isEmpty {
                    Section(String(localized: "Aufgebraucht", bundle: .module)) {
                        ForEach(usedUp, id: \.id) { batch in
                            NavigationLink {
                                BatchDetailView(library: library, batchID: batch.id)
                            } label: {
                                BatchRow(batch: batch)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(String(localized: "Chargen", bundle: .module))
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(library.stirDay == nil ? String(localized: "Rührtag", bundle: .module)
                                              : "● " + String(localized: "Rührtag", bundle: .module)) {
                    dayID = UUID()
                    plansDay = true
                }
            }
        }
        .appSheet(isPresented: $plansDay) {
            StirDayView(library: library)
                .id(dayID)
        }
    }
}

/// One thing running out: name and when, a batch opens its page.
struct ExpiringRow: View {
    let entry: CosmeticExpiryEntry
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let date = entry.bestBefore.shortDay
        let days = entry.days
        let when = entry.isExpired ? String(localized: "abgelaufen am \(date /*%@*/)", bundle: .module)
            : days == 0 ? String(localized: "haltbar bis heute", bundle: .module)
            : String(localized: "noch \(days) Tage haltbar, bis \(date /*%@*/)", bundle: .module)
        HStack(spacing: 12) {
            IconBadge(systemImage: entry.kind == .batch ? "calendar" : "drop", size: 36, iconSize: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .foregroundStyle(Palette.cardTitle(colorScheme))
                Text(when)
                    .font(.footnote)
                    .foregroundStyle(entry.isExpired ? Palette.danger(colorScheme) : Palette.warning(colorScheme))
            }
        }
        .padding(.vertical, 2)
    }
}

/// A batch in the list: recipe, date, what is left, until when it keeps.
struct BatchRow: View {
    let batch: CosmeticBatch
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 12) {
        PhotoThumbnail(photoID: batch.photoID, size: 40)
        VStack(alignment: .leading, spacing: 3) {
            Text(batch.recipeName)
                .foregroundStyle(Palette.cardTitle(colorScheme))
            HStack(spacing: 8) {
                Text(batch.madeAt.shortDay)
                if let remaining = batch.remainingGrams, remaining > 0 {
                    let grams = CareFormat.grams(remaining, estimated: false)
                    Text(String(localized: "noch \(grams /*%@*/)", bundle: .module))
                }
            }
            .font(.footnote)
            .foregroundStyle(Palette.subtitle(colorScheme))
            BestBeforeLabel(batch: batch)
        }
        }
        .padding(.vertical, 2)
    }
}

/// "haltbar bis 1. März", in the warning colour a week ahead and red when over.
struct BestBeforeLabel: View {
    let batch: CosmeticBatch
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let date = batch.bestBefore.shortDay
        // A used-up jar no longer runs out.
        let state = batch.isUsedUp ? PantryShelfLife.fresh : CosmeticBatchMaking.shelfLife(of: batch)
        switch state {
        case .expired:
            Text(String(localized: "abgelaufen am \(date /*%@*/)", bundle: .module))
                .font(.footnote)
                .foregroundStyle(Palette.danger(colorScheme))
        case .soon(let days):
            Text(days == 0 ? String(localized: "haltbar bis heute", bundle: .module)
                           : String(localized: "noch \(days) Tage haltbar, bis \(date /*%@*/)", bundle: .module))
                .font(.footnote)
                .foregroundStyle(Palette.warning(colorScheme))
        default:
            Text(String(localized: "haltbar bis \(date /*%@*/)", bundle: .module))
                .font(.footnote)
                .foregroundStyle(Palette.subtitle(colorScheme))
        }
    }
}

/// One batch, as on the iPhone: when and how much was made, until when it
/// keeps, what it drew, what is left of an intermediate, the measured pH,
/// a rating and notes, a photo and the label; "Aufgebraucht" for an empty
/// jar, and deleting with
/// the question whether the shelf gets back what it gave.
struct BatchDetailView: View {
    let library: CareLibrary
    let batchID: String
    @State var draft: CosmeticBatch?
    @State var phText = ""
    @State var remainingText = ""
    @State var asksDelete = false
    @State var showsLabel = false
    @State var labelID = UUID()
    @State var stirsAgain = false
    @State var stirID = UUID()
    @State var noting = false
    @State var noteUnchanged = true
    @State var noteText = ""
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var stored: CosmeticBatch? { library.batches.first { $0.id == batchID } }

    var body: some View {
        ZStack {
            WarmBackground()
            if let batch = draft {
                form(batch)
            } else {
                Text(String(localized: "Charge nicht gefunden", bundle: .module))
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear {
            guard draft == nil, let batch = stored else { return }
            draft = batch
            phText = batch.measuredPH.map { CareFormat.number($0) } ?? ""
            remainingText = batch.remainingGrams.map { CareFormat.number($0) } ?? ""
        }
    }

    func form(_ batch: CosmeticBatch) -> some View {
        let recipe = library.recipe(id: batch.recipeID)
        return Form {
            Section {
                Button(String(localized: "Etikett drucken oder teilen", bundle: .module)) {
                    labelID = UUID()
                    showsLabel = true
                }
                // The same recipe in the same size and choices, for refilling.
                if let recipe, !recipe.steps.isEmpty {
                    Button(String(localized: "Noch einmal rühren", bundle: .module)) {
                        stirID = UUID()
                        stirsAgain = true
                    }
                }
            }
            PhotoSection(photoID: draft?.photoID ?? batch.photoID) { id in
                library.setPhoto(id, ofBatch: batch.id)
                draft?.photoID = id
            }
            Section {
                row(String(localized: "Hergestellt", bundle: .module), batch.madeAt.dayAndTime)
                row(String(localized: "Ansatz", bundle: .module),
                    "\(CareFormat.number(batch.factor)) × \(String(localized: "Rezept", bundle: .module))")
                if let recipe = library.recipe(id: batch.recipeID) {
                    let composition = CosmeticComposer.compose(recipe, batch.selection.fitted(to: recipe), factor: batch.factor,
                                                               materials: library.materialsByID, recipes: library.recipesByID)
                    let cost = CosmeticCost.of(composition, materials: library.materialsByID)
                    if !cost.isEmpty {
                        row(String(localized: "Kosten", bundle: .module), (cost.isComplete ? "" : "≈ ") + CareFormat.money(cost.amount))
                    }
                }
                DatePicker(String(localized: "Haltbar bis", bundle: .module),
                           selection: Binding(get: { draft?.bestBefore ?? batch.bestBefore }, set: { draft?.bestBefore = $0 }),
                           displayedComponents: .date)
            }
            if batch.remainingGrams == nil {
                Section {
                    Toggle(String(localized: "Aufgebraucht", bundle: .module),
                           isOn: Binding(get: { draft?.usedUpAt != nil }, set: { draft?.usedUpAt = $0 ? Date() : nil }))
                } footer: {
                    Text(String(localized: "Ein leeres Glas: Die Charge erinnert nicht mehr und erscheint nicht mehr im Widget.", bundle: .module))
                }
            } else {
                Section(String(localized: "Vorrat", bundle: .module)) {
                    HStack {
                        Text(String(localized: "Noch übrig (g)", bundle: .module))
                        Spacer()
                        TextField(String(localized: "g", bundle: .module), text: $remainingText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                    }
                }
            }
            let bookings = batch.stockBookings ?? []
            if !batch.usedBatches.isEmpty || !bookings.isEmpty {
                Section(String(localized: "Verwendet", bundle: .module)) {
                    ForEach(batch.usedBatches, id: \.batchID) { used in
                        let source = library.batches.first { $0.id == used.batchID }
                        row(source.map { "\($0.recipeName), \($0.madeAt.shortDay)" } ?? String(localized: "gelöschte Charge", bundle: .module),
                            CareFormat.grams(used.grams, estimated: false))
                    }
                    ForEach(bookings, id: \.itemID) { booking in
                        let materialID = library.stockItems.first { $0.id == booking.itemID }?.materialID
                        row(materialID.flatMap { library.materialsByID[$0]?.name } ?? String(localized: "Rohstoff aus dem Vorrat", bundle: .module),
                            CareFormat.grams(booking.grams, estimated: true))
                    }
                }
            }
            Section(String(localized: "Beobachtung", bundle: .module)) {
                HStack {
                    Text(String(localized: "pH-Wert", bundle: .module))
                    Spacer()
                    TextField(String(localized: "pH", bundle: .module), text: $phText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 100)
                }
                HStack(spacing: 6) {
                    Text(String(localized: "Bewertung", bundle: .module))
                    Spacer()
                    ForEach([1, 2, 3, 4, 5], id: \.self) { stars in
                        Button {
                            draft?.rating = draft?.rating == stars ? nil : stars
                        } label: {
                            Text(verbatim: stars <= (draft?.rating ?? 0) ? "★" : "☆")
                                .font(.title3)
                                .foregroundStyle(Palette.warning(colorScheme))
                        }
                        .buttonStyle(.plain)
                    }
                }
                TextField(String(localized: "Notizen", bundle: .module),
                          text: Binding(get: { draft?.notes ?? "" }, set: { draft?.notes = $0 }), axis: .vertical)
            }
            observationSection(batch)
            Section {
                Button(String(localized: "Charge löschen", bundle: .module)) { asksDelete = true }
                    .foregroundStyle(Palette.danger(colorScheme))
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle(batch.recipeName)
        .appSheet(isPresented: $showsLabel) {
            BatchLabelView(library: library, batch: draft ?? batch)
                .id(labelID)
        }
        .appSheet(isPresented: $stirsAgain, backDismissDisabled: true) {
            if let recipe {
                StirModeView(library: library, recipe: recipe, selection: batch.selection.fitted(to: recipe), factor: batch.factor)
                    .id(stirID)
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(String(localized: "Sichern", bundle: .module)) {
                    if library.save(finished(batch)) { dismiss() }
                }
            }
        }
        .appSheet(isPresented: $noting) {
            observationSheet(batch)
        }
        .confirmationDialog(String(localized: "Charge löschen?", bundle: .module), isPresented: $asksDelete, titleVisibility: .visible) {
            if batch.drewFromStock {
                Button(String(localized: "Löschen, Vorrat zurückbuchen", bundle: .module), role: .destructive) {
                    library.deleteBatch(id: batch.id, givesBack: true)
                    dismiss()
                }
                Button(String(localized: "Nur löschen", bundle: .module), role: .destructive) {
                    library.deleteBatch(id: batch.id, givesBack: false)
                    dismiss()
                }
            } else {
                Button(String(localized: "Löschen", bundle: .module), role: .destructive) {
                    library.deleteBatch(id: batch.id, givesBack: false)
                    dismiss()
                }
            }
            Button(String(localized: "Abbrechen", bundle: .module), role: .cancel) { }
        } message: {
            if batch.drewFromStock {
                Text(String(localized: "Zurückbuchen, wenn die Charge gar nicht gerührt wurde. Ist sie verbraucht, nur löschen – oder besser als aufgebraucht markieren.", bundle: .module))
            }
        }
    }

    // MARK: Looking again

    /// What was seen when looking again, and which look is next (as on the iPhone).
    func observationSection(_ batch: CosmeticBatch) -> some View {
        let observations = (draft ?? batch).observations
        return Section {
            ForEach(observations, id: \.id) { observation in
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(observation.observedAt.shortDay)
                        Spacer()
                        Text(observation.unchanged ? String(localized: "unverändert", bundle: .module)
                                                   : String(localized: "verändert", bundle: .module))
                            .foregroundStyle(observation.unchanged ? Palette.subtitle(colorScheme) : Palette.warning(colorScheme))
                    }
                    if !observation.note.isEmpty {
                        Text(observation.note)
                            .font(.footnote)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                }
            }
            if let next = CosmeticObservationPlan.next(for: draft ?? batch) {
                Text(Self.nextCheckText(next))
                    .foregroundStyle(next.date <= Date() ? Palette.warning(colorScheme) : Palette.subtitle(colorScheme))
            }
            Button(String(localized: "Beobachtung notieren", bundle: .module)) {
                noteUnchanged = true
                noteText = ""
                noting = true
            }
        } header: {
            Text(String(localized: "Nachsehen", bundle: .module))
        } footer: {
            Text(String(localized: "Nach 1, 4 und 12 Wochen: Riecht, sieht und fühlt sich die Charge an wie am ersten Tag? So wird aus der geschätzten Haltbarkeit eine selbst gesehene.", bundle: .module))
        }
    }

    /// "Nach 4 Wochen nachsehen – am 3. Jan."; one week spelled out (no plural forms).
    static func nextCheckText(_ check: CosmeticObservationPlan.Check) -> String {
        let date = check.date.shortDay
        let week = check.week
        let due = check.date <= Date()
        if week == 1 {
            return due ? String(localized: "Nach einer Woche nachsehen – fällig seit \(date /*%@*/)", bundle: .module)
                       : String(localized: "Nach einer Woche nachsehen – am \(date /*%@*/)", bundle: .module)
        }
        return due ? String(localized: "Nach \(week) Wochen nachsehen – fällig seit \(date /*%@*/)", bundle: .module)
                   : String(localized: "Nach \(week) Wochen nachsehen – am \(date /*%@*/)", bundle: .module)
    }

    func observationSheet(_ batch: CosmeticBatch) -> some View {
        NavigationStack {
            Form {
                Toggle(String(localized: "Unverändert: Geruch, Farbe, Konsistenz wie am ersten Tag", bundle: .module), isOn: $noteUnchanged)
                TextField(noteUnchanged ? String(localized: "Notiz (optional)", bundle: .module)
                                        : String(localized: "Was hat sich verändert?", bundle: .module),
                          text: $noteText, axis: .vertical)
            }
            .navigationTitle(String(localized: "Beobachtung", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) { noting = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Sichern", bundle: .module)) {
                        // A second tap before the sheet is gone adds nothing.
                        guard noting else { return }
                        // Kept at once with the rest of the page: the reminder moves on to the next look.
                        // Added to the looks as they are kept now: another device may have noted one
                        // since this page opened.
                        var updated = finished(batch)
                        var list = library.batches.first { $0.id == batch.id }?.observations ?? updated.observations
                        list.append(CosmeticBatchObservation(observedAt: Date(), unchanged: noteUnchanged,
                                                             note: noteText.trimmingCharacters(in: .whitespacesAndNewlines)))
                        updated.observations = list
                        if library.save(updated) { draft = updated }
                        noting = false
                    }
                }
            }
        }
    }

    /// The draft with the typed numbers read in; out-of-range values dropped.
    func finished(_ batch: CosmeticBatch) -> CosmeticBatch {
        var finished = draft ?? batch
        finished.measuredPH = Self.number(phText).flatMap { (0...14).contains($0) ? $0 : nil }
        if finished.remainingGrams != nil {
            finished.remainingGrams = max(0, Self.number(remainingText) ?? 0)
        }
        finished.rating = finished.rating.flatMap { (1...5).contains($0) ? $0 : nil }
        return finished
    }

    /// A number typed with a comma or a point.
    static func number(_ text: String) -> Double? {
        Double(text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }

    func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
        }
    }
}

extension CosmeticBatch {
    /// Whether deleting could give something back to the shelf.
    var drewFromStock: Bool { !usedBatches.isEmpty || !(stockBookings ?? []).isEmpty }
}

/// Batches of one recipe compared (CosmeticBatchComparison), as on the
/// iPhone; on the phone's narrow screen one section per value, a row per
/// batch, instead of a wide table.
struct BatchComparisonView: View {
    let library: CareLibrary
    let comparison: CosmeticBatchComparison
    let recipe: CosmeticRecipe?
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        ZStack {
            WarmBackground()
            Form {
                section(String(localized: "Ansatz", bundle: .module)) { CareFormat.number($0.factor) + " ×" }
                if let recipe {
                    section(String(localized: "Auswahl", bundle: .module)) { batch in
                        let names = batch.selection.chosenNames(in: recipe, materials: library.materialsByID, recipes: library.recipesByID)
                        return names.isEmpty ? "–" : names.joined(separator: ", ")
                    }
                }
                ForEach(comparison.changedPositionIDs, id: \.self) { positionID in
                    section(positionName(positionID), key: positionID) { batch in
                        batch.actuals[positionID].map { CareFormat.quantity($0) } ?? String(localized: "wie im Rezept", bundle: .module)
                    }
                }
                section(String(localized: "pH-Wert", bundle: .module)) { batch in
                    batch.measuredPH.map { CareFormat.number($0) } ?? "–"
                }
                section(String(localized: "Bewertung", bundle: .module)) { batch in
                    batch.rating.map { String(repeating: "★", count: $0) } ?? "–"
                }
                section(String(localized: "Zuletzt nachgesehen", bundle: .module)) { batch in
                    guard let last = CosmeticBatchComparison.lastObservation(of: batch) else { return "–" }
                    let state = last.unchanged ? String(localized: "unverändert", bundle: .module)
                                               : String(localized: "verändert", bundle: .module)
                    let text = last.observedAt.shortDay + ": " + state
                    return last.note.isEmpty ? text : text + " – " + last.note
                }
                section(String(localized: "Notizen", bundle: .module)) { $0.notes.isEmpty ? "–" : $0.notes }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(String(localized: "Chargen vergleichen", bundle: .module))
    }

    func section(_ title: String, key: String? = nil, value: @escaping (CosmeticBatch) -> String) -> some View {
        // One lazy list holds every section, and Compose wants each row's
        // key once in it: the batch id alone repeats from section to section
        // and crashes the list, so the section's key (its title, or the
        // position for a changed ingredient, whose names may repeat) goes in front.
        let rows = comparison.batches.map { (key: (key ?? title) + "|" + $0.id, batch: $0) }
        return Section(title) {
            ForEach(rows, id: \.key) { row in
                let batch = row.batch
                HStack(alignment: .top) {
                    Text(batch.madeAt.shortDay)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                    Spacer()
                    Text(value(batch))
                        .multilineTextAlignment(.trailing)
                }
            }
        }
    }

    func positionName(_ id: String) -> String {
        guard let position = recipe?.allPositions.first(where: { $0.id == id }) else { return String(localized: "Zutat", bundle: .module) }
        return CareFormat.name(of: position.content, materials: library.materialsByID, recipes: library.recipesByID)
    }
}
