import BakePlannerCore
import SwiftUI

/// What goes into one component, with the amounts for the portions being
/// cooked, as on the iPhone (ComponentIngredientsView there). Opens from a
/// component on the plan, on the timeline and in the cook mode, so the cook
/// sees how much of an ingredient that several components share belongs
/// into this one.
struct ComponentIngredientsSheet: View {
    /// The dish as cooked, i.e. already scaled to the chosen portions.
    let dish: KitchenDish
    let component: String
    /// For how many the amounts are, when the recipe says for how many.
    var persons: Int? = nil
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    private var ingredients: [KitchenIngredient] { dish.ingredients(of: component) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(ingredients, id: \.id) { ingredient in
                        HStack(alignment: .top, spacing: 12) {
                            Text(ingredient.amountText(locale: AppSettings.locale))
                                .fontWeight(.semibold)
                                .foregroundStyle(Palette.accentText(colorScheme))
                                .frame(width: 72, alignment: .trailing)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ingredient.name)
                                if !ingredient.note.isEmpty {
                                    Text(ingredient.note)
                                        .font(.footnote)
                                        .foregroundStyle(Palette.subtitle(colorScheme))
                                }
                            }
                        }
                    }
                    if ingredients.isEmpty {
                        Text(String(localized: "Diese Komponente hat keine Zutaten.", bundle: .module))
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                    if let persons, !ingredients.isEmpty {
                        Text(String(localized: "Für \(persons) Personen", bundle: .module))
                            .font(.footnote)
                            .foregroundStyle(Palette.subtitle(colorScheme))
                    }
                }
            }
            .navigationTitle(component.isEmpty ? String(localized: "Ohne Komponente", bundle: .module) : component)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
            }
        }
        .tint(Palette.accent(colorScheme))
    }
}

/// A component's name that opens its ingredients when it has any, and is
/// plain text otherwise (or without `onOpen`).
struct ComponentNameLink: View {
    let dish: KitchenDish?
    let component: String
    var onOpen: ((String) -> Void)? = nil
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        if let dish, let onOpen, !component.isEmpty, !dish.ingredients(of: component).isEmpty {
            Button {
                onOpen(component)
            } label: {
                HStack(spacing: 3) {
                    Text(component)
                    Image(systemName: "list.bullet")
                        .font(.caption2)
                }
                .foregroundStyle(Palette.accentText(colorScheme))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(component))
        } else {
            Text(component)
        }
    }
}
