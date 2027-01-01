//
//  LeaveningSwap.swift
//  BakePlannerCore
//
//  Sourdough in place of yeast and the other way round. The amount and
//  the time of the proof are tied together: the baker sets one, the other
//  follows. A sourdough's flour and water go back into the dough, a new
//  starter takes its flour and water out of it, so the dough stays the
//  same dough; the bulk and final proof steps get the new time.
//

import Foundation

public enum LeaveningSwap {

    // MARK: - The model

    /// How much faster a dough rises with more leavening: the proof time
    /// goes with the amount to the power of −0.8. Twice the yeast does not
    /// halve the time, it shortens it by about 40 %.
    public static let exponent = 0.8
    /// 1 % fresh yeast of the flour: about 3 hours of bulk and final proof
    /// together at 22 °C.
    public static let yeastReference = (share: 1.0, minutes: 180.0)
    /// 20 % ripe sourdough of the flour: about 5 hours.
    public static let sourdoughReference = (share: 20.0, minutes: 300.0)
    /// Dry yeast does what three times as much fresh yeast does.
    public static let dryYeastFactor = 3.0
    /// The amounts the swap suggests and allows, as a share of the flour:
    /// fresh yeast (dry yeast a third of it) and ripe sourdough.
    public static let yeastShareRange = 0.05...5.0
    public static let sourdoughShareRange = 2.0...120.0
    /// The proof times allowed, in minutes.
    public static let minutesRange = 30...(36 * 60)
    /// Rye above this share of the flour needs acid to bake well.
    public static let ryeAcidShare = 0.2

    public enum Leavening: Sendable {
        case yeast
        case sourdough

        fileprivate var reference: (share: Double, minutes: Double) {
            self == .yeast ? LeaveningSwap.yeastReference : LeaveningSwap.sourdoughReference
        }
    }

    /// How fast a leavening at `share` percent of the flour proofs a dough:
    /// one over its minutes. Rates of yeast and sourdough in one dough add.
    public static func rate(_ leavening: Leavening, share: Double) -> Double {
        guard share > 0 else { return 0 }
        let reference = leavening.reference
        return pow(share / reference.share, exponent) / reference.minutes
    }

    /// The share that proofs at `rate`.
    public static func share(_ leavening: Leavening, rate: Double) -> Double {
        guard rate > 0 else { return 0 }
        let reference = leavening.reference
        return reference.share * pow(rate * reference.minutes, 1 / exponent)
    }

    // MARK: - Directions

    public enum Direction: String, CaseIterable, Identifiable, Sendable {
        /// Yeast in place of the sourdough.
        case toYeast
        /// Sourdough in place of the yeast.
        case toSourdough

        public var id: String { rawValue }

        /// "Hefe statt Sauerteig" / "Sauerteig statt Hefe".
        public func title(bundle: Bundle = AppSettings.localizationBundle) -> String {
            switch self {
            case .toYeast: return AdjustedRecipe.variantNote(new: String(localized: "Hefe", bundle: bundle),
                                                             old: String(localized: "Sauerteig", bundle: bundle))
            case .toSourdough: return AdjustedRecipe.variantNote(new: String(localized: "Sauerteig", bundle: bundle),
                                                                 old: String(localized: "Hefe", bundle: bundle))
            }
        }
    }

    public enum YeastKind: String, CaseIterable, Identifiable, Sendable {
        case fresh
        case dry

        public var id: String { rawValue }

        /// The ingredient's name in a recipe.
        public func title(bundle: Bundle = AppSettings.localizationBundle) -> String {
            switch self {
            case .fresh: return String(localized: "Frischhefe", bundle: bundle)
            case .dry: return String(localized: "Trockenhefe", bundle: bundle)
            }
        }

        /// Grams of fresh yeast one gram of this yeast stands for.
        public var freshFactor: Double { self == .fresh ? 1 : LeaveningSwap.dryYeastFactor }
    }

    // MARK: - What the recipe leavens with

    public struct Analysis: Equatable, Sendable {
        /// All flour of the dough, starters' flour included.
        public let flour: Double
        /// Ripe sourdough and lievito madre in grams: the starter lines and
        /// the sourdough components as far as the dough uses them.
        public let sourdoughGrams: Double
        /// Yeast as fresh yeast in grams (dry yeast counted three times).
        public let freshYeastGrams: Double
        /// Bulk and final proof together, as the steps have them; nil when
        /// no step reads as one.
        public let proofMinutes: Int?

        public var sourdoughShare: Double { flour > 0 ? sourdoughGrams * 100 / flour : 0 }
        public var yeastShare: Double { flour > 0 ? freshYeastGrams * 100 / flour : 0 }

