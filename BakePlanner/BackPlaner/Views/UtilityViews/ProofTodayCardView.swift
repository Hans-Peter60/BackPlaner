//
//  ProofTodayCardView.swift
//  BackPlaner
//
//  "Gare heute": a bread's fermentation steps at today's room temperature,
//  on the baking views of own and public recipes above the step table.
//  The durations come from ProofTiming — scaled from the recipe, or
//  estimated from the bakes that measured the proof. "Gare an heutige
//  Temperatur anpassen" changes this plan only; the recipe keeps its
//  durations, which are read as written for the reference temperature.
//  The bakes can also say what the recipe's durations should be; that
//  second button does change the recipe.
//

import BakePlannerCore
import SwiftUI

struct ProofTodayCardView: View {

    /// Today's room temperature in °C.
    @Binding var temperature: Int
    /// The temperatures set for single phases, by the baker; a phase not
    /// in here is worked out for its default (its place's, else the room's).
    @Binding var phaseTemperatures: [ProofTiming.Phase: Int]
    /// The phases found in the recipe, each with its duration today.
    let adjustments: [ProofTiming.Adjustment]
    /// Whether the plan already uses an adjustment's durations.
    let isApplied: (ProofTiming.Adjustment) -> Bool
    /// Whether the plan's durations differ from the recipe's at all.
    let isAdjusted: Bool
    /// What the bakes say the recipe's durations should be; empty for a
    /// public recipe, or without a bake that measured the proof.
    let recipeDurations: [ProofTiming.RecipeDurations]
    let onApplyToday: () -> Void
    let onReset: () -> Void
    let onApplyHistory: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Gare heute")
                .font(Theme.bodyFont(14).weight(.semibold))
                .foregroundColor(Theme.cardTitle)

            Stepper(value: $temperature, in: ProofTiming.temperatureRange) {
                LabeledContent("Raumtemperatur heute", value: "\(temperature) °C")
                    .font(Theme.bodyFont(14))
            }

            ForEach(adjustments, id: \.phase) { adjustment in
                VStack(alignment: .leading, spacing: 2) {
                    // The phase's name on a line of its own: with both
                    // durations beside it, the line wrapped at the larger
                    // text sizes.
                    Text(verbatim: adjustment.phase.title())
                        .font(Theme.bodyFont(14).weight(.semibold))
                        .foregroundColor(Theme.cardTitle)
                    Text("geplant \(BakeHistoryFacts.durationText(adjustment.plannedMinutes)) · heute etwa \(BakeHistoryFacts.durationText(adjustment.minutes))")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.cardTitle)
                        .fixedSize(horizontal: false, vertical: true)
                    // Each phase has its own temperature: "bei 28 °C" in the
                    // recipe stays at 28 °C, whatever the room; who has no
                    // warm place sets it to the room's.
                    Stepper(value: phaseTemperature(for: adjustment), in: ProofTiming.temperatureRange) {
                        LabeledContent("Temperatur", value: "\(phaseTemperature(for: adjustment).wrappedValue) °C")
                            .font(Theme.bodyFont(13))
                    }
                    .accessibilityLabel(Text(verbatim: "\(adjustment.phase.title()), \(String(localized: "Temperatur"))"))
                    Text(adjustment.sourceText())
                        .font(Theme.bodyFont(13))
                        .foregroundColor(Theme.subtitle)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if adjustments.contains(where: { !isApplied($0) }) {
                Button(action: onApplyToday) {
                    // Each phase has its own temperature now, so the times
                    // are taken over as shown, not "for today's temperature".
                    Label("Diese Garzeiten übernehmen", systemImage: "thermometer.medium")
                        .font(Theme.bodyFont(14).weight(.semibold))
                }
                .accessibilityIdentifier("plan.applyProofToday")
            }

            if isAdjusted {
                Text("Für diesen Plan angepasst; das Rezept bleibt unverändert.")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: onReset) {
                    Label("Dauern des Rezepts verwenden", systemImage: "arrow.uturn.backward")
                        .font(Theme.bodyFont(14))
                }
                .accessibilityIdentifier("plan.resetProof")
            }

