//
//  DoughTemperatureCalculatorView.swift
//  BackPlaner
//
//  Works out the water temperature a straight dough or one with a
//  preferment needs to hit a target dough temperature, by the baker's
//  standard "Desired Dough Temperature" method (see DoughTemperatureCalculator).
//

import BakePlannerCore
import SwiftUI

struct DoughTemperatureCalculatorView: View {

    @State private var targetDoughTemperature = 24
    @State private var roomTemperature = 21
    @State private var flourAtRoomTemperature = true
    @State private var flourTemperature = 21
    @State private var usesPreferment = false
    @State private var prefermentTemperature = 21

    /// Calibrated per mixer/kneading style; see the footer below.
    @AppStorage(AppSettingsKeys.doughFrictionFactor) private var frictionFactor = AppSettings.defaultFrictionFactor

    private var effectiveFlourTemperature: Int {
        flourAtRoomTemperature ? roomTemperature : flourTemperature
    }

    private var waterTemperature: Int {
        DoughTemperatureCalculator.waterTemperature(
            targetDoughTemperature: targetDoughTemperature,
            roomTemperature: roomTemperature,
            flourTemperature: effectiveFlourTemperature,
            frictionFactor: frictionFactor,
            prefermentTemperature: usesPreferment ? prefermentTemperature : nil
        )
    }

    private var feasibilityMessage: LocalizedStringKey? {
        switch DoughTemperatureCalculator.feasibility(ofWaterTemperature: waterTemperature) {
        case .ok:      return nil
        case .tooCold: return "Kälter als Eiswasser – mit diesen Werten kaum erreichbar."
        case .tooHot:  return "Sehr heißes Wasser nötig – prüfe Ziel- und Reibungswärme."
        }
    }

