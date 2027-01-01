//
//  ColdProof.swift
//  BakePlannerCore
//
//  A dough in the fridge at another temperature than the recipe's. A
//  professional's pizza dough proofs 48 hours at 2 °C; a home fridge holds
//  5–7 °C, where the dough ferments about twice as fast. The baker then
//  takes less yeast for the same time, or less time with the same yeast,
//  or a time of his own and the yeast that goes with it.
//
//  Near freezing yeast slows down more steeply than the Q10 rule of the
//  room-temperature proof assumes (ProofTiming), so the speed follows the
//  Ratkowsky model used for microbial growth at low temperatures:
//  r(T) = (T − Tmin)² with Tmin = −6 °C. Between 12 and 22 °C that is a
//  factor of about 2.4, in line with the Q10 of 2.5; in the cold it drops
//  off faster. The fermentation is taken as proportional to yeast × speed
//  × time — fine for the small amounts of yeast a cold proof uses.
//
//  Optionally the dough first has to cool down: it goes in at, say, 22 °C
//  and reaches the fridge's temperature only after hours, fermenting
//  briskly meanwhile. Newton's cooling, T(t) = T_K + (T_0 − T_K)·e^(−t/τ),
//  with τ by the dough's size; the fermentation is then the integral of
//  r(T(t)) over the time, worked out minute by minute. See
//  docs/bakeplanner/Kuehlgare.md.
//

import Foundation

public enum ColdProof {

    /// Where the Ratkowsky model's speed reaches zero, in °C.
    public static let minimumTemperature = -6.0
    /// The fridge temperatures the calculator and the plan accept, in °C.
    public static let temperatureRange = 0...12
    /// A home fridge's usual temperature, until the baker sets his own.
    public static let defaultFridgeTemperature = 5
    /// Below this many grams the calculator suggests dissolving the yeast
    /// in water and taking part of it.
    public static let smallYeastGrams = 0.5
    /// The longest a cold proof is worked out for: two weeks.
    public static let maximumMinutes = 14 * 24 * 60

    /// How fast yeast ferments at `temperature`, relative units.
    public static func rate(at temperature: Double) -> Double {
        let above = max(0, temperature - minimumTemperature)
        return above * above
    }

    /// How a dough goes into the fridge: as balls or in one tub. A tub
    /// takes much longer to cool through.
    public enum DoughSize: String, CaseIterable, Identifiable, Sendable {
        /// Dough balls up to about 300 g.
        case balls
        /// One tub of 1.5 kg and more.
        case tub

        public var id: String { rawValue }

        /// The time constant of its cooling, in minutes.
        public var coolingMinutes: Double {
            switch self {
            case .balls: return 90
            case .tub: return 210
            }
        }

        public func title(bundle: Bundle = AppSettings.localizationBundle) -> String {
            switch self {
            case .balls: return String(localized: "Teiglinge", bundle: bundle)
            case .tub: return String(localized: "Teigwanne", bundle: bundle)
            }
        }
    }

    /// The fermentation of `minutes` in a fridge at `fridge` °C, in the
    /// units of `rate`: the speed at that temperature times the time, or —
    /// with the dough's temperature when it goes in — the speed along its
    /// cooling, summed minute by minute.
    public static func fermentation(minutes: Double, fridge: Double, doughTemperature: Double? = nil,
                                    size: DoughSize = .balls) -> Double {
        guard minutes > 0 else { return 0 }
        guard let start = doughTemperature, start > fridge else { return rate(at: fridge) * minutes }
        let tau = size.coolingMinutes
        var total = 0.0
        var elapsed = 0.0
        while elapsed < minutes {
            let step = min(1, minutes - elapsed)
            let middle = elapsed + step / 2
            total += rate(at: fridge + (start - fridge) * exp(-middle / tau)) * step
            elapsed += step
        }
        return total
    }

    /// How long a dough must stay in a fridge at `fridge` °C to ferment
    /// as much as `target` (units of `fermentation`); nil when it would
    /// take longer than `maximumMinutes`.
    public static func minutes(toFerment target: Double, fridge: Double, doughTemperature: Double? = nil,
                               size: DoughSize = .balls) -> Double? {
        guard target > 0 else { return 0 }
        guard let start = doughTemperature, start > fridge else {
            let speed = rate(at: fridge)
            guard speed > 0 else { return nil }
            let minutes = target / speed
            return minutes <= Double(maximumMinutes) ? minutes : nil
        }
        let tau = size.coolingMinutes
        var total = 0.0
        var elapsed = 0.0
        while elapsed < Double(maximumMinutes) {
            let speed = rate(at: fridge + (start - fridge) * exp(-(elapsed + 0.5) / tau))
            if total + speed >= target {
                return elapsed + (speed > 0 ? (target - total) / speed : 0)
            }
            total += speed
            elapsed += 1
        }
        return nil
    }

