//
//  RecipeEditorDraft.swift
//  BakePlannerCore
//
//  A recipe as the Android app's editor holds it while the user types: its
//  details, the components with their ingredients and the steps as text,
//  turned into a recipe on saving. Every change the editor offers —
//  adding, changing and removing a component, an ingredient or a step —
//  is a method here, addressed by id, so the editor's form stays a thin
//  layer and the rules are covered by tests.
//

import Foundation

/// A recipe as the editor holds it: text the user types, turned into a
/// recipe on saving.
public struct RecipeEditorDraft {
    public var name: String
    public var summary: String
    public var rating: Int
    public var tags: String
    public var components: [Component]
    public var steps: [Step]
    /// The recipe's picture, as the app keeps pictures (JPEG).
    public var image: Data?
    /// Days between two plans the app makes on its own; 0 for none.
    public var recurrenceIntervalDays: Int
    /// Whether the recipe feeds a starter, for the rhythm's wording.
    public let isStarter: Bool

    /// A draft of `content`, or of a new recipe with one empty component.
    public init(_ content: RecipeExportData?) {
        recurrenceIntervalDays = content?.recurrenceIntervalDays ?? 0
        isStarter = content.map { StarterRecipe.isStarterFeeding($0) } ?? false
        name = content?.name ?? ""
        image = content?.image
        summary = content?.summary ?? ""
        rating = content?.rating ?? 0
        tags = content?.tags.joined(separator: ", ") ?? ""
        components = content?.components.map(Component.init) ?? [Component()]
        steps = content?.instructions.map(Step.init) ?? []
    }

    /// A name, every amount readable and every step complete.
    public var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && components.allSatisfy { $0.ingredients.allSatisfy(\.isValid) }
            && steps.allSatisfy(\.isValid)
    }

    // MARK: Components

    public func component(_ id: UUID) -> Component? {
        components.first { $0.id == id }
    }

    /// A new component with one empty ingredient at the end; its id.
    @discardableResult
    public mutating func addComponent() -> UUID {
        let component = Component()
        components.append(component)
        return component.id
    }

    /// Changes the component with this id; nothing happens once it is gone.
    public mutating func updateComponent(_ id: UUID, _ change: (inout Component) -> Void) {
        guard let index = components.firstIndex(where: { $0.id == id }) else { return }
        change(&components[index])
    }

    /// Removes the component with its ingredients; an unknown id is ignored.
    public mutating func removeComponent(_ id: UUID) {
        components.removeAll { $0.id == id }
    }

    // MARK: Ingredients

    public func ingredient(_ id: UUID, in componentID: UUID) -> Ingredient? {
        component(componentID)?.ingredients.first { $0.id == id }
    }

    /// A new empty ingredient at the end of the component; its id, nil when
    /// the component is gone.
    @discardableResult
    public mutating func addIngredient(to componentID: UUID) -> UUID? {
        guard component(componentID) != nil else { return nil }
        let ingredient = Ingredient()
        updateComponent(componentID) { $0.ingredients.append(ingredient) }
        return ingredient.id
    }

    /// Changes the ingredient with this id; nothing happens once it or its
    /// component is gone.
    public mutating func updateIngredient(_ id: UUID, in componentID: UUID, _ change: (inout Ingredient) -> Void) {
        updateComponent(componentID) { component in
            guard let index = component.ingredients.firstIndex(where: { $0.id == id }) else { return }
            change(&component.ingredients[index])
        }
    }

    /// Removes the ingredient; an unknown id is ignored.
    public mutating func removeIngredient(_ id: UUID, from componentID: UUID) {
        updateComponent(componentID) { $0.ingredients.removeAll { $0.id == id } }
    }

    // MARK: Steps

    public func step(_ id: UUID) -> Step? {
        steps.first { $0.id == id }
    }

    /// A new step after the last, as the next whole step number; its id.
    @discardableResult
    public mutating func addStep() -> UUID {
        let next = (steps.compactMap { $0.step.map { Int($0) } }.max() ?? 0) + 1
        let step = Step(step: Double(next))
        steps.append(step)
        return step.id
    }

    /// A sub-step of the last step — 3.1 after 3, 3.2 after 3.1 — as the
    /// iPhone numbers on after a sub-step; its id, nil without any step.
    @discardableResult
    public mutating func addSubStep() -> UUID? {
        guard let last = steps.compactMap(\.step).max() else { return nil }
        let step = Step(step: (last * 10).rounded() / 10 + 0.1)
        steps.append(step)
        return step.id
    }

    /// Changes the step with this id; nothing happens once it is gone.
    public mutating func updateStep(_ id: UUID, _ change: (inout Step) -> Void) {
        guard let index = steps.firstIndex(where: { $0.id == id }) else { return }
        change(&steps[index])
    }

    /// Removes the step; an unknown id is ignored.
    public mutating func removeStep(_ id: UUID) {
        steps.removeAll { $0.id == id }
    }

    // MARK: Saving

    /// The recipe this draft describes. What the editor does not show — the
    /// link, the preparation time — comes from `original`.
    public func content(keeping original: RecipeExportData?) -> RecipeExportData {
        RecipeExportData(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            summary: summary,
            urlLink: original?.urlLink,
            prepTime: original?.prepTime ?? 0,
            totalWeight: 0,
            tags: tags.split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty },
            rating: rating,
            recurrenceIntervalDays: recurrenceIntervalDays,
            image: image,
            components: components.enumerated().map { index, component in
                RecipeExportComponent(name: component.name.trimmingCharacters(in: .whitespacesAndNewlines),
                                      number: index + 1,
                                      ingredients: component.ingredients.enumerated().map { number, ingredient in
                                          ingredient.ingredient(number: number + 1)
                                      })
            },
            instructions: steps.sorted { ($0.step ?? 0) < ($1.step ?? 0) }.map(\.instruction)
        )
        // A fold line typed by hand ("nach 30 und 60 Minuten dehnen und
        // falten") becomes one sub-step per fold, as on the iPhone.
        .expandingTimedFolds()
        .recalculated()
    }
}

