import BakePlannerCore
import SwiftUI

struct TotalIngredientsView: View {
    /// The recipe's components with their ingredients. The card needs the
    /// components, not a flat list of ingredients: whether a row stands for
    /// another component depends on which component it is in.
    let components: [ComponentColumn]
    /// 1.0 is the recipe as stored.
    let scale: Double

    /// Settings → Rezepte → "Gesamtzutaten vollständig": water and salt
    /// included, each weighed line with its share of the whole flour.
    @AppStorage(AppSettingsKeys.totalIngredientsComplete) private var complete = AppSettings.defaultTotalIngredientsComplete

    static func totalIngredients(of components: [ComponentColumn]) -> [TotalIngredient] {
        TotalIngredientsList.totalIngredients(of: components)
    }

    static func aggregatedLines(of components: [ComponentColumn], scale: Double) -> [String] {
        TotalIngredientsList.aggregatedLines(of: components, scale: scale)
    }

    /// Grouped by the shelves of the shopping list, see ShoppingListCategory.
    private var shelves: [ShoppingListCategory.Shelf<String>] {
        TotalIngredientsList.shelves(of: components, scale: scale, complete: complete)
    }

    /// Whether any line carries a percentage, so the note on what they
    /// refer to only appears when there is something to explain.
    private var showsPercentages: Bool {
        complete && TotalIngredientsList.flourWeight(
            of: TotalIngredientsList.totalIngredients(of: components, complete: true)) > 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Gesamtzutaten")
                .font(Theme.brandFont(16))
                .foregroundColor(Theme.title)

            if showsPercentages {
                Text("Bäckerprozente bezogen auf das gesamte Mehl")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
            }

            ForEach(shelves) { shelf in
                Label(shelf.category.title, systemImage: shelf.category.systemImage)
                    .font(Theme.brandFont(15))
                    .foregroundColor(Theme.subtitle)
                    .padding(.top, 4)
                    .accessibilityAddTraits(.isHeader)

                ForEach(Array(shelf.items.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(Theme.bodyFont(15))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

/// The recipe's components, each with its own ingredient list, side by side —
/// with "Komponenten" as the heading of that same card.
///
/// Deliberately a `Grid` and not the `LazyVGrid` this used to be, for two
/// measured reasons.
///
/// A lazy grid reports its size only once its cells have been realised, and
/// inside the `GeometryReader` that wraps the public recipe screens that
/// arrived a layout pass too late: the card had been sized for its heading
/// alone (68 pt), so the heading ended up drawn 80 pt above the list it
/// introduces — inside the ingredients card above it. A recipe has a handful of
/// components, so laziness bought nothing here in the first place.
///
/// And `GridItem(alignment: .leading)` aligns leading *horizontally* while
/// centring vertically, so a two-ingredient column was centred against a
/// seven-ingredient one and the column titles came out on three different
/// lines — measured 72 pt apart on a 13-inch iPad. `Grid`'s `.topLeading`
/// puts them on one line.
struct ComponentColumnsView: View {

    let components: [ComponentColumn]
    /// 1.0 is the recipe as stored.
    let scale: Double
    /// Set by screens that offer the flour substitution: a flour line then
    /// becomes a button reporting its component and ingredient index — the
    /// indices into `components` as handed in.
    var onFlourTap: ((Int, Int) -> Void)? = nil
    /// Set by screens that offer the starter TA adjustment: a starter line
    /// (Anstellgut, Sauerteig, Lievito Madre) then becomes a button the same
    /// way, see StarterYieldAdjustment.
    var onStarterTap: ((Int, Int) -> Void)? = nil

    @Environment(\.horizontalSizeClass) private var hSize
    @Environment(\.dynamicTypeSize)     private var dynamicTypeSize

    /// Settings → Rezepte → "Bäckerprozente anzeigen".
    @AppStorage(AppSettingsKeys.bakersPercentages) private var showBakersPercentages = AppSettings.defaultBakersPercentages

    /// How many components stand side by side.
    ///
    /// Three on an iPad. On an iPhone the components stack: two columns gave
    /// about 200 pt each, which wrapped lines like "• 100 ml Weißwein · 50 %"
    /// after the unit and left the percentages dangling on lines of their
    /// own — longer to scroll, but every line stays whole. At the
    /// accessibility text sizes the iPad stacks too.
    private var columnCount: Int {
        if dynamicTypeSize.isAccessibilitySize { return 1 }
        return hSize == .regular ? 3 : 1
    }

    /// The components chunked into rows, since a `Grid` needs its rows spelled
    /// out where a `LazyVGrid` wrapped them by itself.
    private var rows: [[ComponentColumn]] {
        stride(from: 0, to: components.count, by: columnCount).map { start in
            Array(components[start ..< min(start + columnCount, components.count)])
        }
    }

    var body: some View {
        VStack(alignment: .leading) {
            Text("Komponenten")
                .font(Theme.brandFont(16))
                .foregroundColor(Theme.title)
                .padding([.bottom, .top], 5)

            if let tapHint {
                Text(tapHint)
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
                    .padding(.bottom, 4)
            }

            Grid(alignment: .topLeading, horizontalSpacing: 6, verticalSpacing: 6) {
                ForEach(Array(rows.enumerated()), id: \.offset) { rowIndex, row in
                    GridRow {
                        ForEach(Array(row.enumerated()), id: \.element.id) { columnIndex, component in
                            column(for: component, at: rowIndex * columnCount + columnIndex)
                        }

                        // A last row with fewer components keeps the column
                        // widths of a full one instead of stretching its cells.
                        if row.count < columnCount {
                            ForEach(row.count ..< columnCount, id: \.self) { _ in
                                Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
                            }
                        }
                    }
                }
            }
            // Deliberately not `.scrollsSidewaysAtLargeText()`: with a single
            // column at the accessibility sizes there is nothing to scroll
            // to, and the sideways scroll view stopped the ingredient lines
            // from wrapping — "• 213 g Weizenmehl 10" was clipped at the
            // card's edge instead of continuing on the next line.
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var hasFlour: Bool {
        components.contains { $0.ingredients.contains { FlourSubstitution.recognize($0.name) != nil } }
    }

    private var hasStarter: Bool {
        components.contains { $0.ingredients.contains(where: isAdjustableStarter) }
    }

    /// A starter from the jar, not a line that stands for one of this
    /// recipe's own components.
    private func isAdjustableStarter(_ ingredient: TotalIngredientData) -> Bool {
        StarterYieldAdjustment.recognize(ingredient, componentNames: components.map(\.name)) != nil
    }

    /// What tapping a line does, for the one-line hint above the columns.
    private var tapHint: LocalizedStringKey? {
        let flour = onFlourTap != nil && hasFlour
        let starter = onStarterTap != nil && hasStarter
        switch (flour, starter) {
        case (true, true):   return "Tippe auf ein Mehl, um es zu ersetzen, oder auf das Anstellgut, um seine TA anzupassen."
        case (true, false):  return "Tippe auf ein Mehl, um es zu ersetzen."
        case (false, true):  return "Tippe auf das Anstellgut, um seine TA anzupassen."
        case (false, false): return nil
        }
    }

    private func column(for component: ComponentColumn, at componentIndex: Int) -> some View {
        let flourWeight = showBakersPercentages ? BakersPercentage.flourWeight(of: component.ingredients) : 0

        return VStack(alignment: .leading) {
            Text(component.name)
                .font(Theme.brandFont(16))
                .padding([.bottom, .top], 5)

            VStack(alignment: .leading) {
                ForEach(Array(component.ingredients.enumerated()), id: \.offset) { ingredientIndex, ingredient in
                    let line = Text(lineText(for: ingredient, flourWeight: flourWeight))
                        .font(Theme.bodyFont(15))
                        .fixedSize(horizontal: false, vertical: true)

                    if let onFlourTap, FlourSubstitution.recognize(ingredient.name) != nil {
                        Button {
                            onFlourTap(componentIndex, ingredientIndex)
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                line
                                Image(systemName: "arrow.left.arrow.right.circle")
                                    .font(.caption)
                                    .foregroundColor(Theme.accentText)
                            }
                        }
                        // Plain, so the tap belongs to the line and not to the card.
                        .buttonStyle(.plain)
                        .accessibilityHint("Mehl ersetzen")
                    } else if let onStarterTap, isAdjustableStarter(ingredient) {
                        Button {
                            onStarterTap(componentIndex, ingredientIndex)
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                line
                                Image(systemName: "drop.circle")
                                    .font(.caption)
                                    .foregroundColor(Theme.accentText)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Anstellgut-TA anpassen")
                    } else {
                        line
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lineText(for ingredient: TotalIngredientData, flourWeight: Double) -> String {
        "• " + Rational.portionWithGrams(unit: ingredient.unit, name: ingredient.name,
                                   weight: ingredient.weight,
                                   num: ingredient.numerator,
                                   denom: ingredient.denominator,
                                   scale: scale)
            + ingredient.name.trimmingCharacters(in: .whitespaces)
            + BakersPercentage.suffix(for: ingredient, flourWeight: flourWeight)
    }
}
