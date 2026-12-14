//
//  RecipeVariantsViews.swift
//  BackPlaner
//
//  Recipe variants on the recipe page: the line that says which recipe a
//  variant came from and what it changes, the comparison with its origin,
//  the origin's list of its variants with how each one baked, the whole
//  family side by side in one table, making a variant the main version,
//  and the sheet that makes a new variant by hand. A variant is a recipe of its own
//  that knows its origin (Recipe.origin); the flour substitution and the
//  starter adjustment write theirs with a note, "Variante anlegen" lets the
//  baker write the note and then change whatever he likes.
//

import BakePlannerCore
import CoreData
import SwiftUI

// MARK: - On a variant: where it came from

/// "Variante von „Landbrot“", the note, and the way to the comparison.
struct VariantOriginRow: View {
    @ObservedObject var recipe: Recipe
    let origin: Recipe

    @Environment(\.managedObjectContext) private var viewContext
    @State private var showsComparison = false
    @State private var showsFamilyTable = false
    @State private var asksToPromote = false
    @State private var promotionFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Image(systemName: "arrow.triangle.branch")
                    .foregroundColor(Theme.accentText)
                    .accessibilityHidden(true)
                NavigationLink(destination: RecipePageView(recipe: origin)) {
                    Text("Variante von „\(origin.name)“")
                        .font(Theme.brandFont(15))
                        .foregroundColor(Theme.accentText)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.plain)
            }

            if let note = recipe.variantNote, !note.isEmpty {
                Text(note)
                    .font(Theme.bodyFont(15))
                    .foregroundColor(Theme.cardTitle)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Three actions side by side; on a narrow screen or a large
            // text size they go underneath each other.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) { actions }
                VStack(alignment: .leading, spacing: 8) { actions }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .sheet(isPresented: $showsComparison) {
            RecipeComparisonSheet(origin: origin, variant: recipe)
        }
        .sheet(isPresented: $showsFamilyTable) {
            VariantFamilyTableSheet(recipe: recipe)
        }
        // An alert, not a dialog: anchored to the button, a dialog came up
        // as a narrow popover without "Abbrechen".
        .alert("Zur Hauptfassung machen?", isPresented: $asksToPromote) {
            Button("Zur Hauptfassung machen") { promote() }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("„\(recipe.name)“ tritt an die Stelle von „\(origin.name)“, und „\(origin.name)“ wird zu einer Variante davon. Varianten mit dem gleichen Namen tauschen dabei ihre Namen; Backvorgänge und Pläne bleiben bei ihrem Rezept.")
        }
        .alert("Speichern fehlgeschlagen", isPresented: $promotionFailed) {
            Button("OK", role: .cancel) { }
        }
    }

    @ViewBuilder private var actions: some View {
        Button {
            showsComparison = true
        } label: {
            Label("Vergleichen", systemImage: "arrow.left.arrow.right")
                .font(Theme.brandFont(15))
        }
        .accessibilityIdentifier("recipe.compareWithOrigin")

        Button {
            showsFamilyTable = true
        } label: {
            Label("Alle Varianten", systemImage: "tablecells")
                .font(Theme.brandFont(15))
        }
        .accessibilityIdentifier("recipe.variantTable")

        Button {
            asksToPromote = true
        } label: {
            Label("Zur Hauptfassung machen", systemImage: "arrow.up.circle")
                .font(Theme.brandFont(15))
        }
        .accessibilityIdentifier("recipe.makeMainVersion")
    }

    private func promote() {
        do {
            try RecipeVariantPromotion.makeMainVersion(recipe, in: viewContext)
        } catch {
            viewContext.rollback()
            promotionFailed = true
        }
    }
}

// MARK: - Making a variant the main version

