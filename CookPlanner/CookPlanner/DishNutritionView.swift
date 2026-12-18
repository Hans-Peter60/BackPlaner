//
//  DishNutritionView.swift
//  CookPlanner
//
//  The estimate of a dish's energy and macronutrients (KitchenNutrition,
//  CookPlanner Pro): per portion when the recipe says for how many, else
//  for the amount cooked; every ingredient with what it was matched to,
//  and a way to match it by hand or leave it out. The cook's matches are
//  kept by name in the settings, so they travel with iCloud and hold for
//  every dish that names the ingredient the same way.
//

import BakePlannerCore
import SwiftUI

/// The cook's matches, name key → food id, as one setting.
enum NutritionAssignments {
    static let key = "settings.nutritionAssignments"
}

extension KitchenNutrition.Estimate {
    /// "ca. 640 kcal pro Portion", or for the whole dish.
    var summary: String {
        if let perServing {
            return String(localized: "ca. \(perServing.roundedKcal) kcal pro Portion")
        }
        return String(localized: "ca. \(total.roundedKcal) kcal für das Gericht")
    }
}

/// The language of the food names: the app's.
private var foodLanguage: String? { AppSettings.locale.language.languageCode?.identifier }

struct DishNutritionView: View {

    /// The dish as the recipe gives it when it says for how many, else
    /// scaled to the amount cooked.
    let dish: KitchenDish
    /// The dish is not the cook's to change (an example).
    var isSample = false

    @Environment(\.dismiss) private var dismiss
    @AppStorage(NutritionAssignments.key) private var assignmentsText = ""
    @State private var choosing: KitchenNutrition.Line?

    private var assignments: [String: String] { KitchenNutritionAssignments.decode(assignmentsText) }
    private var estimate: KitchenNutrition.Estimate { KitchenNutrition.estimate(dish, assignments: assignments) }

    var body: some View {
        let estimate = estimate
        NavigationStack {
            List {
                summarySection(estimate)
                if !estimate.unresolved.isEmpty {
                    Section {
                        ForEach(estimate.unresolved) { line in row(line) }
                    } header: {
                        Text("Nicht erkannt")
                    } footer: {
                        Text("Tippe eine Zutat an und wähle, was sie ist. Die Zuordnung gilt für jedes Gericht mit dieser Zutat.")
                    }
                }
                Section {
                    ForEach(estimate.lines.filter { !$0.isUnresolved && $0.status != .noAmount }) { line in row(line) }
                } header: {
                    Text("Zutaten")
                } footer: {
                    if !estimate.withoutAmount.isEmpty {
                        Text("Ohne Menge, nicht gezählt: \(estimate.withoutAmountNames.joined(separator: ", "))")
                    }
                }
            }
            .navigationTitle("Nährwerte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
            .sheet(item: $choosing) { line in
                FoodPickerView(line: line, assignments: assignments) { newValue in
                    var map = assignments
                    map[line.key] = newValue
                    assignmentsText = KitchenNutritionAssignments.encode(map)
                }
            }
        }
    }

    private func summarySection(_ estimate: KitchenNutrition.Estimate) -> some View {
        let shown = estimate.perServing ?? estimate.total
        return Section {
            VStack(alignment: .leading, spacing: 10) {
                Text("ca. \(shown.roundedKcal) kcal")
                    .font(Theme.brandFont(28))
                    .foregroundColor(Theme.title)
                if let servings = estimate.servings, servings > 0 {
                    Text("pro Portion · Rezept für \(servings) Personen")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.subtitle)
                } else {
                    Text("für das ganze Gericht")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.subtitle)
                }
                HStack(alignment: .top, spacing: 0) {
                    macro("Eiweiß", shown.protein)
                    macro("Fett", shown.fat)
                    macro("Kohlenhydrate", shown.carbohydrates)
                }
                if estimate.perServing != nil {
                    Text("Ganzes Gericht: ca. \(estimate.total.roundedKcal) kcal")
                        .font(Theme.bodyFont(13))
                        .foregroundColor(Theme.subtitle)
                }
            }
            .padding(.vertical, 4)
        } footer: {
            Text("Aus \(estimate.countedCount) von \(estimate.measuredCount) Zutaten mit Menge. Ein Schätzwert aus typischen Nährwerten der rohen Zutaten, keine Nährwertangabe.")
        }
    }

    private func macro(_ title: LocalizedStringKey, _ grams: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(NutritionValues.roundedGrams(grams).formatted(.number.precision(.fractionLength(0...1)))) g")
                .font(Theme.bodyFont(17).weight(.semibold))
                .foregroundColor(Theme.cardTitle)
            Text(title)
                .font(Theme.bodyFont(12))
                .foregroundColor(Theme.subtitle)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ line: KitchenNutrition.Line) -> some View {
        Button {
            choosing = line
        } label: {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: line.ingredient.line())
                        .font(Theme.bodyFont(15))
                        .foregroundColor(Theme.cardTitle)
                    Text(detail(line))
                        .font(Theme.bodyFont(12))
                        .foregroundColor(line.isUnresolved ? Theme.warning : Theme.subtitle)
                }
                Spacer()
                if line.status == .counted, line.values.kcal > 0 {
                    Text(verbatim: "\(line.values.roundedKcal) kcal")
                        .font(Theme.bodyFont(14).monospacedDigit())
                        .foregroundColor(Theme.subtitle)
                }
            }
            // The whole row answers a tap, not only its text.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func detail(_ line: KitchenNutrition.Line) -> String {
        switch line.status {
        case .unknownFood:
            return String(localized: "Unbekannte Zutat – antippen zum Zuordnen")
        case .unknownUnit:
            let unit = line.ingredient.unit
            return isSample
                ? String(localized: "„\(unit)“ lässt sich nicht in Gramm umrechnen")
                : String(localized: "„\(unit)“ lässt sich nicht in Gramm umrechnen – im Gericht in g oder ml angeben")
        case .notCounted:
            return String(localized: "Nicht gezählt")
        case .noAmount, .counted:
            guard let food = line.food else { return "" }
            var text = food.name(languageCode: foodLanguage)
            if let grams = line.grams {
                text += " · " + String(localized: "\(Int(grams.rounded())) g")
            }
            if line.isFryingFat {
                text += " · " + String(localized: "Frittierfett, ein Zehntel gezählt")
            }
            if line.isAssigned {
                text += " · " + String(localized: "von Dir zugeordnet")
            }
            return text
        }
    }
}

