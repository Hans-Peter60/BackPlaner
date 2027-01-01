//
//  BatchListView.swift
//  CarePlanner
//
//  Everything stirred: the stock of intermediates (the fat phase in the
//  fridge) with the grams left, then the products by date. A batch shows
//  until when it keeps, warning a week ahead; its page takes the measured
//  pH, a rating and notes.
//

import BakePlannerCore
import SwiftUI

struct BatchListView: View {

    @Environment(CareLibrary.self) private var library

    private var stock: [CosmeticBatch] {
        library.batches.filter { ($0.remainingGrams ?? 0) > 0 }
            .sorted { $0.bestBefore < $1.bestBefore }
    }
    private var products: [CosmeticBatch] { library.batches.filter { $0.remainingGrams == nil && !$0.isUsedUp } }
    private var usedUp: [CosmeticBatch] { library.batches.filter(\.isUsedUp) }
    /// A batch about to be deleted from the list, for the question.
    @State private var deleting: CosmeticBatch?
    @State private var planningDay = false
    /// Batches and raw materials due within two weeks, soonest first.
    private var expiring: [CosmeticExpiryEntry] {
        CosmeticExpiry.soon(batches: library.batches, stock: library.stockItems, materials: library.materialsByID)
    }

    var body: some View {
        NavigationStack {
            List {
                if library.batches.isEmpty {
                    ContentUnavailableView {
                        Label("Noch keine Chargen", systemImage: "calendar.badge.clock")
                    } description: {
                        Text("Auf der Seite eines Rezepts „Charge herstellen“ tippen. Hier steht dann, bis wann sie haltbar ist.")
                    }
                    .listRowBackground(Color.clear)
                }
                if !expiring.isEmpty {
                    Section {
                        ForEach(expiring) { entry in
                            expiringRow(entry)
                        }
                    } header: {
                        Text("Läuft bald ab")
                    } footer: {
                        Text("Chargen und Rohstoffe, die in den nächsten zwei Wochen ablaufen.")
                    }
                }
                if !stock.isEmpty {
                    Section("Vorrat") { ForEach(stock) { row($0) } }
                }
                if !products.isEmpty {
                    Section("Hergestellt") { ForEach(products) { row($0) } }
                }
                if !usedUp.isEmpty {
                    Section("Aufgebraucht") { ForEach(usedUp) { row($0) } }
                }
            }
            .clearScrollBackground()
            .warmBackground()
            .navigationTitle("Chargen")
            .navigationDestination(for: String.self) { BatchDetailView(batchID: $0) }
            .batchDeletion($deleting)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { planningDay = true } label: {
                        Label("Rührtag", systemImage: library.stirDay == nil ? "list.bullet.clipboard" : "list.bullet.clipboard.fill")
                    }
                }
            }
            .sheet(isPresented: $planningDay) { StirDayView() }
        }
    }

    /// One thing running out: a batch opens its page, a raw material is
    /// named with its date (its items are on the raw material's page).
    @ViewBuilder
    private func expiringRow(_ entry: CosmeticExpiryEntry) -> some View {
        let date = entry.bestBefore.formatted(date: .abbreviated, time: .omitted)
        let when = entry.isExpired ? String(localized: "abgelaufen am \(date)")
            : entry.days == 0 ? String(localized: "haltbar bis heute")
            : String(localized: "noch \(entry.days) Tage haltbar, bis \(date)")
        let label = HStack(spacing: 12) {
            IconBadge(systemImage: entry.kind == .batch ? "calendar.badge.clock" : "drop", size: 36, iconSize: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name).font(Theme.bodyFont(17)).foregroundStyle(Theme.cardTitle)
                Text(when).font(.footnote).foregroundStyle(entry.isExpired ? Theme.danger : Theme.warning)
            }
        }
        if entry.kind == .batch {
            NavigationLink(value: entry.id) { label }
        } else {
            label
        }
    }

    private func row(_ batch: CosmeticBatch) -> some View {
        NavigationLink(value: batch.id) {
            HStack(spacing: 12) {
            PhotoThumbnail(photoID: batch.photoID, size: 36)
            VStack(alignment: .leading, spacing: 3) {
                Text(batch.recipeName)
                    .font(Theme.bodyFont(17))
                    .foregroundStyle(Theme.cardTitle)
                HStack(spacing: 8) {
                    Text(batch.madeAt.formatted(date: .abbreviated, time: .omitted))
                    if let remaining = batch.remainingGrams, remaining > 0 {
                        Text("noch \(CareFormat.grams(remaining, estimated: false))")
                    }
                }
                .font(Theme.bodyFont(13))
                .foregroundStyle(Theme.subtitle)
                BestBeforeLabel(batch: batch)
            }
            }
        }
        // Not a destructive role: that would take the row away before the
        // question is answered, and a cancelled deletion would leave a gap.
        .swipeActions {
            Button { deleting = batch } label: {
                Label("Löschen", systemImage: "trash")
            }
            .tint(Theme.danger)
        }
        .swipeActions(edge: .leading) {
            if batch.remainingGrams == nil {
                Button {
                    var changed = batch
                    changed.usedUpAt = batch.isUsedUp ? nil : .now
                    library.save(changed)
                } label: {
                    Label(batch.isUsedUp ? String(localized: "In Gebrauch") : String(localized: "Aufgebraucht"),
                          systemImage: batch.isUsedUp ? "arrow.uturn.backward" : "checkmark.circle")
                }
                .tint(Theme.good)
            }
        }
    }
}