    var body: some View {
        Form {
            Section {
                VStack(spacing: 6) {
                    Text("Schüttwassertemperatur")
                        .font(Theme.bodyFont(14))
                        .foregroundColor(Theme.subtitle)

                    Text("\(waterTemperature) °C")
                        .font(Theme.brandFont(40))
                        .foregroundColor(Theme.cardTitle)

                    if let feasibilityMessage {
                        Label {
                            Text(feasibilityMessage)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill")
                        }
                        .font(.footnote)
                        .foregroundColor(Theme.warning)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
            }
            .listRowBackground(Color.clear)

            Section("Zieltemperatur") {
                Stepper(value: $targetDoughTemperature, in: 15...32) {
                    LabeledContent("Teig", value: "\(targetDoughTemperature) °C")
                }
            }

            Section("Zutaten") {
                Stepper(value: $roomTemperature, in: 0...35) {
                    LabeledContent("Raum", value: "\(roomTemperature) °C")
                }

                Toggle("Mehl hat Raumtemperatur", isOn: $flourAtRoomTemperature)

                if !flourAtRoomTemperature {
                    Stepper(value: $flourTemperature, in: -10...35) {
                        LabeledContent("Mehl", value: "\(flourTemperature) °C")
                    }
                }

                Toggle("Mit Sauerteig oder Vorteig", isOn: $usesPreferment)

                if usesPreferment {
                    Stepper(value: $prefermentTemperature, in: 0...35) {
                        LabeledContent("Sauerteig/Vorteig", value: "\(prefermentTemperature) °C")
                    }
                }
            }

            Section {
                Stepper(value: $frictionFactor,
                        in: AppSettings.minimumFrictionFactor...AppSettings.maximumFrictionFactor) {
                    LabeledContent("Reibungswärme", value: "\(frictionFactor) °C")
                }
            } footer: {
                Text("Die Wärme, die der Teig zusätzlich beim Kneten aufnimmt. Vergleiche nach dem Kneten die gemessene Teigtemperatur mit der Zieltemperatur und passe den Wert entsprechend an – einmal kalibriert, gilt er für jedes Rezept.")
            }
        }
        .clearScrollBackground()
        .warmBackground()
        .navigationTitle("Teigtemperatur")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DoughTemperatureCalculatorView()
    }
}

// MARK: - Cold proof ("Kühlgare")

/// A recipe's cold proof moved to the baker's fridge: the recipe proofs
/// 48 hours at 2 °C, the fridge holds 6 °C — less yeast for the same time,
/// the same yeast for less time, or a time of one's own (ColdProof). Kept
/// beside the dough temperature: both are about temperatures, and the
/// fridge temperature is stored as a setting the plan reads as well.
struct ColdProofCalculatorView: View {

    @State private var recipeTemperature = 2
    @State private var recipeHours = 48
    @State private var yeastGrams = 0.0
    @State private var keep = ColdProof.Keep.time
    @State private var ownHours = 24
    @State private var considersCooling = false
    @State private var doughTemperature = 22
    @State private var size = ColdProof.DoughSize.balls
    @AppStorage(AppSettingsKeys.fridgeTemperature) private var fridgeTemperature = ColdProof.defaultFridgeTemperature

    private var result: ColdProof.Result? {
        ColdProof.convert(ColdProof.Recipe(minutes: recipeHours * 60, temperature: Double(recipeTemperature),
                                           yeastGrams: yeastGrams > 0 ? yeastGrams : nil),
                          fridge: Double(fridgeTemperature), keep: keep, ownMinutes: ownHours * 60,
                          doughTemperature: considersCooling ? Double(doughTemperature) : nil, size: size)
    }

    var body: some View {
        Form {
            Section {
                VStack(spacing: 6) {
                    if let result {
                        if keep == .yeast {
                            Text("Dauer im Kühlschrank")
                                .font(Theme.bodyFont(14))
                                .foregroundColor(Theme.subtitle)
                            Text(verbatim: DurationInput.text(forMinutes: result.minutes))
                                .font(Theme.brandFont(40))
                                .foregroundColor(Theme.cardTitle)
                            Text("mit der Hefe des Rezepts")
                                .font(Theme.bodyFont(14))
                                .foregroundColor(Theme.subtitle)
                        } else {
                            let share = "\(Int((result.yeastFactor * 100).rounded())) %"
                            Text("Hefe")
                                .font(Theme.bodyFont(14))
                                .foregroundColor(Theme.subtitle)
                            Text(verbatim: result.yeastGrams.map { ColdProof.gramsText($0) } ?? share)
                                .font(Theme.brandFont(40))
                                .foregroundColor(Theme.cardTitle)
                            Text("\(share) der Rezeptmenge für \(DurationInput.text(forMinutes: result.minutes))")
                                .font(Theme.bodyFont(14))
                                .foregroundColor(Theme.subtitle)
                            if result.isSmallYeast {
                                Text("So wenig Hefe wiegt man schwer: 1 g Hefe in 100 g Wasser auflösen und davon je 0,1 g Hefe 10 g abnehmen – das Wasser vom Schüttwasser abziehen.")
                                    .font(.footnote)
                                    .foregroundColor(Theme.warning)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    } else {
                        Text("Bei dieser Temperatur gärt der Teig kaum – länger als zwei Wochen.")
                            .font(Theme.bodyFont(15))
                            .foregroundColor(Theme.warning)
                            .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
            }
            .listRowBackground(Color.clear)

            Section("Rezept") {
                Stepper(value: $recipeTemperature, in: ColdProof.temperatureRange) {
                    LabeledContent("Temperatur", value: "\(recipeTemperature) °C")
                }
                Stepper(value: $recipeHours, in: 1...168) {
                    LabeledContent("Dauer", value: DurationInput.text(forMinutes: recipeHours * 60))
                }
                LabeledContent("Hefe in g (optional)") {
                    NumberField("Menge", value: $yeastGrams)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 100)
                }
            }

            Section("Dein Kühlschrank") {
                Stepper(value: $fridgeTemperature, in: ColdProof.temperatureRange) {
                    LabeledContent("Temperatur", value: "\(fridgeTemperature) °C")
                }
                Picker("Umrechnen", selection: $keep) {
                    ForEach(ColdProof.Keep.allCases) { keep in
                        Text(verbatim: keep.title()).tag(keep)
                    }
                }
                .pickerStyle(.segmented)
                if keep == .ownTime {
                    Stepper(value: $ownHours, in: 1...168) {
                        LabeledContent("Eigene Dauer", value: DurationInput.text(forMinutes: ownHours * 60))
                    }
                }
            }

            Section {
                Toggle("Abkühlen mitrechnen", isOn: $considersCooling)
                if considersCooling {
                    Stepper(value: $doughTemperature, in: 10...30) {
                        LabeledContent("Teigtemperatur beim Einstellen", value: "\(doughTemperature) °C")
                    }
                    Picker("Teig", selection: $size) {
                        ForEach(ColdProof.DoughSize.allCases) { size in
                            Text(verbatim: size.title()).tag(size)
                        }
                    }
                }
            } footer: {
                Text("Ein warmer Teig braucht Stunden, bis er kalt ist, und gärt so lange kräftig weiter – Teiglinge etwa 1½ Stunden, eine Teigwanne 3 bis 4. Kalt angeteigt spart man Hefe.")
            }

            Section {
            } footer: {
                Text("Faustwerte aus einem Kältemodell: Nahe 0 °C bremst die Hefe stärker als im warmen Raum. Stell den Teig an den kältesten Platz (Null-Grad-Fach, Rückwand), prüf die Temperatur mit einem Thermometer und achte auf den Teig: Er soll sichtbar, aber nicht übermäßig aufgehen.")
            }
        }
        .clearScrollBackground()
        .warmBackground()
        .navigationTitle("Kühlgare")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Kühlgare") {
    NavigationStack {
        ColdProofCalculatorView()
    }
}