extension RecipeEditorDraft {

    /// A component as typed: its name and ingredients.
    public struct Component: Identifiable {
        public let id = UUID()
        public var name = ""
        public var ingredients: [Ingredient] = [Ingredient()]

        public init() {}

        public init(_ component: RecipeExportComponent) {
            name = component.name
            ingredients = component.ingredients.map(Ingredient.init)
        }
    }

    /// An ingredient as typed: amount, unit and name.
    public struct Ingredient: Identifiable {
        public let id = UUID()
        public var amount = ""
        public var unit = ""
        public var name = ""
        /// The amount as stored and as first shown: kept as it was while the
        /// text is untouched, so "1/1" of a whole component stays exactly that.
        private var stored: (text: String, value: IngredientAmountText)?

        public init() {}

        public init(_ ingredient: RecipeExportIngredient) {
            let value = IngredientAmountText(weight: ingredient.weight, numerator: ingredient.num,
                                             denominator: ingredient.denom)
            amount = IngredientAmountText.text(weight: ingredient.weight, numerator: ingredient.num,
                                               denominator: ingredient.denom)
            unit = ingredient.unit ?? ""
            name = ingredient.name
            stored = (amount, value)
        }

        /// The amount reads as a weight, a fraction or nothing.
        public var isValid: Bool { value != nil }

        private var value: IngredientAmountText? {
            if let stored, stored.text == amount { return stored.value }
            return IngredientAmountText.parse(amount)
        }

        public func ingredient(number: Int) -> RecipeExportIngredient {
            let value = value ?? IngredientAmountText(weight: 0, numerator: 0, denominator: 0)
            let unit = unit.trimmingCharacters(in: .whitespacesAndNewlines)
            return RecipeExportIngredient(name: name.trimmingCharacters(in: .whitespacesAndNewlines), number: number,
                                          unit: unit.isEmpty ? nil : unit, weight: value.weight, normWeight: 0,
                                          num: value.numerator, denom: value.denominator)
        }
    }

    /// A step as typed: number, text, duration, window and oven.
    public struct Step: Identifiable {
        public let id = UUID()
        public var text = ""
        public var minutes = ""
        /// The step number as typed: "3" or "3.1" (a comma does as well).
        public var numberText: String
        /// The step's time window as typed, both empty for a fixed duration.
        public var minimumText = ""
        public var maximumText = ""
        /// The oven's settings as typed: degrees Celsius, the temperature the
        /// heat falls to; steam 0 = not stated, 1 = with, 2 = without.
        public var ovenTemperatureText = ""
        public var ovenFallingText = ""
        public var steamChoice = 0
        public var bakeFlag = false
        public var componentName: String?

        public init(step: Double) {
            numberText = Self.numberText(for: step)
        }

