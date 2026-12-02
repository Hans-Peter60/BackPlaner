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
    private var products: [CosmeticBatch] { library.batches.filter { $0.remainingGrams == nil } }
    private var usedUp: [CosmeticBatch] { library.batches.filter { $0.remainingGrams.map { $0 <= 0 } ?? false } }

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
        .swipeActions {
            Button(role: .destructive) { library.deleteBatch(id: batch.id) } label: {
                Label("Löschen", systemImage: "trash")
            }
        }
    }
}

/// "haltbar bis 1. März", in the warning colour a week ahead and red when over.
struct BestBeforeLabel: View {
    let batch: CosmeticBatch

    var body: some View {
        let date = batch.bestBefore.formatted(date: .abbreviated, time: .omitted)
        switch CosmeticBatchMaking.shelfLife(of: batch) {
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

struct BatchDetailView: View {

    let batchID: String

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CosmeticBatch?
    @State private var confirmsDelete = false
    @State private var showsLabel = false

    var body: some View {
        Group {
            if let batch = draft {
                form(batch)
            } else {
                ContentUnavailableView("Charge nicht gefunden", systemImage: "calendar.badge.clock")
            }
        }
        .warmBackground()
        .onAppear { draft = library.batches.first { $0.id == batchID } }
    }

    private func form(_ batch: CosmeticBatch) -> some View {
        let binding = Binding(get: { draft ?? batch }, set: { draft = $0 })
        return Form {
            Section {
                Button("Etikett drucken oder teilen", systemImage: "tag") { showsLabel = true }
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
                DatePicker("Haltbar bis", selection: binding.bestBefore, displayedComponents: .date)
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
            Section {
                Button("Charge löschen", role: .destructive) { confirmsDelete = true }
                    .confirmationDialog("Charge löschen?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                        Button("Löschen", role: .destructive) {
                            library.deleteBatch(id: batch.id)
                            dismiss()
                        }
                    }
            } footer: {
                if !batch.usedBatches.isEmpty {
                    Text("Was die Charge aus dem Vorrat genommen hat, kommt zurück.")
                }
            }
        }
        .clearScrollBackground()
        .navigationTitle(batch.recipeName)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsLabel) { BatchLabelView(batch: draft ?? batch) }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Sichern") {
                    if let draft, library.save(draft) { dismiss() }
                }
                .disabled(draft == library.batches.first { $0.id == batchID })
            }
        }
    }
}