extension View {
    /// Asks before a batch goes: one that took from the shelf can give it
    /// back (made by mistake) or keep it used (a jar long empty).
    func batchDeletion(_ batch: Binding<CosmeticBatch?>, onDeleted: @escaping () -> Void = {}) -> some View {
        modifier(BatchDeletion(batch: batch, onDeleted: onDeleted))
    }
}

private struct BatchDeletion: ViewModifier {
    @Binding var batch: CosmeticBatch?
    let onDeleted: () -> Void
    @Environment(CareLibrary.self) private var library

    func body(content: Content) -> some View {
        content.confirmationDialog("Charge löschen?", isPresented: Binding(get: { batch != nil }, set: { if !$0 { batch = nil } }),
                                   titleVisibility: .visible, presenting: batch) { batch in
            if batch.drewFromStock {
                Button("Löschen, Vorrat zurückbuchen", role: .destructive) { delete(batch, givesBack: true) }
                Button("Nur löschen", role: .destructive) { delete(batch, givesBack: false) }
            } else {
                Button("Löschen", role: .destructive) { delete(batch, givesBack: false) }
            }
            Button("Abbrechen", role: .cancel) { }
        } message: { batch in
            if batch.drewFromStock {
                Text("Zurückbuchen, wenn die Charge gar nicht gerührt wurde. Ist sie verbraucht, nur löschen – oder besser als aufgebraucht markieren.")
            }
        }
    }

    private func delete(_ batch: CosmeticBatch, givesBack: Bool) {
        library.deleteBatch(id: batch.id, givesBack: givesBack)
        onDeleted()
    }
}

extension CosmeticBatch {
    /// Whether deleting could give something back to the shelf.
    var drewFromStock: Bool { !usedBatches.isEmpty || !(stockBookings ?? []).isEmpty }
}

/// "haltbar bis 1. März", in the warning colour a week ahead and red when over.
struct BestBeforeLabel: View {
    let batch: CosmeticBatch

    var body: some View {
        let date = batch.bestBefore.formatted(date: .abbreviated, time: .omitted)
        // A used-up jar no longer runs out.
        switch batch.isUsedUp ? .fresh : CosmeticBatchMaking.shelfLife(of: batch) {
        case .expired:
            Label("abgelaufen am \(date)", systemImage: "exclamationmark.octagon")
                .font(.footnote).foregroundStyle(Theme.danger)
        case .soon(let days):
            Label(days == 0 ? String(localized: "haltbar bis heute") : String(localized: "noch \(days) Tage haltbar, bis \(date)"),
                  systemImage: "exclamationmark.triangle")
                .font(.footnote).foregroundStyle(Theme.warning)
        case .fresh, .unknown:
            Label("haltbar bis \(date)", systemImage: "calendar")
                .font(.footnote).foregroundStyle(Theme.subtitle)
        }
    }
}

extension BatchDetailView {