    // MARK: - The conversion

    /// What the baker keeps from the recipe.
    public enum Keep: String, CaseIterable, Identifiable, Sendable {
        /// The recipe's time; the yeast changes.
        case time
        /// The recipe's yeast; the time changes.
        case yeast
        /// A time of his own; the yeast changes to match.
        case ownTime

        public var id: String { rawValue }

        public func title(bundle: Bundle = AppSettings.localizationBundle) -> String {
            switch self {
            case .time: return String(localized: "Zeit behalten", bundle: bundle)
            case .yeast: return String(localized: "Hefe behalten", bundle: bundle)
            case .ownTime: return String(localized: "Eigene Zeit", bundle: bundle)
            }
        }
    }

    /// The recipe's cold proof as written.
    public struct Recipe: Equatable, Sendable {
        public var minutes: Int
        public var temperature: Double
        /// The yeast in grams; nil when the baker only wants the share.
        public var yeastGrams: Double?

        public init(minutes: Int, temperature: Double, yeastGrams: Double? = nil) {
            self.minutes = minutes
            self.temperature = temperature
            self.yeastGrams = yeastGrams
        }
    }

    /// The cold proof in the baker's fridge.
    public struct Result: Equatable, Sendable {
        /// The time in the fridge, rounded (see `roundedMinutes`).
        public let minutes: Int
        /// The share of the recipe's yeast: 0.44 for 44 %.
        public let yeastFactor: Double
        /// The yeast in grams, when the recipe's grams were given.
        public let yeastGrams: Double?

        /// Whether so little yeast comes out that it is better dissolved
        /// in water and measured as part of that.
        public var isSmallYeast: Bool { (yeastGrams ?? .infinity) < ColdProof.smallYeastGrams }
    }

    /// The recipe's cold proof moved to a fridge at `fridge` °C. With
    /// `doughTemperature` both the recipe's and the baker's dough start
    /// that warm and cool down as `size` does — which softens the
    /// difference. `ownMinutes` is the time for `.ownTime`. Nil when the
    /// baker's fridge cannot ferment the dough in two weeks.
    public static func convert(_ recipe: Recipe, fridge: Double, keep: Keep, ownMinutes: Int? = nil,
                               doughTemperature: Double? = nil, size: DoughSize = .balls) -> Result? {
        guard recipe.minutes > 0 else { return nil }
        let wanted = fermentation(minutes: Double(recipe.minutes), fridge: recipe.temperature,
                                  doughTemperature: doughTemperature, size: size)
        guard wanted > 0 else { return nil }
        let minutes: Double
        let factor: Double
        switch keep {
        case .yeast:
            guard let needed = Self.minutes(toFerment: wanted, fridge: fridge,
                                            doughTemperature: doughTemperature, size: size) else { return nil }
            minutes = needed
            factor = 1
        case .time, .ownTime:
            let own = keep == .time ? Double(recipe.minutes) : Double(ownMinutes ?? recipe.minutes)
            guard own > 0 else { return nil }
            let got = fermentation(minutes: own, fridge: fridge, doughTemperature: doughTemperature, size: size)
            guard got > 0 else { return nil }
            minutes = own
            factor = wanted / got
        }
        return Result(minutes: keep == .yeast ? roundedMinutes(minutes) : Int(minutes.rounded()),
                      yeastFactor: factor,
                      yeastGrams: recipe.yeastGrams.map { roundedGrams($0 * factor) })
    }

    /// A worked-out time as a baker sets it: to 5 minutes up to three
    /// hours, to a quarter of an hour beyond.
    public static func roundedMinutes(_ minutes: Double) -> Int {
        let unit = minutes > 180 ? 15.0 : 5.0
        return max(Int(unit), Int((minutes / unit).rounded() * unit))
    }

    /// Grams of yeast as a kitchen scale shows them: to a hundredth below
    /// one gram, to a tenth above.
    public static func roundedGrams(_ grams: Double) -> Double {
        grams < 1 ? (grams * 100).rounded() / 100 : (grams * 10).rounded() / 10
    }

    /// "0,26 g", "3,5 g" — yeast as `roundedGrams` has it, in the app's
    /// language.
    public static func gramsText(_ grams: Double, locale: Locale = AppSettings.locale) -> String {
        let digits = grams < 1 ? 2 : 1
        return grams.formatted(.number.precision(.fractionLength(0...digits)).grouping(.never).locale(locale)) + " g"
    }