enum RecipeVariantPromotion {
    /// Makes `variant` its family's main version, as
    /// `RecipeVariantFamily.promotion` lays it out, and saves.
    static func makeMainVersion(_ variant: Recipe, in context: NSManagedObjectContext) throws {
        guard let main = variant.origin else { return }
        let involved = [variant, main] + main.variantsArray + (main.origin.map { [$0] } ?? [])
        func key(_ recipe: Recipe) -> String { recipe.objectID.uriRepresentation().absoluteString }
        var byKey = [String: Recipe]()
        for recipe in involved { byKey[key(recipe)] = recipe }
        let members = byKey.values.map {
            RecipeVariantFamily.Member(id: key($0), originID: $0.origin.map(key), name: $0.name, note: $0.variantNote)
        }
        guard let changes = RecipeVariantFamily.promotion(of: key(variant), among: members,
                                                          formerMainNote: RecipeVariantFamily.formerMainNote())
        else { return }
        var renamed: [(recipe: Recipe, oldName: String)] = []
        for change in changes {
            guard let recipe = byKey[change.id] else { continue }
            if recipe.name != change.name { renamed.append((recipe, recipe.name)) }
            recipe.origin = change.originID.flatMap { byKey[$0] }
            recipe.name = change.name
            recipe.variantNote = change.note
        }
        try context.save()
        // Plans go with their recipe: the variant's first, so its plans
        // carry the plain name before the former main version's follow.
        for (recipe, oldName) in renamed {
            BakePlanScheduler.recipeRenamed(recipe, from: oldName, in: context)
        }
    }
}

// MARK: - The comparison

/// What the variant changes against its origin: the baker's note, then the
/// differences the app finds in the content (RecipeDifference).
struct RecipeComparisonSheet: View {
    let origin: Recipe
    let variant: Recipe

    @Environment(\.dismiss) private var dismiss

    private var difference: RecipeDifference {
        RecipeDifference.between(RecipeExportData(recipe: origin, includingImage: false),
                                 RecipeExportData(recipe: variant, includingImage: false))
    }

    var body: some View {
        NavigationStack {
            List {
                if let note = variant.variantNote, !note.isEmpty {
                    Section("Was ist anders") {
                        Text(note)
                    }
                }
                Section {
                    let lines = difference.lines()
                    if lines.isEmpty {
                        Text("Kein Unterschied zum Ursprungsrezept.")
                            .foregroundColor(Theme.subtitle)
                    } else {
                        ForEach(lines, id: \.self) { line in
                            Text(verbatim: line)
                        }
                    }
                } header: {
                    Text("Unterschiede zu „\(origin.name)“")
                }
            }
            .font(Theme.bodyFont(15))
            .navigationTitle(variant.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
            }
        }
    }
}

// MARK: - On the origin: its variants

/// The origin's variants, each with what it changes and how it baked.
struct VariantsCard: View {
    @ObservedObject var recipe: Recipe
    @State private var showsFamilyTable = false

    private let dateFormat = DateFormat()

    var body: some View {
        let variants = recipe.variantsArray
        if !variants.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Varianten")
                        .font(Theme.brandFont(16))
                        .foregroundColor(Theme.title)
                    Spacer(minLength: 8)
                    Button {
                        showsFamilyTable = true
                    } label: {
                        Label("Im Vergleich", systemImage: "tablecells")
                            .font(Theme.brandFont(15))
                    }
                    .accessibilityIdentifier("recipe.variantTable")
                }