    /// What was seen when looking again, and which look is next.
    @ViewBuilder
    func observationSection(_ batch: CosmeticBatch, _ binding: Binding<CosmeticBatch>) -> some View {
        Section {
            ForEach(batch.observations) { observation in
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(observation.observedAt.formatted(date: .abbreviated, time: .omitted))
                        Spacer()
                        Text(observation.unchanged ? "unverändert" : "verändert")
                            .foregroundStyle(observation.unchanged ? Theme.good : Theme.warning)
                    }
                    if !observation.note.isEmpty {
                        Text(observation.note).font(.footnote).foregroundStyle(Theme.subtitle)
                    }
                }
            }
            .onDelete { offsets in
                var list = binding.wrappedValue.observations
                list.remove(atOffsets: offsets)
                binding.wrappedValue.observations = list
            }
            if let next = CosmeticObservationPlan.next(for: batch) {
                let date = next.date.formatted(date: .abbreviated, time: .omitted)
                Label(Self.nextCheckText(next, date: date), systemImage: "eye")
                    .foregroundStyle(next.date <= .now ? Theme.warning : Theme.subtitle)
            }
            Button("Beobachtung notieren", systemImage: "square.and.pencil") { noting = true }
        } header: {
            Text("Nachsehen")
        } footer: {
            Text("Nach 1, 4 und 12 Wochen: Riecht, sieht und fühlt sich die Charge an wie am ersten Tag? So wird aus der geschätzten Haltbarkeit eine selbst gesehene.")
        }
    }
}

extension BatchDetailView {
    /// "Nach 4 Wochen nachsehen – am 3. Jan."; one week spelled out (no plural forms).
    static func nextCheckText(_ check: CosmeticObservationPlan.Check, date: String) -> String {
        let due = check.date <= .now
        if check.week == 1 {
            return due ? String(localized: "Nach einer Woche nachsehen – fällig seit \(date)")
                       : String(localized: "Nach einer Woche nachsehen – am \(date)")
        }
        return due ? String(localized: "Nach \(check.week) Wochen nachsehen – fällig seit \(date)")
                   : String(localized: "Nach \(check.week) Wochen nachsehen – am \(date)")
    }
}

/// Noting one look at a batch: unchanged, or what changed.
struct ObservationSheet: View {
    let onSave: (CosmeticBatchObservation) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var unchanged = true
    @State private var note = ""
    /// Set by the first tap on "Sichern": a second one adds nothing.
    @State private var saved = false