        /// The swaps the recipe allows: yeast in place of sourdough when it
        /// has sourdough, and the other way round.
        public var directions: [Direction] {
            guard flour > 0 else { return [] }
            var directions = [Direction]()
            if sourdoughGrams > 0 { directions.append(.toYeast) }
            if freshYeastGrams > 0 { directions.append(.toSourdough) }
            return directions
        }

        /// The rate the dough proofs at now, in the model.
        var rate: Double {
            LeaveningSwap.rate(.yeast, share: yeastShare) + LeaveningSwap.rate(.sourdough, share: sourdoughShare)
        }
    }

    public static func analyze(_ recipe: RecipeExportData, yields: DoughComposition.StarterYields = .stored) -> Analysis {
        let flour = DoughComposition.compute(DoughComposition.components(of: recipe), starterYields: yields)?.flour ?? 0
        let structure = Structure(recipe, yields: yields)
        var sourdough = 0.0
        var yeast = 0.0
        for (index, component) in recipe.components.enumerated() where !structure.sourdoughComponents.contains(index) {
            for ingredient in component.ingredients {
                let grams = gramsOf(ingredient)
                if let reference = structure.reference(ingredient), structure.sourdoughComponents.contains(reference) {
                    sourdough += ingredient.weight > 0 ? min(grams, structure.mass[reference]) : structure.mass[reference]
                } else if structure.starter(ingredient) != nil {
                    sourdough += grams
                } else if let kind = DoughComposition.yeastKind(ingredient.name) {
                    yeast += grams * (kind == .dry ? dryYeastFactor : 1)
                }
            }
        }
        // A sourdough component nothing refers to still goes into the dough.
        for index in structure.sourdoughComponents where !structure.isReferenced(index) {
            sourdough += structure.mass[index]
        }
        // Yeast inside a sourdough component (rare) is yeast too.
        for index in structure.sourdoughComponents {
            for ingredient in recipe.components[index].ingredients {
                if let kind = DoughComposition.yeastKind(ingredient.name) {
                    yeast += gramsOf(ingredient) * (kind == .dry ? dryYeastFactor : 1)
                }
            }
        }
        let proof = proofSteps(recipe)
        return Analysis(flour: flour, sourdoughGrams: sourdough, freshYeastGrams: yeast,
                        proofMinutes: proof.isEmpty ? nil : proof.reduce(0) { $0 + $1.minutes })
    }

    // MARK: - Amount and time, tied together

    /// The new leavening's amount and the proof time, each following the
    /// other. The model is set to the recipe: where the recipe's steps say
    /// how long its proof takes, the new times keep that pace.
    public struct Draft: Equatable, Sendable {
        public let direction: Direction
        public let analysis: Analysis
        public private(set) var yeastKind: YeastKind
        /// Grams of the new leavening: yeast of `yeastKind`, or ripe
        /// sourdough added to the dough.
        public private(set) var grams: Double
        /// Bulk and final proof together, in minutes.
        public private(set) var minutes: Int

        /// Minutes the model gives per unit of the recipe's own pace: the
        /// recipe's proof time over the model's time for its leavening.
        private let pace: Double

        public init?(_ analysis: Analysis, direction: Direction, yeastKind: YeastKind = .fresh) {
            guard analysis.directions.contains(direction), analysis.rate > 0 else { return nil }
            self.analysis = analysis
            self.direction = direction
            self.yeastKind = yeastKind
            let recipeMinutes = Double(analysis.proofMinutes ?? Int((1 / analysis.rate).rounded()))
            pace = recipeMinutes * analysis.rate
            grams = 0
            minutes = 0
            // The suggestion keeps the recipe's time, as far as the amount
            // it takes stays within the usual range.
            setMinutes(Int(recipeMinutes.rounded()))
        }

        /// The leavening's share of the flour for `grams`, in fresh yeast
        /// or ripe sourdough.
        private func share(grams: Double) -> Double {
            guard analysis.flour > 0 else { return 0 }
            switch direction {
            case .toYeast: return grams * yeastKind.freshFactor * 100 / analysis.flour
            case .toSourdough: return grams * 100 / analysis.flour
            }
        }

        private func grams(share: Double) -> Double {
            switch direction {
            case .toYeast: return share * analysis.flour / 100 / yeastKind.freshFactor
            case .toSourdough: return share * analysis.flour / 100
            }
        }