    // MARK: - Cold steps in a recipe

    /// A step in the fridge that names its temperature.
    public struct Step: Equatable, Sendable {
        /// The step's position among the recipe's instructions.
        public let index: Int
        public let minutes: Int
        public let temperature: Double

        public init(index: Int, minutes: Int, temperature: Double) {
            self.index = index
            self.minutes = minutes
            self.temperature = temperature
        }
    }

    /// The fridge steps among `instructions` that name a fridge
    /// temperature ("48 Stunden bei 2 °C im Kühlschrank", "retard at
    /// 38 °F"), with their `durations`. A fridge step without a
    /// temperature stays out: there is nothing to convert from.
    public static func steps(instructions: [String], durations: [Int]) -> [Step] {
        (0..<min(instructions.count, durations.count)).compactMap { index in
            guard durations[index] > 0, ProofTiming.isColdStep(instructions[index]),
                  let temperature = statedTemperature(in: instructions[index]) else { return nil }
            return Step(index: index, minutes: durations[index], temperature: temperature)
        }
    }

    /// The fridge temperature a step names, in °C: "bei 2 °C", "à 3 °C",
    /// "at 38 °F", "4–6 °C" (the middle). Nil without one in the fridge's
    /// range, or when it is the dough's or the water's.
    public static func statedTemperature(in instruction: String) -> Double? {
        let text = instruction.lowercased()
        let pattern = #"(?<![\d.,])(\d{1,2}(?:[.,]\d)?)(?:\s*(?:-|–|bis|to|a|à)\s*(\d{1,2}(?:[.,]\d)?))?\s*(?:°\s*([cf])?|grad|degres|degrés|degrees)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        for match in regex.matches(in: text, range: range) {
            guard let first = number(match, 1, in: text) else { continue }
            let leadIn = (text as NSString).substring(to: match.range.location)
            if leadIn.range(of: #"(teigtemp\w*|wassertemp\w*|dough\s+temp\w*|water\s+temp\w*|temp[ée]rature\s+de\s+(la\s+)?p[âa]te)[^,;.]*$"#,
                            options: .regularExpression) != nil { continue }
            let second = number(match, 2, in: text)
            var value = second.map { ($0 + first) / 2 } ?? first
            if let unitRange = Range(match.range(at: 3), in: text), text[unitRange] == "f" {
                value = (value - 32) * 5 / 9
            }
            let rounded = (value * 10).rounded() / 10
            if Double(temperatureRange.lowerBound)...Double(temperatureRange.upperBound) ~= rounded {
                return rounded
            }
        }
        return nil
    }

    private static func number(_ match: NSTextCheckingResult, _ group: Int, in text: String) -> Double? {
        guard let range = Range(match.range(at: group), in: text) else { return nil }
        return Double(text[range].replacingOccurrences(of: ",", with: "."))
    }

    // MARK: - Text

    /// "Bei 6 °C: etwa 21 h · oder 48 h mit 44 % der Hefe" — what one cold
    /// step comes to in the baker's fridge, for "Gare heute".
    public static func stepText(_ step: Step, fridge: Double,
                                locale: Locale = AppSettings.locale,
                                bundle: Bundle = AppSettings.localizationBundle) -> String? {
        let recipe = Recipe(minutes: step.minutes, temperature: step.temperature)
        guard let time = convert(recipe, fridge: fridge, keep: .yeast),
              let yeast = convert(recipe, fridge: fridge, keep: .time) else { return nil }
        let temperature = BakeHistoryFacts.temperatureText(fridge, locale: locale)
        // The percent sign travels in the argument: a literal one in the
        // key would have to be escaped.
        let share = "\(Int((yeast.yeastFactor * 100).rounded())) %"
        return String(localized: "Bei \(temperature): etwa \(DurationInput.text(forMinutes: time.minutes)) · oder \(DurationInput.text(forMinutes: step.minutes)) mit \(share) der Hefe", bundle: bundle)
    }

    /// "48 h bei 2 °C" — the step as the recipe has it.
    public static func recipeText(_ step: Step, locale: Locale = AppSettings.locale,
                                  bundle: Bundle = AppSettings.localizationBundle) -> String {
        let temperature = BakeHistoryFacts.temperatureText(step.temperature, locale: locale)
        return String(localized: "Rezept: \(DurationInput.text(forMinutes: step.minutes)) bei \(temperature)", bundle: bundle)
    }
}