    var body: some View {
        NavigationStack {
            Form {
                Toggle("Unverändert: Geruch, Farbe, Konsistenz wie am ersten Tag", isOn: $unchanged)
                TextField(unchanged ? "Notiz (optional)" : "Was hat sich verändert?", text: $note, axis: .vertical)
            }
            .navigationTitle("Beobachtung")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sichern") {
                        guard !saved else { return }
                        saved = true
                        onSave(CosmeticBatchObservation(observedAt: .now, unchanged: unchanged,
                                                        note: note.trimmingCharacters(in: .whitespacesAndNewlines)))
                        dismiss()
                    }
                    .disabled(saved)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct BatchDetailView: View {

    let batchID: String

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CosmeticBatch?
    @State private var deleting: CosmeticBatch?
    @State private var showsLabel = false
    @State private var stirringAgain = false
    @State private var noting = false

    var body: some View {
        Group {
            if let batch = draft {
                form(batch)
            } else {
                ContentUnavailableView("Charge nicht gefunden", systemImage: "calendar.badge.clock")
            }
        }
        .warmBackground()
        // Only the first time: coming back from the camera must not reset what was typed.
        .onAppear { if draft == nil { draft = library.batches.first { $0.id == batchID } } }
    }

    private func form(_ batch: CosmeticBatch) -> some View {
        let binding = Binding(get: { draft ?? batch }, set: { draft = $0 })
        let recipe = library.recipe(id: batch.recipeID)
        return Form {
            Section {
                Button("Etikett drucken oder teilen", systemImage: "tag") { showsLabel = true }
                // The same recipe in the same size and choices, for refilling.
                if let recipe, !recipe.steps.isEmpty {
                    Button("Noch einmal rühren", systemImage: "arrow.counterclockwise.circle") { stirringAgain = true }
                }
            }
            Section("Foto") {
                PhotoField(photoID: binding.wrappedValue.photoID) { id in
                    library.setPhoto(id, ofBatch: batch.id)
                    binding.wrappedValue.photoID = id
                }
            }
            Section {
                LabeledContent("Hergestellt", value: batch.madeAt.formatted(date: .long, time: .shortened))
                LabeledContent("Ansatz", value: "\(CareFormat.number(batch.factor)) × \(String(localized: "Rezept"))")
                if let recipe = library.recipe(id: batch.recipeID) {
                    let composition = CosmeticComposer.compose(recipe, batch.selection.fitted(to: recipe), factor: batch.factor,
                                                               materials: library.materialsByID, recipes: library.recipesByID)
                    let cost = CosmeticCost.of(composition, materials: library.materialsByID)
                    if !cost.isEmpty {
                        LabeledContent("Kosten", value: (cost.isComplete ? "" : "≈ ") + CareFormat.money(cost.amount))
                    }
                }
                DatePicker("Haltbar bis", selection: binding.bestBefore, displayedComponents: .date)
            }
            if batch.remainingGrams == nil {
                Section {
                    Toggle("Aufgebraucht", isOn: Binding(get: { binding.wrappedValue.usedUpAt != nil },
                                                         set: { binding.wrappedValue.usedUpAt = $0 ? .now : nil }))
                } footer: {
                    Text("Ein leeres Glas: Die Charge erinnert nicht mehr und erscheint nicht mehr im Widget.")
                }
            }
            if batch.remainingGrams != nil {
                Section("Vorrat") {
                    LabeledContent("Noch übrig (g)") {
                        TextField("g", value: Binding(get: { binding.wrappedValue.remainingGrams ?? 0 },
                                                      set: { binding.wrappedValue.remainingGrams = max(0, $0) }), format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            let bookings = batch.stockBookings ?? []
            if !batch.usedBatches.isEmpty || !bookings.isEmpty {
                Section("Verwendet") {
                    ForEach(batch.usedBatches, id: \.batchID) { used in
                        let source = library.batches.first { $0.id == used.batchID }
                        LabeledContent(source.map { "\($0.recipeName), \($0.madeAt.formatted(date: .abbreviated, time: .omitted))" }
                                       ?? String(localized: "gelöschte Charge"),
                                       value: CareFormat.grams(used.grams, estimated: false))
                    }
                    ForEach(bookings, id: \.itemID) { booking in
                        let materialID = library.stockItems.first { $0.id == booking.itemID }?.materialID
                        LabeledContent(materialID.flatMap { library.materialsByID[$0]?.name } ?? String(localized: "Rohstoff aus dem Vorrat"),
                                       value: CareFormat.grams(booking.grams, estimated: true))
                    }
                }
            }
            Section("Beobachtung") {
                LabeledContent("pH-Wert") {
                    TextField("pH", value: binding.measuredPH, format: .number.precision(.fractionLength(0...1)))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                Picker("Bewertung", selection: binding.rating) {
                    Text("keine").tag(Int?.none)
                    ForEach(1...5, id: \.self) { stars in
                        Text(String(repeating: "★", count: stars)).tag(Optional(stars))
                    }
                }
                TextField("Notizen", text: binding.notes, axis: .vertical)
            }
            observationSection(batch, binding)
            Section {
                Button("Charge löschen", role: .destructive) { deleting = batch }
            }
        }
        .clearScrollBackground()
        .navigationTitle(batch.recipeName)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsLabel) { BatchLabelView(batch: draft ?? batch) }
        .fullScreenCover(isPresented: $stirringAgain) {
            if let recipe {
                StirModeView(recipe: recipe, selection: batch.selection.fitted(to: recipe), factor: batch.factor)
            }
        }
        .batchDeletion($deleting) { dismiss() }
        .sheet(isPresented: $noting) {
            ObservationSheet { observation in
                // Kept at once with the rest of the page: the reminder moves on to the next look.
                // Added to the looks as they are kept now – another device may have noted one
                // since this page opened –, and with pH and rating checked as "Sichern" does.
                guard var updated = draft else { return }
                updated.observations = (library.batches.first { $0.id == batchID } ?? updated).observations + [observation]
                updated.measuredPH = updated.measuredPH.flatMap { (0...14).contains($0) ? $0 : nil }
                updated.rating = updated.rating.flatMap { (1...5).contains($0) ? $0 : nil }
                if library.save(updated) { draft = updated }
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Sichern") {
                    guard var draft else { return }
                    draft.measuredPH = draft.measuredPH.flatMap { (0...14).contains($0) ? $0 : nil }
                    draft.rating = draft.rating.flatMap { (1...5).contains($0) ? $0 : nil }
                    if library.save(draft) { dismiss() }
                }
                .disabled(draft == library.batches.first { $0.id == batchID })
            }
        }
    }
}

/// Batches of one recipe side by side (CosmeticBatchComparison): when, how
/// big, what was chosen, which amounts went in otherwise, and how they
/// turned out. What differs between them is marked.
struct BatchComparisonView: View {
    let comparison: CosmeticBatchComparison
    let recipe: CosmeticRecipe?

    @Environment(CareLibrary.self) private var library
    /// The width the table has on screen, for the width of its columns.
    @State private var screenWidth: CGFloat = 390

    private static let labelWidth: CGFloat = 84
    private static let spacing: CGFloat = 10

    /// Each batch's column: the screen shared out, so three batches fit on
    /// an iPhone; more than fit scroll sideways.
    private var columnWidth: CGFloat {
        let count = CGFloat(min(max(comparison.batches.count, 1), 3))
        let free = screenWidth - 64 - Self.labelWidth - Self.spacing * count
        return min(160, max(70, free / count))
    }

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            Grid(alignment: .topLeading, horizontalSpacing: Self.spacing, verticalSpacing: 10) {
                GridRow {
                    Text(verbatim: "")
                    ForEach(comparison.batches) { batch in
                        NavigationLink {
                            BatchDetailView(batchID: batch.id)
                        } label: {
                            // Day, month and a short year: three dates fit side by side.
                            Text(batch.madeAt.formatted(.dateTime.day().month(.twoDigits).year(.twoDigits)))
                                .font(.subheadline.weight(.semibold))
                                .frame(width: columnWidth, alignment: .leading)
                        }
                    }
                }
                Divider()
                row(Text("Ansatz"), marked: comparison.factorsDiffer) { "\(CareFormat.number($0.factor)) ×" }
                if let recipe {
                    row(Text("Auswahl"), marked: comparison.selectionsDiffer) { batch in
                        let names = batch.selection.chosenNames(in: recipe, materials: library.materialsByID, recipes: library.recipesByID)
                        return names.isEmpty ? "–" : names.joined(separator: "\n")
                    }
                }
                ForEach(comparison.changedPositionIDs, id: \.self) { positionID in
                    row(Text(verbatim: positionName(positionID)), marked: true) { batch in
                        batch.actuals[positionID].map(CareFormat.quantity) ?? String(localized: "wie im Rezept")
                    }
                }
                row(Text("pH-Wert"), marked: false) { $0.measuredPH.map { CareFormat.number($0) } ?? "–" }
                row(Text("Bewertung"), marked: false) { $0.rating.map { String(repeating: "★", count: $0) } ?? "–" }
                row(Text("Zuletzt nachgesehen"), marked: false) { batch in
                    guard let last = CosmeticBatchComparison.lastObservation(of: batch) else { return "–" }
                    let state = last.unchanged ? String(localized: "unverändert") : String(localized: "verändert")
                    let text = "\(last.observedAt.formatted(.dateTime.day().month(.twoDigits).year(.twoDigits))): \(state)"
                    return last.note.isEmpty ? text : text + "\n" + last.note
                }
                row(Text("Notizen"), marked: false) { $0.notes.isEmpty ? "–" : $0.notes }
            }
            .padding()
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .padding()
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { screenWidth = $0 }
        .warmBackground()
        .navigationTitle("Chargen vergleichen")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// One row: its title, then the value of each batch; a marked row is
    /// one where the batches differ.
    private func row(_ title: Text, marked: Bool, value: @escaping (CosmeticBatch) -> String) -> some View {
        GridRow {
            title
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(marked ? Theme.accentText : Theme.subtitle)
                .frame(width: Self.labelWidth, alignment: .leading)
            ForEach(comparison.batches) { batch in
                Text(value(batch))
                    .font(.footnote)
                    // Stars stay on one line, shrunk if need be.
                    .lineLimit(value(batch).hasPrefix("★") ? 1 : nil)
                    .minimumScaleFactor(value(batch).hasPrefix("★") ? 0.6 : 1)
                    .frame(width: columnWidth, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func positionName(_ id: String) -> String {
        guard let position = recipe?.allPositions.first(where: { $0.id == id }) else { return String(localized: "Zutat") }
        return CareFormat.name(of: position.content, materials: library.materialsByID, recipes: library.recipesByID)
    }
}
