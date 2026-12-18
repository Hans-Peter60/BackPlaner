import BakePlannerCore
import SwiftUI

/// The cook's matches of ingredient names to foods, name key → food id,
/// as one setting (the iPhone keeps the same in its synced settings).
enum NutritionAssignments {
    static let key = "settings.nutritionAssignments"

    static var current: [String: String] { KitchenNutritionAssignments.decode(SettingsFile.text(key)) }

    static func set(_ value: String?, for nameKey: String) {
        var map = current
        map[nameKey] = value
        SettingsFile.set(KitchenNutritionAssignments.encode(map), forKey: key)
    }
}

/// The language of the food names: the app's.
private var foodLanguage: String? { AppSettings.locale.language.languageCode?.identifier }

/// "ca. 640 kcal pro Portion", or for the whole dish.
func nutritionSummary(_ estimate: KitchenNutrition.Estimate) -> String {
    if let perServing = estimate.perServing {
        return String(localized: "ca. \(perServing.roundedKcal) kcal pro Portion", bundle: .module)
    }
    return String(localized: "ca. \(estimate.total.roundedKcal) kcal für das Gericht", bundle: .module)
}

/// The estimate of a dish's energy and macronutrients (the iPhone's
/// DishNutritionView): per portion when the recipe says for how many, else
/// for the amount cooked; every ingredient with its match, to match by
/// hand or leave out.
struct DishNutritionView: View {
    /// The dish as the recipe gives it when it says for how many, else
    /// scaled to the amount cooked.
    let dish: KitchenDish
    @State var assignments = NutritionAssignments.current
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    private var isSample: Bool { dish.source == .sample }

