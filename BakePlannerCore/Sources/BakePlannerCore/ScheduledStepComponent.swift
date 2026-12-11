//
//  ScheduledStepComponent.swift
//  BakePlannerCore
//

import Foundation

/// Which component a planned step mixes, and the ingredient list that goes
/// with it.
///
/// Shared by the list of planned steps (the "i" button) and by the reminders,
/// which carry the same list in their text so it can be read off the lock
/// screen while weighing out.
public enum ScheduledStepComponent {

    // MARK: Finding the component

    /// Which component a step mixes.
    ///
    /// The stored `componentName` wins when the instruction has one; only the
    /// recipe import fills it in. Recipes typed in by hand have none, so their
    /// steps are matched by wording instead: "Vorteig A herstellen" names the
    /// component it prepares. When several component names occur in the text,
    /// the one mentioned first wins, and among names starting at the same spot
    /// the longer one — so "Vorteig A" beats "Vorteig".
    public static func componentName(
        stored: String?,
        instructionText: String,
        among componentNames: [String]
    ) -> String? {
        if let stored, componentNames.contains(stored) {
            return stored
        }

        let text = instructionText.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)

        var bestName: String?
        var bestPosition = text.endIndex
        var bestLength = 0

        for name in componentNames {
            let needle = name
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            guard !needle.isEmpty, let range = text.range(of: needle) else { continue }

            let isEarlier = range.lowerBound < bestPosition
            let isLongerAtSameSpot = range.lowerBound == bestPosition && needle.count > bestLength
            if isEarlier || isLongerAtSameSpot {
                bestName = name
                bestPosition = range.lowerBound
                bestLength = needle.count
            }
        }

        return bestName
    }

    /// In a recipe with a single component every step works on that one,
    /// so the ingredients belong where they are weighed: the first step in
    /// step order that is not the oven's. Matching by wording would hang
    /// the list on whichever step happens to repeat the component's name —
    /// a starter's "Anstellgut bei 26 °C reifen lassen" instead of the
    /// mixing before it. Nil for a recipe with several components, whose
    /// steps are matched by name.
    public static func singleComponentStep(_ steps: [(step: Double, instruction: String)]) -> Double? {
        steps.sorted { $0.step < $1.step }
            .first {
                !BakePlanValidator.isPreheatInstruction($0.instruction)
                    && !BakePlanValidator.isBakingStartInstruction($0.instruction)
            }?.step
    }

    /// The part of a single component's list that belongs to `step`: the
    /// ingredients the step names, plus at the first working step the ones
    /// no step names (`IngredientMentions`). When the first working step
    /// names none — "Alle Zutaten verkneten" — the whole list stays there
    /// (`singleComponentStep`). Nil for a step without ingredients.
    static func singleComponentColumn(_ column: ComponentColumn, step: Double,
                                      steps: [(step: Double, instruction: String)]) -> ComponentColumn? {
        guard let indices = IngredientMentions.ingredientIndices(
            forStep: step, steps: steps, ingredientNames: column.ingredients.map(\.name)
        ) else {
            return singleComponentStep(steps) == step ? column : nil
        }
        guard !indices.isEmpty else { return nil }
        return ComponentColumn(id: column.id, name: column.name,
                               ingredients: indices.map { column.ingredients[$0] })
    }

    /// The component one of the user's own recipes mixes in the given step.
    ///
    /// `step` is the step number a planned step remembers; it leads back to
    /// the instruction and its stored component name. `instructionText` is the
    /// wording to fall back on.
    public static func column(for recipe: RecipeExportData, step: Double?, instructionText: String) -> ComponentColumn? {
        let instruction = recipe.instructions.first { $0.step == step }
        return column(for: recipe, storedComponentName: instruction?.componentName,
                      instructionText: instructionText, step: step)
    }

    /// The component one of the user's own recipes mixes in a step whose
    /// stored component name is `storedComponentName`. With `step` given, a
    /// single-component recipe shows at each step the ingredients it names
    /// (`singleComponentColumn`); without it, the wording decides.
    public static func column(for recipe: RecipeExportData, storedComponentName: String?,
                              instructionText: String, step: Double? = nil) -> ComponentColumn? {
        if recipe.components.count == 1, let step {
            guard let column = ComponentColumn.columns(of: recipe).first else { return nil }
            return singleComponentColumn(column, step: step,
                                         steps: recipe.instructions.map { (step: $0.step, instruction: $0.instruction) })
        }
        guard let name = componentName(
            stored: storedComponentName,
            instructionText: instructionText,
            among: recipe.components.map(\.name)
        ) else { return nil }
        return ComponentColumn.columns(of: recipe).first { $0.name == name }
    }

    /// The component a public recipe mixes in the given step.
    public static func column(for recipe: RecipeFB, step: Double?, instructionText: String) -> ComponentColumn? {
        let instruction = recipe.instructions.first { $0.step == step }
        return column(for: recipe, instruction: instruction, instructionText: instructionText)
    }

    /// The component a public recipe mixes in `instruction`; a recipe with
    /// one component shows it at its first working step only.
    public static func column(for recipe: RecipeFB, instruction: InstructionFB?, instructionText: String) -> ComponentColumn? {
        if recipe.components.count == 1, let instruction {
            guard let column = ComponentColumn.columns(of: recipe.components).first else { return nil }
            return singleComponentColumn(column, step: instruction.step,
                                         steps: recipe.instructions.map { (step: $0.step, instruction: $0.instruction) })
        }
        guard let name = componentName(
            stored: instruction?.componentName,
            instructionText: instructionText,
            among: recipe.components.map(\.name)
        ), let component = recipe.components.first(where: { $0.name == name }) else { return nil }
        return ComponentColumn.columns(of: [component]).first
    }

    // MARK: Reminder text

    /// The ingredient list as it goes into a reminder, headed by the
    /// component's name — or `nil` when the component has no ingredients, so a
    /// reminder never ends in an empty heading.
    ///
    /// Uses the in-app language, like every other reminder text, since the
    /// notification is composed outside SwiftUI.
    public static func ingredientsText(for component: ComponentColumn, scale: Double) -> String? {
        guard !component.ingredients.isEmpty else { return nil }

        let heading = String(
            format: String(localized: "Zutaten für „%@“:", bundle: AppSettings.localizationBundle, locale: AppSettings.locale),
            component.name
        )
        let lines = component.ingredients.map { ingredient in
            "• " + Rational.portionWithGrams(unit: ingredient.unit, name: ingredient.name,
                                       weight: ingredient.weight,
                                       num: ingredient.numerator,
                                       denom: ingredient.denominator,
                                       scale: scale)
                + ingredient.name
        }
        return ([heading] + lines).joined(separator: "\n")
    }
}