        /// The dough's rate after the swap with `grams` of the new leavening.
        private func rate(grams: Double) -> Double {
            switch direction {
            case .toYeast:
                // The sourdough goes; the yeast is the dough's whole yeast.
                return LeaveningSwap.rate(.yeast, share: share(grams: grams))
            case .toSourdough:
                // The yeast goes; a sourdough already there stays.
                return LeaveningSwap.rate(.sourdough, share: analysis.sourdoughShare + share(grams: grams))
            }
        }

        /// The grams that give `rate`.
        private func grams(rate: Double) -> Double {
            switch direction {
            case .toYeast:
                return grams(share: LeaveningSwap.share(.yeast, rate: rate))
            case .toSourdough:
                return grams(share: max(0, LeaveningSwap.share(.sourdough, rate: rate) - analysis.sourdoughShare))
            }
        }

        /// The grams allowed: the usual range of the leavening.
        public var gramsRange: ClosedRange<Double> {
            switch direction {
            case .toYeast:
                return grams(share: yeastShareRange.lowerBound)...grams(share: yeastShareRange.upperBound)
            case .toSourdough:
                let lower = max(sourdoughShareRange.lowerBound - analysis.sourdoughShare, 1)
                let upper = max(sourdoughShareRange.upperBound - analysis.sourdoughShare, lower)
                return grams(share: lower)...grams(share: upper)
            }
        }

        /// The step a − and + moves the grams by.
        public var gramsStep: Double {
            switch direction {
            case .toYeast: return yeastKind == .fresh ? 0.5 : 0.2
            case .toSourdough: return 10
            }
        }

        /// The baker sets the amount; the time follows.
        public mutating func setGrams(_ value: Double) {
            let range = gramsRange
            grams = LeaveningSwap.roundedGrams(min(max(value, range.lowerBound), range.upperBound), direction: direction)
            let raw = pace / rate(grams: max(grams, 0.01))
            minutes = min(max(LeaveningSwap.roundedMinutes(raw), minutesRange.lowerBound), minutesRange.upperBound)
        }

        /// The baker sets the time; the amount follows.
        public mutating func setMinutes(_ value: Int) {
            let wanted = min(max(value, minutesRange.lowerBound), minutesRange.upperBound)
            let range = gramsRange
            let exact = grams(rate: pace / Double(wanted))
            let bounded = min(max(exact, range.lowerBound), range.upperBound)
            grams = LeaveningSwap.roundedGrams(bounded, direction: direction)
            // Out of range, the amount stops at its bound and the time is
            // the one that bound gives.
            if bounded != exact {
                minutes = min(max(LeaveningSwap.roundedMinutes(pace / rate(grams: grams)), minutesRange.lowerBound),
                              minutesRange.upperBound)
            } else {
                minutes = wanted
            }
        }

        /// Fresh or dry yeast; the amount changes with it, the time stays.
        public mutating func setYeastKind(_ kind: YeastKind) {
            guard kind != yeastKind else { return }
            let fresh = grams * yeastKind.freshFactor
            yeastKind = kind
            let time = minutes
            grams = LeaveningSwap.roundedGrams(fresh / kind.freshFactor, direction: direction)
            minutes = time
        }

        /// The leavening's share of the flour as it is shown: "0,5 %" of
        /// fresh yeast, "20 %" of sourdough.
        public var share: Double { share(grams: grams) / (direction == .toYeast ? yeastKind.freshFactor : 1) }
    }

    /// Yeast to a tenth of a gram, sourdough to whole grams.
    public static func roundedGrams(_ grams: Double, direction: Direction) -> Double {
        direction == .toYeast ? (grams * 10).rounded() / 10 : grams.rounded()
    }

    /// Five minutes up to three hours, a quarter of an hour beyond.
    public static func roundedMinutes(_ minutes: Double) -> Int {
        ColdProof.roundedMinutes(minutes)
    }

    // MARK: - Applying it to a recipe

    public enum Hint: String, CaseIterable, Hashable, Identifiable, Sendable {
        /// Rye above 20 % without sourdough lacks the acid.
        case ryeNeedsAcid
        /// The starter has to be fed in time to be ripe.
        case starterMustBeRipe
        /// A poolish or biga lost its yeast.
        case yeastPreferment
        /// The steps still name the old leavening.
        case stepTexts
        /// No step reads as bulk or final proof; the time is a guide only.
        case noProofSteps
        /// The dough had too little water for the starter's water.
        case waterShortfall

        public var id: String { rawValue }