/// Choosing the food an ingredient is, or leaving it out.
private struct FoodPickerView: View {

    let line: KitchenNutrition.Line
    let assignments: [String: String]
    /// A food id, `KitchenNutrition.notCountedID`, or nil to match automatically again.
    let choose: (String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    private var current: String? { assignments[line.key] }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        choose(KitchenNutrition.notCountedID)
                        dismiss()
                    } label: {
                        checkRow(Text("Nicht zählen"), selected: current == KitchenNutrition.notCountedID)
                    }
                    if current != nil {
                        Button {
                            choose(nil)
                            dismiss()
                        } label: {
                            Text("Automatisch erkennen")
                        }
                    }
                } footer: {
                    Text("„Nicht zählen“ passt für Fett zum Ausbacken, eine Marinade, die abgegossen wird, oder Wasser zum Kochen.")
                }
                Section {
                    ForEach(KitchenFoodTable.search(search, languageCode: foodLanguage)) { food in
                        Button {
                            choose(food.id)
                            dismiss()
                        } label: {
                            checkRow(Text(verbatim: food.name(languageCode: foodLanguage)),
                                     selected: current == food.id || (current == nil && line.food?.id == food.id),
                                     detail: String(localized: "\(Int(food.per100g.kcal.rounded())) kcal je 100 g"))
                        }
                    }
                }
            }
            .searchable(text: $search, prompt: Text("Lebensmittel suchen"))
            .navigationTitle(Text(verbatim: line.ingredient.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
            }
        }
    }

    private func checkRow(_ title: Text, selected: Bool, detail: String? = nil) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                title.foregroundColor(Theme.cardTitle)
                if let detail {
                    Text(verbatim: detail)
                        .font(.footnote)
                        .foregroundColor(Theme.subtitle)
                }
            }
            Spacer()
            if selected {
                Image(systemName: "checkmark").foregroundColor(Theme.accentText)
            }
        }
        .contentShape(Rectangle())
    }
}

#Preview {
    var dish = KitchenSampleDishes.lachs
    dish.servings = 2
    return DishNutritionView(dish: dish, isSample: true)
}
