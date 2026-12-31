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