    var body: some View {
        let estimate = KitchenNutrition.estimate(dish, assignments: assignments)
        NavigationStack {
            List {
                summarySection(estimate)
                if !estimate.unresolved.isEmpty {
                    Section {
                        ForEach(estimate.unresolved, id: \.id) { line in row(line) }
                    } header: {
                        Text(String(localized: "Nicht erkannt", bundle: .module))
                    } footer: {
                        Text(String(localized: "Tippe eine Zutat an und wähle, was sie ist. Die Zuordnung gilt für jedes Gericht mit dieser Zutat.", bundle: .module))
                    }
                }
                Section {
                    ForEach(estimate.lines.filter { !$0.isUnresolved && $0.status != .noAmount }, id: \.id) { line in row(line) }
                } header: {
                    Text(String(localized: "Zutaten", bundle: .module))
                } footer: {
                    if !estimate.withoutAmount.isEmpty {
                        let names = estimate.withoutAmountNames.joined(separator: ", ")
                        Text(String(localized: "Ohne Menge, nicht gezählt: \(names /*%@*/)", bundle: .module))
                    }
                }
            }
            .navigationTitle(String(localized: "Nährwerte", bundle: .module))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Fertig", bundle: .module)) { dismiss() }
                }
            }
        }
    }

    private func summarySection(_ estimate: KitchenNutrition.Estimate) -> some View {
        let shown = estimate.perServing ?? estimate.total
        return Section {
            VStack(alignment: .leading, spacing: 8) {
                Text(String(localized: "ca. \(shown.roundedKcal) kcal", bundle: .module))
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundStyle(Palette.title(colorScheme))
                if let servings = estimate.servings, servings > 0 {
                    Text(String(localized: "pro Portion · Rezept für \(servings) Personen", bundle: .module))
                        .font(.subheadline)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                } else {
                    Text(String(localized: "für das ganze Gericht", bundle: .module))
                        .font(.subheadline)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
                HStack(alignment: .top, spacing: 0) {
                    macro(String(localized: "Eiweiß", bundle: .module), shown.protein)
                    macro(String(localized: "Fett", bundle: .module), shown.fat)
                    macro(String(localized: "Kohlenhydrate", bundle: .module), shown.carbohydrates)
                }
                if estimate.perServing != nil {
                    Text(String(localized: "Ganzes Gericht: ca. \(estimate.total.roundedKcal) kcal", bundle: .module))
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
            .padding(.vertical, 4)
        } footer: {
            Text(String(localized: "Aus \(estimate.countedCount) von \(estimate.measuredCount) Zutaten mit Menge. Ein Schätzwert aus typischen Nährwerten der rohen Zutaten, keine Nährwertangabe.", bundle: .module))
        }
    }

    private func macro(_ title: String, _ grams: Double) -> some View {
        let shown = IngredientDraft.text(for: NutritionValues.roundedGrams(grams))
        return VStack(alignment: .leading, spacing: 2) {
            Text(String(localized: "\(shown /*%@*/) g", bundle: .module))
                .font(.headline)
            Text(title)
                .font(.caption)
                .foregroundStyle(Palette.subtitle(colorScheme))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ line: KitchenNutrition.Line) -> some View {
        NavigationLink {
            FoodPickerView(line: line, current: assignments[line.key]) { value in
                NutritionAssignments.set(value, for: line.key)
                assignments = NutritionAssignments.current
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(line.ingredient.line(locale: AppSettings.locale))
                    Text(detail(line))
                        .font(.caption)
                        .foregroundStyle(line.isUnresolved ? Palette.danger(colorScheme) : Palette.subtitle(colorScheme))
                }
                Spacer()
                if line.status == .counted && line.values.kcal > 0 {
                    Text(verbatim: "\(line.values.roundedKcal) kcal")
                        .font(.subheadline)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
    }

    private func detail(_ line: KitchenNutrition.Line) -> String {
        switch line.status {
        case .unknownFood:
            return String(localized: "Unbekannte Zutat – antippen zum Zuordnen", bundle: .module)
        case .unknownUnit:
            let unit = line.ingredient.unit
            return isSample
                ? String(localized: "„\(unit /*%@*/)“ lässt sich nicht in Gramm umrechnen", bundle: .module)
                : String(localized: "„\(unit /*%@*/)“ lässt sich nicht in Gramm umrechnen – im Gericht in g oder ml angeben", bundle: .module)
        case .notCounted:
            return String(localized: "Nicht gezählt", bundle: .module)
        case .noAmount, .counted:
            guard let food = line.food else { return "" }
            var text = food.name(languageCode: foodLanguage)
            if let grams = line.grams {
                let whole = Int(grams.rounded())
                text += " · " + String(localized: "\(whole) g", bundle: .module)
            }
            if line.isFryingFat {
                text += " · " + String(localized: "Frittierfett, ein Zehntel gezählt", bundle: .module)
            }
            if line.isAssigned {
                text += " · " + String(localized: "von Dir zugeordnet", bundle: .module)
            }
            return text
        }
    }
}

/// Choosing the food an ingredient is, or leaving it out.
struct FoodPickerView: View {
    let line: KitchenNutrition.Line
    let current: String?
    /// A food id, `KitchenNutrition.notCountedID`, or nil to match automatically again.
    let choose: (String?) -> Void
    @State var search = ""
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        List {
            Section {
                Button {
                    choose(KitchenNutrition.notCountedID)
                    dismiss()
                } label: {
                    checkRow(String(localized: "Nicht zählen", bundle: .module), detail: nil,
                             selected: current == KitchenNutrition.notCountedID)
                }
                if current != nil {
                    Button(String(localized: "Automatisch erkennen", bundle: .module)) {
                        choose(nil)
                        dismiss()
                    }
                }
            } footer: {
                Text(String(localized: "„Nicht zählen“ passt für Fett zum Ausbacken, eine Marinade, die abgegossen wird, oder Wasser zum Kochen.", bundle: .module))
            }
            Section {
                ForEach(KitchenFoodTable.search(search, languageCode: foodLanguage), id: \.id) { food in
                    Button {
                        choose(food.id)
                        dismiss()
                    } label: {
                        let kcal = Int(food.per100g.kcal.rounded())
                        checkRow(food.name(languageCode: foodLanguage),
                                 detail: String(localized: "\(kcal) kcal je 100 g", bundle: .module),
                                 selected: current == food.id || (current == nil && line.food?.id == food.id))
                    }
                }
            }
        }
        .searchable(text: $search, prompt: String(localized: "Lebensmittel suchen", bundle: .module))
        .navigationTitle(line.ingredient.name)
    }

    private func checkRow(_ title: String, detail: String?, selected: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .foregroundStyle(Palette.title(colorScheme))
                if let detail {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
            Spacer()
            if selected {
                Image(systemName: "checkmark")
                    .foregroundStyle(Palette.accentText(colorScheme))
            }
        }
    }
}