            if !recipeDurations.isEmpty {
                Divider()
                ForEach(recipeDurations, id: \.phase) { durations in
                    Text("\(durations.phase.title()): \(BakeHistoryFacts.durationText(durations.minutes)) bei \(BakeHistoryFacts.temperatureText(durations.referenceTemperature, locale: AppSettings.locale)) \(ProofTiming.bakesText(durations.bakes)), im Rezept \(BakeHistoryFacts.durationText(durations.plannedMinutes))")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.cardTitle)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(action: onApplyHistory) {
                    Label("Dauern aus den Backvorgängen ins Rezept übernehmen", systemImage: "square.and.pencil")
                        .font(Theme.bodyFont(14).weight(.semibold))
                }
                .accessibilityIdentifier("plan.applyProofHistory")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// The phase's temperature as set, else as worked out by default.
    private func phaseTemperature(for adjustment: ProofTiming.Adjustment) -> Binding<Int> {
        Binding(get: { phaseTemperatures[adjustment.phase] ?? Plausible.roundedInt(adjustment.defaultTemperature) },
                set: { phaseTemperatures[adjustment.phase] = $0 })
    }
}

/// "Kühlgare heute": the recipe's fridge steps that name a temperature,
/// worked out for the baker's own fridge (ColdProof). "Kühlgare übernehmen"
/// gives this plan the times with the recipe's yeast; the recipe stays as
/// it is. The fridge temperature is a setting, shared with the calculator.
struct ColdProofTodayCardView: View {
    let steps: [ColdProof.Step]
    /// A step's duration in this plan as it stands.
    let currentMinutes: (Int) -> Int
    /// Whether the plan's durations differ from the recipe's at all.
    let isAdjusted: Bool
    let onApply: ([Int: Int]) -> Void
    /// Back to the recipe's durations; nil where "Gare heute" offers it.
    let onReset: (() -> Void)?

    @AppStorage(AppSettingsKeys.fridgeTemperature) private var fridgeTemperature = ColdProof.defaultFridgeTemperature

    /// The steps' times in the baker's fridge with the recipe's yeast.
    private var converted: [Int: Int] {
        var byIndex = [Int: Int]()
        for step in steps {
            if let result = ColdProof.convert(.init(minutes: step.minutes, temperature: step.temperature),
                                              fridge: Double(fridgeTemperature), keep: .yeast) {
                byIndex[step.index] = result.minutes
            }
        }
        return byIndex
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Kühlgare heute")
                .font(Theme.bodyFont(14).weight(.semibold))
                .foregroundColor(Theme.cardTitle)

            Stepper(value: $fridgeTemperature, in: ColdProof.temperatureRange) {
                LabeledContent("Dein Kühlschrank", value: "\(fridgeTemperature) °C")
                    .font(Theme.bodyFont(14))
            }

            ForEach(steps, id: \.index) { step in
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: ColdProof.recipeText(step))
                        .font(Theme.bodyFont(14).weight(.semibold))
                        .foregroundColor(Theme.cardTitle)
                    if let line = ColdProof.stepText(step, fridge: Double(fridgeTemperature)) {
                        Text(verbatim: line)
                            .font(Theme.bodyFont(14))
                            .foregroundColor(Theme.cardTitle)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("Bei dieser Temperatur gärt der Teig kaum – länger als zwei Wochen.")
                            .font(Theme.bodyFont(13))
                            .foregroundColor(Theme.warning)
                    }
                }
            }

            let times = converted
            if !times.isEmpty, times.contains(where: { currentMinutes($0.key) != $0.value }) {
                Button {
                    onApply(times)
                } label: {
                    Label("Kühlgare übernehmen", systemImage: "snowflake")
                        .font(Theme.bodyFont(14).weight(.semibold))
                }
                .accessibilityIdentifier("plan.applyColdProof")
                Text("Übernimmt die Zeit mit der Hefe des Rezepts, nur für diesen Plan. Wer die Zeit behalten will, nimmt den genannten Anteil der Hefe; den Rechner dazu gibt es unter Mehr → Rechner → Kühlgare.")
                    .font(Theme.bodyFont(13))
                    .foregroundColor(Theme.subtitle)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if isAdjusted, let onReset {
                Button(action: onReset) {
                    Label("Dauern des Rezepts verwenden", systemImage: "arrow.uturn.backward")
                        .font(Theme.bodyFont(14))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

#Preview("Kühlgare heute") {
    ScrollView {
        ColdProofTodayCardView(steps: [ColdProof.Step(index: 3, minutes: 2880, temperature: 2)],
                               currentMinutes: { _ in 2880 }, isAdjusted: false,
                               onApply: { _ in }, onReset: nil)
        .padding()
    }
    .warmBackground()
}

#Preview("Gare heute") {
    @Previewable @State var temperature = 18
    @Previewable @State var phaseTemperatures: [ProofTiming.Phase: Int] = [:]
    let steps = [ProofTiming.Step(index: 0, phase: .preferment, minutes: 600),
                 ProofTiming.Step(index: 2, phase: .bulk, minutes: 180, statedTemperature: 24),
                 ProofTiming.Step(index: 4, phase: .final, minutes: 60)]
    let history = [BakeHistoryFacts(roomTemperature: 21, bulkProofMinutes: 230)]
    ScrollView {
        ProofTodayCardView(temperature: $temperature,
                           phaseTemperatures: $phaseTemperatures,
                           adjustments: ProofTiming.adjustments(steps: steps, history: history, at: Double(temperature),
                                                                phaseTemperatures: phaseTemperatures.mapValues(Double.init)),
                           isApplied: { _ in false },
                           isAdjusted: false,
                           recipeDurations: ProofTiming.recipeDurations(steps: steps, history: history),
                           onApplyToday: { },
                           onReset: { },
                           onApplyHistory: { })
        .padding()
    }
    .warmBackground()
}