        public func text(bundle: Bundle = AppSettings.localizationBundle) -> String {
            switch self {
            case .ryeNeedsAcid:
                return String(localized: "Über 20 % Roggenmehl: Ohne Sauerteig fehlt dem Roggen die Säure, die Krume wird klebrig. Etwas Sauerteigextrakt, Joghurt oder Buttermilch hilft.", bundle: bundle)
            case .starterMustBeRipe:
                return String(localized: "Das Anstellgut muss reif sein: 4 bis 8 Stunden vorher füttern. Die Zeit dafür steht noch nicht in den Schritten.", bundle: bundle)
            case .yeastPreferment:
                return String(localized: "Poolish oder Biga haben keine Hefe mehr. Setz sie mit einem Löffel Anstellgut an oder gib Mehl und Wasser in den Hauptteig.", bundle: bundle)
            case .stepTexts:
                return String(localized: "Die Texte der Schritte nennen noch das bisherige Triebmittel. Pass sie in der Variante an.", bundle: bundle)
            case .noProofSteps:
                return String(localized: "Kein Schritt ist als Stock- oder Stückgare erkannt; die Dauern der Schritte bleiben, die Zeit ist ein Richtwert.", bundle: bundle)
            case .waterShortfall:
                return String(localized: "Der Teig hat weniger Wasser, als das Anstellgut mitbringt; er wird etwas weicher.", bundle: bundle)
            }
        }
    }

    public struct Applied: Equatable {
        public let recipe: RecipeExportData
        public let hints: [Hint]
        /// What the variant changes: "Hefe statt Sauerteig".
        public let variantNote: String
        /// Grams of water the dough lacked for the starter's water.
        public let waterShortfall: Double
        /// Preferment steps taken out with the sourdough.
        public let removedSteps: Int
    }

    /// The recipe with the leavening swapped as `draft` says; nil when the
    /// recipe has nothing to swap.
    public static func apply(_ draft: Draft, to recipe: RecipeExportData,
                             starterYield: Double = Double(AppSettings.storedStarterDoughYield),
                             yields: DoughComposition.StarterYields = .stored,
                             on date: Date = Date(),
                             bundle: Bundle = AppSettings.localizationBundle) -> Applied? {
        var builder = Builder(recipe, yields: yields, bundle: bundle)
        let removed: Int
        switch draft.direction {
        case .toYeast:
            guard builder.toYeast(grams: draft.grams, kind: draft.yeastKind) else { return nil }
            removed = builder.removeSourdoughSteps()
        case .toSourdough:
            guard builder.toSourdough(grams: draft.grams, starterYield: starterYield) else { return nil }
            removed = 0
        }
        if let recipeMinutes = draft.analysis.proofMinutes, recipeMinutes > 0 {
            builder.scaleProof(by: Double(draft.minutes) / Double(recipeMinutes))
        }
        var result = builder.recipe
        result.name = AdjustedRecipe.name(original: recipe.name, adjustment: draft.direction == .toYeast
                                          ? String(localized: "Hefe", bundle: bundle)
                                          : String(localized: "Sauerteig", bundle: bundle), on: date)
        result = result.recalculated()

        var hints = [Hint]()
        switch draft.direction {
        case .toYeast:
            if FlourSubstitution.ryeShare(in: result) > ryeAcidShare { hints.append(.ryeNeedsAcid) }
            if result.instructions.contains(where: { mentionsSourdough($0.instruction) }) { hints.append(.stepTexts) }
        case .toSourdough:
            hints.append(.starterMustBeRipe)
            if builder.yeastPrefermentEmptied { hints.append(.yeastPreferment) }
            if result.instructions.contains(where: { DoughComposition.mentionsYeast($0.instruction) }) { hints.append(.stepTexts) }
        }
        if draft.analysis.proofMinutes == nil { hints.append(.noProofSteps) }
        if builder.waterShortfall >= 1 { hints.append(.waterShortfall) }
        return Applied(recipe: result, hints: hints, variantNote: draft.direction.title(bundle: bundle),
                       waterShortfall: builder.waterShortfall.rounded(), removedSteps: removed)
    }

    // MARK: - Texts

    /// "0,5 %" below ten, "20 %" above.
    public static func percentText(_ value: Double, locale: Locale = AppSettings.locale) -> String {
        let digits = value < 10 ? 1 : 0
        return value.formatted(.number.precision(.fractionLength(0...digits)).locale(locale)) + " %"
    }

    /// Yeast to the tenth of a gram, sourdough in whole grams.
    public static func gramsText(_ grams: Double, direction: Direction, locale: Locale = AppSettings.locale) -> String {
        direction == .toYeast
            ? grams.formatted(.number.precision(.fractionLength(0...1)).locale(locale)) + " g"
            : "\(Int(grams.rounded())) g"
    }