                let originContent = RecipeExportData(recipe: recipe, includingImage: false)
                ForEach(variants) { variant in
                    NavigationLink(destination: RecipePageView(recipe: variant)) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(variant.name)
                                .font(Theme.brandFont(15))
                                .foregroundColor(Theme.cardTitle)
                                .multilineTextAlignment(.leading)

                            let change = Self.changeText(of: variant, originContent: originContent)
                            if !change.isEmpty {
                                Text(verbatim: change)
                                    .font(Theme.bodyFont(14))
                                    .foregroundColor(Theme.subtitle)
                                    .multilineTextAlignment(.leading)
                            }

                            Text(verbatim: Self.bakesText(of: variant, dateFormat: dateFormat))
                                .font(Theme.bodyFont(14))
                                .foregroundColor(Theme.cardTitle)
                                .multilineTextAlignment(.leading)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
            .sheet(isPresented: $showsFamilyTable) {
                VariantFamilyTableSheet(recipe: recipe)
            }
        }
    }

    /// The baker's note, or what the app finds different when there is none.
    static func changeText(of variant: Recipe, originContent: RecipeExportData) -> String {
        if let note = variant.variantNote, !note.isEmpty { return note }
        return RecipeDifference.between(originContent, RecipeExportData(recipe: variant, includingImage: false))
            .summary()
    }

    /// "3-mal gebacken · zuletzt 12.10.2026: ★★★★ · offen", or that the
    /// variant has not been baked yet. Only bakes that already happened.
    static func bakesText(of variant: Recipe, dateFormat: DateFormat, now: Date = Date()) -> String {
        let completed = variant.bakeHistoriesArray.filter { $0.date <= now }
        return RecipeVariantText.bakes(completedCount: completed.count,
                                       lastDateText: completed.first.map { dateFormat.calculateDate(dT: $0.date) } ?? "",
                                       lastFactsLine: completed.first?.facts.summaryLine() ?? "")
    }
}

// MARK: - The family side by side

/// The recipe, the one it came from and every other variant of the family
/// in one table: a column per recipe, rows for the dough, the times, the
/// bakes and every ingredient. Shows only what differs unless asked for all.
struct VariantFamilyTableSheet: View {
    let recipe: Recipe

    @Environment(\.dismiss) private var dismiss
    @State private var onlyDifferences = true
    /// How far the table is scrolled sideways: the labels move back by as
    /// much, so they stay in view beside every column.
    @State private var scrolledX: CGFloat = 0

    private static let labelWidth: CGFloat = 120
    private static let cellWidth: CGFloat = 150

    /// The family in list order: its main version, then the variants under it.
    private var family: [Recipe] {
        var root = recipe
        var seen: Set<NSManagedObjectID> = [recipe.objectID]
        while let origin = root.origin, !origin.isDeleted, seen.insert(origin.objectID).inserted { root = origin }
        var members: [Recipe] = []
        var visited = Set<NSManagedObjectID>()
        func add(_ member: Recipe) {
            guard visited.insert(member.objectID).inserted else { return }
            members.append(member)
            member.variantsArray.forEach(add)
        }
        add(root)
        return members
    }

    /// A cell of the pinned label column: moved back by the sideways
    /// scroll, drawn over the cells sliding underneath.
    private func pinned<Content: View>(_ content: Content) -> some View {
        // The margin belongs to the label cell, so its white covers the
        // values scrolled past the left edge as well.
        content
            .frame(width: Self.labelWidth, alignment: .leading)
            .padding(.leading, 16)
            .padding(.trailing, 6)
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .background(Theme.card)
            // A line along the edge, so a column half under the labels
            // reads as passing beneath them.
            .overlay(alignment: .trailing) {
                if scrolledX > 0 {
                    Rectangle()
                        .fill(Theme.subtitle.opacity(0.3))
                        .frame(width: 1)
                }
            }
            .offset(x: max(0, scrolledX))
            .zIndex(1)
    }