        public init(_ instruction: RecipeExportInstruction) {
            text = instruction.instruction
            minutes = instruction.duration == 0 ? "" : String(instruction.duration)
            numberText = Self.numberText(for: instruction.step)
            minimumText = instruction.durationWindow.map { String($0.lowerBound) } ?? ""
            maximumText = instruction.durationWindow.map { String($0.upperBound) } ?? ""
            // A step without stored settings starts with what its wording says,
            // as on the iPhone; saving keeps it.
            let oven = instruction.oven ?? BakePlan.suggestedOvenSettings(in: instruction.instruction)
            ovenTemperatureText = oven?.temperature.map(String.init) ?? ""
            ovenFallingText = oven?.fallingTo.map(String.init) ?? ""
            steamChoice = oven?.steam.map { $0 ? 1 : 2 } ?? 0
            bakeFlag = instruction.bakeFlag
            componentName = instruction.componentName
        }

        /// The window typed, when both bounds are there and in order.
        public var durationWindow: ClosedRange<Int>? {
            DurationWindow.range(minimum: Self.bound(minimumText), maximum: Self.bound(maximumText))
        }

        /// Both bounds empty, or both durations in order.
        public var hasValidWindow: Bool {
            let minimumEmpty = minimumText.trimmingCharacters(in: .whitespaces).isEmpty
            let maximumEmpty = maximumText.trimmingCharacters(in: .whitespaces).isEmpty
            if minimumEmpty && maximumEmpty { return true }
            return durationWindow != nil
        }

        /// Whether the step is the oven's: it bakes, preheats or names an oven
        /// temperature as typed, or already carries oven settings.
        public var isOvenStep: Bool {
            oven != nil
                || BakePlanValidator.isBakingStartInstruction(text)
                || BakePlanValidator.isPreheatInstruction(text)
                || BakePlan.ovenTemperatureCelsius(in: text) != nil
        }

        /// The window is for steps the plan may stretch, not the oven's; a
        /// typed window stays visible whatever the wording.
        public var showsWindow: Bool { !isOvenStep || durationWindow != nil }

        /// The oven settings typed, nil when all are empty.
        public var oven: OvenSettings? {
            OvenSettings.from(temperature: Self.degrees(ovenTemperatureText),
                              fallingTo: Self.degrees(ovenFallingText),
                              steam: steamChoice == 0 ? nil : steamChoice == 1)
        }

        /// Every typed temperature is a whole number of degrees.
        public var hasValidOven: Bool {
            [ovenTemperatureText, ovenFallingText].allSatisfy {
                $0.trimmingCharacters(in: .whitespaces).isEmpty || Self.degrees($0) != nil
            }
        }

        /// A temperature as typed, nil when empty or no number.
        private static func degrees(_ text: String) -> Int? {
            let trimmed = text.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, let value = Int(trimmed), value > 0,
                  Plausible.temperatureRange.contains(Double(value)) else { return nil }
            return value
        }

        /// A bound as typed, nil when empty or no duration.
        private static func bound(_ text: String) -> Int? {
            let trimmed = text.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, let minutes = DurationInput.minutes(from: trimmed), minutes > 0 else { return nil }
            return minutes
        }

        /// "3" or "3.1": the number rounded to a tenth. Rounded, not cut off
        /// — a stored 4.1999999 is the step 4.2, and cutting it to 4.1 would
        /// renumber the step on saving.
        public static func numberText(for step: Double) -> String {
            let tenths = Int((step * 10).rounded())
            return tenths % 10 == 0 ? "\(tenths / 10)" : "\(tenths / 10).\(tenths % 10)"
        }

        /// The step number, nil for text that is none.
        public var step: Double? {
            let trimmed = numberText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
            // Bounded as the store keeps it: "1e30" or "inf" would trap in Int().
            guard let value = Double(trimmed), value.isFinite, value >= 0, value <= 999 else { return nil }
            return value
        }

        public var hasValidDuration: Bool { duration != nil }

        public var isValid: Bool { hasValidDuration && hasValidWindow && hasValidOven && step != nil }

        /// Minutes, or hours and minutes as a baker writes them ("1:30",
        /// "1,5 h"), as on the iPhone (DurationInput).
        private var duration: Int? {
            DurationInput.minutes(from: minutes)
        }

        public var instruction: RecipeExportInstruction {
            RecipeExportInstruction(instruction: text.trimmingCharacters(in: .whitespacesAndNewlines), step: step ?? 0,
                                    duration: duration ?? 0, startTime: 0, bakeFlag: bakeFlag,
                                    componentName: componentName,
                                    minDuration: durationWindow?.lowerBound, maxDuration: durationWindow?.upperBound,
                                    oven: oven)
        }
    }
}