    /// The leavening as it stands: "Sauerteig: 420 g (82 % vom Mehl)",
    /// "Hefe: 10 g als Frischhefe (2 % vom Mehl)", and the proof time.
    public static func recipeLines(_ analysis: Analysis, locale: Locale = AppSettings.locale,
                                   bundle: Bundle = AppSettings.localizationBundle) -> [String] {
        var lines = [String]()
        if analysis.sourdoughGrams > 0 {
            let grams = "\(Int(analysis.sourdoughGrams.rounded())) g"
            lines.append(String(localized: "Sauerteig: \(grams) (\(percentText(analysis.sourdoughShare, locale: locale)) vom Mehl)", bundle: bundle))
        }
        if analysis.freshYeastGrams > 0 {
            let grams = gramsText(analysis.freshYeastGrams, direction: .toYeast, locale: locale)
            lines.append(String(localized: "Hefe: \(grams) als Frischhefe (\(percentText(analysis.yeastShare, locale: locale)) vom Mehl)", bundle: bundle))
        }
        if let minutes = analysis.proofMinutes {
            lines.append(String(localized: "Stock- und Stückgare: \(DurationInput.text(forMinutes: minutes))", bundle: bundle))
        } else {
            lines.append(String(localized: "Keine Stock- oder Stückgare in den Schritten erkannt.", bundle: bundle))
        }
        return lines
    }

    /// The name of the new line: "Frischhefe", "Trockenhefe", "Anstellgut TA 200".
    public static func leaveningName(_ draft: Draft, starterYield: Int = AppSettings.storedStarterDoughYield,
                                     bundle: Bundle = AppSettings.localizationBundle) -> String {
        switch draft.direction {
        case .toYeast: return draft.yeastKind.title(bundle: bundle)
        case .toSourdough: return String(localized: "Anstellgut TA \(starterYield)", bundle: bundle)
        }
    }

    // MARK: - Helpers

    static func gramsOf(_ ingredient: RecipeExportIngredient) -> Double {
        ingredient.normWeight > 0 ? ingredient.normWeight : ingredient.weight
    }