    var body: some View {
        let now = Date()
        let members = family
        let table = RecipeVariantComparison.make(members.map { member in
            let completed = member.bakeHistoriesArray.filter { $0.date <= now }
            return RecipeVariantComparison.Column(content: RecipeExportData(recipe: member, includingImage: false),
                                                  completedBakes: completed.map(\.facts),
                                                  lastBakeDate: completed.first?.date)
        })
        NavigationStack {
            ScrollView(.vertical) {
                ScrollView(.horizontal) {
                    Grid(alignment: .topLeading, horizontalSpacing: 12, verticalSpacing: 6) {
                        GridRow {
                            pinned(Color.clear.frame(minHeight: 1))
                            ForEach(Array(table.columns.enumerated()), id: \.offset) { index, name in
                                // Long one-word names shrink rather than
                                // break in the middle of the word.
                                Text(verbatim: name)
                                    .font(Theme.brandFont(15))
                                    .foregroundColor(members[index] == recipe ? Theme.accentText : Theme.title)
                                    .lineLimit(3)
                                    .minimumScaleFactor(0.75)
                                    .frame(width: Self.cellWidth, alignment: .leading)
                            }
                        }
                        ForEach(table.sections) { section in
                            let rows = onlyDifferences ? section.differingRows : section.rows
                            if !rows.isEmpty {
                                Divider()
                                GridRow {
                                    pinned(Text(verbatim: section.title)
                                        .font(Theme.brandFont(15))
                                        .foregroundColor(Theme.title)
                                        .fixedSize(horizontal: false, vertical: true))
                                }
                                ForEach(rows) { row in
                                    GridRow {
                                        pinned(Text(verbatim: row.label)
                                            .foregroundColor(Theme.subtitle)
                                            .fixedSize(horizontal: false, vertical: true))
                                        ForEach(Array(row.cells.enumerated()), id: \.offset) { index, cell in
                                            Text(verbatim: cell)
                                                .foregroundColor(row.differs && cell != row.cells.first ? Theme.accentText : Theme.cardTitle)
                                                .frame(width: Self.cellWidth, alignment: .leading)
                                                .fixedSize(horizontal: false, vertical: true)
                                                .accessibilityLabel(Text(verbatim: "\(table.columns[index]): \(cell)"))
                                        }
                                    }
                                    .accessibilityElement(children: .combine)
                                }
                            }
                        }
                        if onlyDifferences, table.sections.allSatisfy({ $0.differingRows.isEmpty }) {
                            Text("Kein Unterschied zum Ursprungsrezept.")
                                .foregroundColor(Theme.subtitle)
                                .padding(.top, 8)
                                .padding(.leading, 16)
                        }
                    }
                    .font(Theme.bodyFont(15))
                    .padding(.vertical)
                    .padding(.trailing)
                }
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    geometry.contentOffset.x + geometry.contentInsets.leading
                } action: { _, offset in
                    scrolledX = offset
                }
            }
            .background(Theme.card)
            .navigationTitle("Varianten im Vergleich")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schließen") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Toggle(isOn: $onlyDifferences) {
                        Label("Nur Unterschiede", systemImage: "line.3.horizontal.decrease")
                    }
                    .toggleStyle(.button)
                    .accessibilityIdentifier("variantTable.onlyDifferences")
                }
            }
        }
    }
}

// MARK: - A new variant by hand

/// Makes a copy of `origin` as its variant: the baker writes what he means
/// to change, the copy opens in the editor for the change itself.
struct NewVariantSheet: View {
    let origin: Recipe
    let onCreated: (NSManagedObjectID) -> Void

    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @State private var note = ""
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("z. B. mehr Salz, längere Stockgare", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                        .accessibilityIdentifier("variant.note")
                } header: {
                    Text("Was ist anders? (optional)")
                } footer: {
                    Text("Die Variante wird als Kopie von „\(origin.name)“ angelegt und bleibt mit dem Rezept verbunden: Ihre Backvorgänge erscheinen dort unter „Varianten“. Die Änderung selbst machst Du danach mit „Bearbeiten“.")
                }
            }
            .navigationTitle("Neue Variante")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Anlegen") { create() }
                        .accessibilityIdentifier("variant.create")
                }
            }
            .alert("Speichern fehlgeschlagen", isPresented: $saveFailed) {
                Button("OK", role: .cancel) { }
            }
        }
    }

    private func create() {
        let copy = RecipeExportData(recipe: origin).makeRecipe(in: viewContext)
        copy.name = AdjustedRecipe.variantName(original: origin.name, among: Recipe.allNames(in: viewContext))
        copy.origin = origin
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.variantNote = trimmed.isEmpty ? nil : trimmed
        // Like an adjusted copy, so a flour swap or a TA change on the
        // variant changes it in place instead of stacking a copy on a copy.
        copy.adjustedOn = Date()
        do {
            try viewContext.save()
            onCreated(copy.objectID)
            dismiss()
        } catch {
            viewContext.rollback()
            saveFailed = true
        }
    }
}
