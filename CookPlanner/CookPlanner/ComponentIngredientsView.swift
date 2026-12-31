//
//  ComponentIngredientsView.swift
//  CookPlanner
//
//  What goes into one component, with the amounts for the portions being
//  cooked. Opens from a component on the plan, on the timeline and in the
//  cook mode, so the cook sees how much of an ingredient that several
//  components share belongs into this one — as BakePlanner does on a
//  tapped component.
//

import BakePlannerCore
import SwiftUI

/// The component a sheet shows; "" stands for the ingredients without one.
struct ComponentChoice: Identifiable, Hashable {
    let name: String
    var id: String { name }
}

struct ComponentIngredientsView: View {
    /// The dish as cooked, i.e. already scaled to the chosen portions.
    let dish: KitchenDish
    let component: String
    /// For how many the amounts are, when the recipe says for how many.
    var persons: Int? = nil

    @Environment(\.dismiss) private var dismiss

    private var ingredients: [KitchenIngredient] { dish.ingredients(of: component) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(ingredients) { ingredient in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(verbatim: ingredient.amountText())
                                .font(Theme.bodyFont(16).weight(.semibold).monospacedDigit())
                                .foregroundColor(Theme.accentText)
                                .frame(minWidth: 64, alignment: .trailing)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: ingredient.name)
                                    .font(Theme.bodyFont(16))
                                    .fixedSize(horizontal: false, vertical: true)
                                if !ingredient.note.isEmpty {
                                    Text(verbatim: ingredient.note)
                                        .font(Theme.bodyFont(13))
                                        .foregroundColor(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                    if ingredients.isEmpty {
                        Text("Diese Komponente hat keine Zutaten.")
                            .foregroundColor(.secondary)
                    }
                } footer: {
                    if let persons, !ingredients.isEmpty {
                        Text("Für \(persons) Personen")
                    }
                }
            }
            .navigationTitle(Text(verbatim: component.isEmpty ? String(localized: "Ohne Komponente") : component))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// A component's name that opens its ingredients when it has any, and
/// stays plain text otherwise.
struct ComponentNameButton: View {
    let dish: KitchenDish?
    let component: String
    @Binding var shown: ComponentChoice?

    var body: some View {
        if let dish, !component.isEmpty, !dish.ingredients(of: component).isEmpty {
            Button {
                shown = ComponentChoice(name: component)
            } label: {
                HStack(spacing: 3) {
                    Text(verbatim: component)
                    Image(systemName: "list.bullet.circle")
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: component))
            .accessibilityHint(Text("Zeigt die Zutaten dieser Komponente"))
        } else {
            Text(verbatim: component)
        }
    }
}

extension KitchenIngredient {
    /// The line as a step shows it, with the amount, its unit and the
    /// name held together: "3 EL Olivenöl" never breaks after the "3".
    var unbrokenLine: String {
        let quantity = amountText().replacingOccurrences(of: " ", with: "\u{00A0}")
        var text = quantity.isEmpty ? name : quantity + "\u{00A0}" + name
        if !note.isEmpty { text += " (\(note))" }
        return text
    }
}

extension Array where Element == KitchenIngredient {
    /// A step's ingredients on one line; a break falls only after a "·".
    var stepLine: String { map(\.unbrokenLine).joined(separator: "\u{00A0}· ") }
}

/// Buttons side by side that wrap onto the next line when the row is full.
struct WrappingRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(subviews, width: proposal.width ?? .infinity)
        let width = rows.map { row in row.reduce(0) { $0 + $1.width } + spacing * CGFloat(max(0, row.count - 1)) }.max() ?? 0
        let height = rows.map { $0.map(\.height).max() ?? 0 }.reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var index = 0
        var y = bounds.minY
        for row in arrange(subviews, width: bounds.width) {
            var x = bounds.minX
            for size in row {
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
                index += 1
            }
            y += (row.map(\.height).max() ?? 0) + spacing
        }
    }

    /// The subviews' sizes, row by row; one wider than the row gets it alone.
    private func arrange(_ subviews: Subviews, width: CGFloat) -> [[CGSize]] {
        var rows: [[CGSize]] = [[]]
        var x: CGFloat = 0
        for subview in subviews {
            var size = subview.sizeThatFits(.unspecified)
            size.width = min(size.width, width)
            if x > 0, x + size.width > width {
                rows.append([])
                x = 0
            }
            rows[rows.count - 1].append(size)
            x += size.width + spacing
        }
        return rows
    }
}