    static func isGramLine(_ ingredient: RecipeExportIngredient) -> Bool {
        let unit = (ingredient.unit ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        return unit.isEmpty || unit == "g" || unit == "gr" || unit == "gramm" || unit == "gram" || unit == "grams"
    }

    /// The bulk and final proof steps.
    static func proofSteps(_ recipe: RecipeExportData) -> [ProofTiming.Step] {
        ProofTiming.steps(instructions: recipe.instructions.map(\.instruction),
                          durations: recipe.instructions.map(\.duration),
                          stepNumbers: recipe.instructions.map(\.step))
            .filter { $0.phase == .bulk || $0.phase == .final }
    }

    static func mentionsSourdough(_ text: String) -> Bool {
        switch DoughComposition.classify(text) {
        case .starter(let kind): return kind == .sourdough || kind == .lievitoMadre
        default: return false
        }
    }

    /// Which components are sourdoughs, what they weigh, and how lines
    /// refer to them.
    struct Structure {
        let recipe: RecipeExportData
        let yields: DoughComposition.StarterYields
        let names: [String]
        /// Components that are a sourdough or lievito madre.
        let sourdoughComponents: Set<Int>
        /// Each component's own weight in grams.
        let mass: [Double]

        init(_ recipe: RecipeExportData, yields: DoughComposition.StarterYields) {
            self.recipe = recipe
            self.yields = yields
            names = recipe.components.map(\.name)
            var sourdough = Set<Int>()
            for (index, component) in recipe.components.enumerated() {
                if case .starter(let kind) = DoughComposition.classify(component.name),
                   kind == .sourdough || kind == .lievitoMadre {
                    sourdough.insert(index)
                }
            }
            // Never every component: something has to stay the dough.
            if sourdough.count == recipe.components.count { sourdough = [] }
            sourdoughComponents = sourdough
            mass = recipe.components.map { $0.ingredients.reduce(0) { $0 + LeaveningSwap.gramsOf($1) } }
        }

        func reference(_ ingredient: RecipeExportIngredient) -> Int? {
            ComponentProductMatcher.referencedComponent(name: ingredient.name, weight: ingredient.weight,
                                                        numerator: ingredient.num, denominator: ingredient.denom,
                                                        componentNames: names)
        }

        func starter(_ ingredient: RecipeExportIngredient) -> StarterYieldAdjustment.Source? {
            StarterYieldAdjustment.recognize(ingredient, componentNames: names, yields: yields)
        }

        func isReferenced(_ index: Int) -> Bool {
            recipe.components.enumerated().contains { other, component in
                other != index && component.ingredients.contains { reference($0) == index }
            }
        }
    }

    /// Takes a recipe apart and puts it together with the new leavening.
    struct Builder {
        var recipe: RecipeExportData
        let structure: Structure
        let bundle: Bundle
        var waterShortfall = 0.0
        var yeastPrefermentEmptied = false
        /// Names of the sourdough components taken into the dough.
        var dissolved: [String] = []

        init(_ recipe: RecipeExportData, yields: DoughComposition.StarterYields, bundle: Bundle) {
            self.recipe = recipe
            structure = Structure(recipe, yields: yields)
            self.bundle = bundle
        }

        // Sourdough out, yeast in.
        mutating func toYeast(grams: Double, kind: YeastKind) -> Bool {
            let original = recipe.components
            let sourdough = structure.sourdoughComponents
            let doughs = original.indices.filter { !sourdough.contains($0) }
            guard !doughs.isEmpty, grams > 0 else { return false }

            // Where the yeast goes: the dough that took the most sourdough,
            // else the one with the most flour.
            var sourdoughTaken = [Int: Double]()
            var components = original
            for index in doughs {
                // The sourdough and yeast lines go first; what they bring
                // is added to the lines that stay.
                var kept = [RecipeExportIngredient]()
                var taken = [(reference: Int, used: Double)]()
                var starters = [StarterYieldAdjustment.Source]()
                for ingredient in original[index].ingredients {
                    if let reference = structure.reference(ingredient), sourdough.contains(reference) {
                        let whole = structure.mass[reference]
                        let used = ingredient.weight > 0 && whole > 0 ? min(1, LeaveningSwap.gramsOf(ingredient) / whole) : 1
                        taken.append((reference, used))
                        sourdoughTaken[index, default: 0] += whole * used
                    } else if let starter = structure.starter(ingredient) {
                        starters.append(starter)
                        sourdoughTaken[index, default: 0] += starter.grams
                    } else if DoughComposition.yeastKind(ingredient.name) == nil {
                        // The yeast already there joins the new line.
                        kept.append(ingredient)
                    }
                }
                components[index].ingredients = kept
                for (reference, used) in taken {
                    merge(component: reference, fraction: used, into: &components[index], visited: [])
                    dissolved.append(original[reference].name)
                }
                for starter in starters {
                    add(flour: starter.flour, water: starter.water, to: &components[index])
                }
            }
            let flourOf: (Int) -> Double = { index in
                components[index].ingredients.filter { DoughComposition.classify($0.name) == .flour }
                    .reduce(0) { $0 + LeaveningSwap.gramsOf($1) }
            }
            let target = sourdoughTaken.max { $0.value < $1.value }?.key
                ?? doughs.max { flourOf($0) < flourOf($1) } ?? doughs[0]
            // A sourdough component nothing refers to goes into that dough.
            for index in sourdough where !structure.isReferenced(index) {
                merge(component: index, fraction: 1, into: &components[target], visited: [])
                dissolved.append(original[index].name)
            }
            components[target].ingredients.append(
                RecipeExportIngredient(name: kind.title(bundle: bundle), number: 0, unit: "g",
                                       weight: grams, normWeight: grams, num: 0, denom: 0))
            recipe.components = doughs.map { components[$0] }
            renumber()
            return true
        }

        // Yeast out, sourdough in.
        mutating func toSourdough(grams: Double, starterYield: Double) -> Bool {
            guard grams > 0, starterYield > 100 else { return false }
            var yeastBy = [Int: Double]()
            for index in recipe.components.indices {
                let before = recipe.components[index].ingredients
                recipe.components[index].ingredients = before.filter { ingredient in
                    guard let kind = DoughComposition.yeastKind(ingredient.name) else { return true }
                    yeastBy[index, default: 0] += LeaveningSwap.gramsOf(ingredient) * (kind == .dry ? dryYeastFactor : 1)
                    return false
                }
                if before.count != recipe.components[index].ingredients.count,
                   case .starter(let kind) = DoughComposition.classify(recipe.components[index].name),
                   kind == .poolish || kind == .biga || kind == .pateFermentee {
                    yeastPrefermentEmptied = true
                }
            }
            // The starter goes where most of the yeast was, not into a
            // poolish when the main dough had yeast too.
            let preferments = Set(recipe.components.indices.filter {
                if case .starter = DoughComposition.classify(recipe.components[$0].name) { return true }
                return false
            })
            guard let target = yeastBy.filter({ !preferments.contains($0.key) }).max(by: { $0.value < $1.value })?.key
                    ?? recipe.components.indices.first(where: { !preferments.contains($0) })
            else { return false }

            let flour = grams * 100 / starterYield
            let water = grams - flour
            var component = recipe.components[target]
            take(flour: flour, water: water, from: &component)
            recipe.components[target] = component
            let name = String(localized: "Anstellgut TA \(Int(starterYield.rounded()))", bundle: bundle)
            recipe.components[target].ingredients.append(
                RecipeExportIngredient(name: name, number: 0, unit: "g", weight: grams, normWeight: grams, num: 0, denom: 0))
            renumber()
            return true
        }

        /// Takes the sourdough component's ripening steps out: the
        /// preferment steps that name a sourdough or belong to one that
        /// went into the dough. Returns how many went.
        mutating func removeSourdoughSteps() -> Int {
            guard !dissolved.isEmpty else { return 0 }
            let phases = ProofTiming.steps(instructions: recipe.instructions.map(\.instruction),
                                           durations: recipe.instructions.map(\.duration),
                                           stepNumbers: recipe.instructions.map(\.step))
            let names = Set(dissolved.map { $0.lowercased() })
            let remove = Set(phases.filter { step in
                guard step.phase == .preferment else { return false }
                let instruction = recipe.instructions[step.index]
                return LeaveningSwap.mentionsSourdough(instruction.instruction)
                    || names.contains((instruction.componentName ?? "").lowercased())
            }.map(\.index))
            guard !remove.isEmpty else { return 0 }
            recipe.instructions = recipe.instructions.enumerated().filter { !remove.contains($0.offset) }.map(\.element)
            renumberSteps()
            return remove.count
        }

        /// Bulk and final proof steps by `factor`, each to the nearest
        /// five minutes; a step's window moves with it.
        mutating func scaleProof(by factor: Double) {
            guard factor > 0, abs(factor - 1) > 0.001 else { return }
            for step in LeaveningSwap.proofSteps(recipe) {
                var instruction = recipe.instructions[step.index]
                instruction.duration = max(5, Int((Double(instruction.duration) * factor / 5).rounded()) * 5)
                if let minimum = instruction.minDuration, let maximum = instruction.maxDuration {
                    instruction.minDuration = max(5, Int((Double(minimum) * factor / 5).rounded()) * 5)
                    instruction.maxDuration = max(instruction.minDuration ?? 5, Int((Double(maximum) * factor / 5).rounded()) * 5)
                }
                recipe.instructions[step.index] = instruction
            }
        }

        // MARK: Lines

        /// A component's lines, times `fraction`, into `target`: flour and
        /// water by name, starters as their flour and water, a sourdough
        /// stage it takes over in turn. Yeast inside it stays out.
        mutating func merge(component index: Int, fraction: Double, into target: inout RecipeExportComponent, visited: Set<Int>) {
            guard !visited.contains(index) else { return }
            for ingredient in structure.recipe.components[index].ingredients {
                if let reference = structure.reference(ingredient), reference != index {
                    if structure.sourdoughComponents.contains(reference) {
                        let whole = structure.mass[reference]
                        let used = ingredient.weight > 0 && whole > 0 ? min(1, LeaveningSwap.gramsOf(ingredient) / whole) : 1
                        merge(component: reference, fraction: fraction * used, into: &target, visited: visited.union([index]))
                        dissolved.append(structure.names[reference])
                        continue
                    }
                } else if let starter = structure.starter(ingredient) {
                    add(flour: starter.flour * fraction, water: starter.water * fraction, to: &target)
                    continue
                }
                if DoughComposition.yeastKind(ingredient.name) != nil { continue }
                add(LeaveningSwap.gramsOf(ingredient) * fraction, like: ingredient, to: &target)
            }
        }

        /// `grams` of a line into `target`: onto a line of the same name
        /// weighed in grams, else as a new line.
        func add(_ grams: Double, like ingredient: RecipeExportIngredient, to target: inout RecipeExportComponent) {
            let rounded = grams.rounded()
            guard rounded > 0 else { return }
            let key = IngredientNameNormalizer.comparisonKey(ingredient.name)
            if let index = target.ingredients.firstIndex(where: {
                LeaveningSwap.isGramLine($0) && IngredientNameNormalizer.comparisonKey($0.name) == key
            }) {
                target.ingredients[index].weight += rounded
                target.ingredients[index].normWeight = target.ingredients[index].weight
            } else {
                var line = ingredient
                line.unit = "g"
                line.weight = rounded
                line.normWeight = rounded
                line.num = 0
                line.denom = 0
                target.ingredients.append(line)
            }
        }

        /// A starter's flour onto the dough's main flour, its water onto
        /// the dough's water.
        func add(flour: Double, water: Double, to target: inout RecipeExportComponent) {
            if let index = mainFlour(in: target) {
                target.ingredients[index].weight += flour.rounded()
                target.ingredients[index].normWeight = target.ingredients[index].weight
            } else {
                add(flour, like: RecipeExportIngredient(name: String(localized: "Mehl", bundle: bundle), number: 0, unit: "g",
                                                         weight: 0, normWeight: 0, num: 0, denom: 0), to: &target)
            }
            if let index = waterLine(in: target) {
                target.ingredients[index].weight += water.rounded()
                target.ingredients[index].normWeight = target.ingredients[index].weight
            } else {
                add(water, like: RecipeExportIngredient(name: String(localized: "Wasser", bundle: bundle), number: 0, unit: "g",
                                                         weight: 0, normWeight: 0, num: 0, denom: 0), to: &target)
            }
        }

        /// A starter's flour and water out of the dough: from the main
        /// flour first, then the other flours; the water from the water
        /// line. What the water line cannot give is reported.
        mutating func take(flour: Double, water: Double, from target: inout RecipeExportComponent) {
            var flourLeft = flour.rounded()
            let flours = target.ingredients.indices
                .filter { DoughComposition.classify(target.ingredients[$0].name) == .flour && LeaveningSwap.isGramLine(target.ingredients[$0]) }
                .sorted { target.ingredients[$0].weight > target.ingredients[$1].weight }
            for index in flours where flourLeft > 0 {
                let taken = min(flourLeft, target.ingredients[index].weight)
                target.ingredients[index].weight -= taken
                target.ingredients[index].normWeight = target.ingredients[index].weight
                flourLeft -= taken
            }
            var waterLeft = water.rounded()
            if let index = waterLine(in: target) {
                let taken = min(waterLeft, target.ingredients[index].weight)
                target.ingredients[index].weight -= taken
                target.ingredients[index].normWeight = target.ingredients[index].weight
                waterLeft -= taken
            }
            waterShortfall += max(0, waterLeft)
            // A line taken down to nothing goes.
            target.ingredients.removeAll { LeaveningSwap.gramsOf($0) <= 0 && $0.weight <= 0 }
        }

        func mainFlour(in component: RecipeExportComponent) -> Int? {
            component.ingredients.indices
                .filter { DoughComposition.classify(component.ingredients[$0].name) == .flour && LeaveningSwap.isGramLine(component.ingredients[$0]) }
                .max { component.ingredients[$0].weight < component.ingredients[$1].weight }
        }

        func waterLine(in component: RecipeExportComponent) -> Int? {
            let gramLines = component.ingredients.indices.filter { LeaveningSwap.isGramLine(component.ingredients[$0]) }
            return gramLines.first { FlourSubstitution.isPlainWater(component.ingredients[$0]) }
                ?? gramLines.first { FlourSubstitution.isPouredLiquid(component.ingredients[$0]) }
        }

        // MARK: Numbers

        mutating func renumber() {
            for c in recipe.components.indices {
                recipe.components[c].number = c + 1
                for i in recipe.components[c].ingredients.indices {
                    recipe.components[c].ingredients[i].number = i + 1
                }
            }
        }

        /// Step numbers without the gap a removed step leaves: the whole
        /// numbers count up again, a sub-step keeps its fraction.
        mutating func renumberSteps() {
            let wholes = Array(Set(recipe.instructions.map { $0.step.rounded(.down) })).sorted()
            let rank = Dictionary(uniqueKeysWithValues: wholes.enumerated().map { ($0.element, Double($0.offset + 1)) })
            for index in recipe.instructions.indices {
                let step = recipe.instructions[index].step
                let whole = step.rounded(.down)
                recipe.instructions[index].step = (rank[whole] ?? whole) + (step - whole)
            }
        }
    }
}

extension DoughComposition {
    /// Whether a step's text names yeast ("Hefe in Wasser auflösen"),
    /// not baking powder.
    static func mentionsYeast(_ text: String) -> Bool {
        let key = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE")).lowercased()
        let words = ["hefe", "yeast", "levure", "lievito di birra"]
        let notYeast = ["backpulver", "baking powder", "levure chimique", "hefeflocken", "yeast flakes"]
        return words.contains(where: key.contains) && !notYeast.contains(where: key.contains)
    }
}
