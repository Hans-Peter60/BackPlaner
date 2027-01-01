import BakePlannerCore
import Foundation
import SwiftUI

/// The free-standing calculators, behind "Mehr" → "Rechner" as on the
/// iPhone: the water temperature for a target
/// dough temperature, swapping a flour, and exchanging a starter for one of
/// another TA. The arithmetic and the hints come from BakePlannerCore; the
/// wording is the iPhone's.
enum Calculator: Int {
    case doughTemperature
    case flourSubstitution
    case starterYield
    case doughWeightFromTin
    case coldProof
}

/// "Mehr" → "Rechner": the four calculators on one page, as on the
/// iPhone. Each opens pushed; "Fertig" there closes the whole sheet.
struct CalculatorListView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        List {
            NavigationLink {
                CalculatorSheet(calculator: .doughTemperature)
            } label: {
                Text("Teigtemperatur")
            }
            NavigationLink {
                CalculatorSheet(calculator: .flourSubstitution)
            } label: {
                Text("Mehl ersetzen")
            }
            NavigationLink {
                CalculatorSheet(calculator: .starterYield)
            } label: {
                Text("Anstellgut-TA")
            }
            NavigationLink {
                CalculatorSheet(calculator: .doughWeightFromTin)
            } label: {
                Text("Teigeinlage")
            }
            NavigationLink {
                CalculatorSheet(calculator: .coldProof)
            } label: {
                Text("Kühlgare")
            }
        }
        .navigationTitle("Rechner")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
    }
}

struct CalculatorSheet: View {
    let calculator: Calculator
    @Environment(\.dismiss) var dismiss

    var body: some View {
        Group {
            switch calculator {
            case .doughTemperature: DoughTemperatureView()
            case .flourSubstitution: FlourSubstitutionCalculator()
            case .starterYield: StarterYieldCalculator()
            case .doughWeightFromTin: DoughWeightFromTinCalculator()
            case .coldProof: ColdProofCalculator()
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Fertig") {
                    dismiss()
                }
            }
        }
    }
}

/// The big figure every calculator leads with, and a line under it.
struct CalculatorResult<Detail: View>: View {
    let title: LocalizedStringKey
    let value: String
    @ViewBuilder let detail: Detail

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(AppFont.subheadline)
                .foregroundStyle(.secondary)
            Text(verbatim: value)
                .font(AppFont.bold(.largeTitle))
            detail
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

/// A row with a label and a value, as the iPhone's LabeledContent in a
/// Stepper.
struct ValueLabel: View {
    let title: LocalizedStringKey
    let value: String

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(verbatim: value)
                .foregroundStyle(.secondary)
        }
    }
}

/// "+20 g", "−20 g", "±0 g" — a true minus sign, not a hyphen.
func gramsDeltaText(_ grams: Double) -> String {
    let whole = Plausible.roundedInt(grams)
    if whole == 0 { return "±0 g" }
    return whole > 0 ? "+\(whole) g" : "−\(-whole) g"
}

// MARK: - Dough temperature

/// Works out the water temperature a dough needs to hit a target dough
/// temperature (DoughTemperatureCalculator). The friction factor is kept
/// as a setting under the iPhone's key.
struct DoughTemperatureView: View {
    @State var targetDoughTemperature = 24
    @State var roomTemperature = 21
    @State var flourAtRoomTemperature = true
    @State var flourTemperature = 21
    @State var usesPreferment = false
    @State var prefermentTemperature = 21
    @State var frictionFactor = AppSettings.storedFrictionFactor

    private var waterTemperature: Int {
        DoughTemperatureCalculator.waterTemperature(
            targetDoughTemperature: targetDoughTemperature,
            roomTemperature: roomTemperature,
            flourTemperature: flourAtRoomTemperature ? roomTemperature : flourTemperature,
            frictionFactor: frictionFactor,
            prefermentTemperature: usesPreferment ? prefermentTemperature : nil
        )
    }

    var body: some View {
        Form {
            Section {
                CalculatorResult(title: "Schüttwassertemperatur", value: "\(waterTemperature) °C") {
                    switch DoughTemperatureCalculator.feasibility(ofWaterTemperature: waterTemperature) {
                    case .ok:
                        EmptyView()
                    case .tooCold:
                        Label("Kälter als Eiswasser – mit diesen Werten kaum erreichbar.", systemImage: "exclamationmark.triangle.fill")
                            .font(AppFont.footnote)
                            .foregroundStyle(Color.orange)
                    case .tooHot:
                        Label("Sehr heißes Wasser nötig – prüfe Ziel- und Reibungswärme.", systemImage: "exclamationmark.triangle.fill")
                            .font(AppFont.footnote)
                            .foregroundStyle(Color.orange)
                    }
                }
            }

            Section {
                Stepper(value: $targetDoughTemperature, in: 15...32) {
                    ValueLabel(title: "Teig", value: "\(targetDoughTemperature) °C")
                }
            } header: {
                Text("Zieltemperatur")
            }

            Section {
                Stepper(value: $roomTemperature, in: 0...35) {
                    ValueLabel(title: "Raum", value: "\(roomTemperature) °C")
                }
                Toggle("Mehl hat Raumtemperatur", isOn: $flourAtRoomTemperature)
                if !flourAtRoomTemperature {
                    Stepper(value: $flourTemperature, in: -10...35) {
                        ValueLabel(title: "Mehl", value: "\(flourTemperature) °C")
                    }
                }
                Toggle("Mit Sauerteig oder Vorteig", isOn: $usesPreferment)
                if usesPreferment {
                    Stepper(value: $prefermentTemperature, in: 0...35) {
                        ValueLabel(title: "Sauerteig/Vorteig", value: "\(prefermentTemperature) °C")
                    }
                }
            } header: {
                Text("Zutaten")
            }

            Section {
                Stepper(value: $frictionFactor,
                        in: AppSettings.minimumFrictionFactor...AppSettings.maximumFrictionFactor) {
                    ValueLabel(title: "Reibungswärme", value: "\(frictionFactor) °C")
                }
            } footer: {
                Text("Die Wärme, die der Teig zusätzlich beim Kneten aufnimmt. Vergleiche nach dem Kneten die gemessene Teigtemperatur mit der Zieltemperatur und passe den Wert entsprechend an – einmal kalibriert, gilt er für jedes Rezept.")
            }
        }
        .navigationTitle("Teigtemperatur")
        .onChange(of: frictionFactor) { _, value in
            SettingsFile.set(value, forKey: AppSettingsKeys.doughFrictionFactor)
        }
    }
}

// MARK: - Cold proof

/// A recipe's cold proof moved to the baker's fridge (ColdProof): the same
/// time with less or more yeast, the same yeast for another time, or an own
/// time with the yeast that goes with it. The fridge temperature is a
/// setting under the iPhone's key, shared with "Gare heute".
struct ColdProofCalculator: View {
    @State var recipeTemperature = 2
    @State var recipeHours = 48
    @State var yeastText = ""
    @State var keepRaw = ColdProof.Keep.time.rawValue
    @State var ownHours = 24
    @State var considersCooling = false
    @State var doughTemperature = 22
    @State var sizeRaw = ColdProof.DoughSize.balls.rawValue
    @State var fridgeTemperature = AppSettings.storedFridgeTemperature

    private var keep: ColdProof.Keep { ColdProof.Keep(rawValue: keepRaw) ?? .time }
    private var size: ColdProof.DoughSize { ColdProof.DoughSize(rawValue: sizeRaw) ?? .balls }

    private var yeastGrams: Double? {
        let value = Double(yeastText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")) ?? 0
        return value > 0 ? min(value, Plausible.maxGrams) : nil
    }

    private var result: ColdProof.Result? {
        ColdProof.convert(ColdProof.Recipe(minutes: recipeHours * 60, temperature: Double(recipeTemperature),
                                           yeastGrams: yeastGrams),
                          fridge: Double(fridgeTemperature), keep: keep, ownMinutes: ownHours * 60,
                          doughTemperature: considersCooling ? Double(doughTemperature) : nil, size: size)
    }

    var body: some View {
        Form {
            Section {
                if let result {
                    if keep == .yeast {
                        CalculatorResult(title: "Dauer im Kühlschrank", value: DurationInput.text(forMinutes: result.minutes)) {
                            Text("mit der Hefe des Rezepts")
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        let share = "\(Int((result.yeastFactor * 100).rounded())) %"
                        CalculatorResult(title: "Hefe", value: result.yeastGrams.map { ColdProof.gramsText($0) } ?? share) {
                            Text("\(share) der Rezeptmenge für \(DurationInput.text(forMinutes: result.minutes))")
                                .foregroundStyle(.secondary)
                            if result.isSmallYeast {
                                Text("So wenig Hefe wiegt man schwer: 1 g Hefe in 100 g Wasser auflösen und davon je 0,1 g Hefe 10 g abnehmen – das Wasser vom Schüttwasser abziehen.")
                                    .font(AppFont.footnote)
                                    .foregroundStyle(Color.orange)
                                    .multilineTextAlignment(.center)
                            }
                        }
                    }
                } else {
                    Text("Bei dieser Temperatur gärt der Teig kaum – länger als zwei Wochen.")
                        .foregroundStyle(Color.orange)
                }
            }

            Section {
                Stepper(value: $recipeTemperature, in: ColdProof.temperatureRange) {
                    ValueLabel(title: "Temperatur", value: "\(recipeTemperature) °C")
                }
                Stepper(value: $recipeHours, in: 1...168) {
                    ValueLabel(title: "Dauer", value: DurationInput.text(forMinutes: recipeHours * 60))
                }
                HStack {
                    Text("Hefe in g (optional)")
                    Spacer()
                    TextField("Menge", text: $yeastText)
                        .keyboardType(.decimalPad)
                        .frame(width: 96)
                }
            } header: {
                Text("Rezept")
            }

            Section {
                Stepper(value: $fridgeTemperature, in: ColdProof.temperatureRange) {
                    ValueLabel(title: "Temperatur", value: "\(fridgeTemperature) °C")
                }
                // A menu row rather than segments: Material's segmented
                // buttons put a checkmark into the chosen segment, and three
                // labels this long then run into the segment borders.
                Picker("Umrechnen", selection: $keepRaw) {
                    ForEach(ColdProof.Keep.allCases) { keep in
                        Text(verbatim: keep.title()).tag(keep.rawValue)
                    }
                }
                if keep == .ownTime {
                    Stepper(value: $ownHours, in: 1...168) {
                        ValueLabel(title: "Eigene Dauer", value: DurationInput.text(forMinutes: ownHours * 60))
                    }
                }
            } header: {
                Text("Dein Kühlschrank")
            }

            Section {
                Toggle("Abkühlen mitrechnen", isOn: $considersCooling)
                if considersCooling {
                    Stepper(value: $doughTemperature, in: 10...30) {
                        ValueLabel(title: "Teigtemperatur beim Einstellen", value: "\(doughTemperature) °C")
                    }
                    Picker("Teig", selection: $sizeRaw) {
                        ForEach(ColdProof.DoughSize.allCases) { size in
                            Text(verbatim: size.title()).tag(size.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            } footer: {
                Text("Ein warmer Teig braucht Stunden, bis er kalt ist, und gärt so lange kräftig weiter – Teiglinge etwa 1½ Stunden, eine Teigwanne 3 bis 4. Kalt angeteigt spart man Hefe.")
            }

            Section {
                Text("Faustwerte aus einem Kältemodell: Nahe 0 °C bremst die Hefe stärker als im warmen Raum. Stell den Teig an den kältesten Platz (Null-Grad-Fach, Rückwand), prüf die Temperatur mit einem Thermometer und achte auf den Teig: Er soll sichtbar, aber nicht übermäßig aufgehen.")
                    .font(AppFont.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Kühlgare")
        .onChange(of: fridgeTemperature) { _, value in
            SettingsFile.set(value, forKey: AppSettingsKeys.fridgeTemperature)
        }
    }
}

// MARK: - Flour substitution

/// A flour from the catalogue, chosen in two steps — grain, then the flour
/// of that grain — because Skip's Picker has no sections.
struct FlourChoice: View {
    let title: LocalizedStringKey
    @Binding var flourID: String

    private var flour: FlourSubstitution.Flour {
        FlourSubstitution.catalog.first { $0.id == flourID } ?? FlourSubstitution.wheat550
    }

    var body: some View {
        Text(title)
            .font(AppFont.headline)
        Picker("Getreide", selection: Binding(
            get: { flour.grain.rawValue },
            set: { raw in
                if let grain = FlourSubstitution.Grain(rawValue: raw),
                   let first = FlourSubstitution.flours(of: grain).first {
                    flourID = first.id
                }
            })) {
            ForEach(FlourSubstitution.Grain.allCases) { grain in
                Text(verbatim: grain.title).tag(grain.rawValue)
            }
        }
        Picker("Mehl", selection: $flourID) {
            ForEach(FlourSubstitution.flours(of: flour.grain)) { flour in
                Text(verbatim: flour.title).tag(flour.id)
            }
        }
    }
}

/// Swapping one flour for another: the water changes, the flour weight
/// does not (FlourSubstitution).
struct FlourSubstitutionCalculator: View {
    @State var gramsText = "500"
    @State var sourceID = FlourSubstitution.wheat550.id
    @State var targetID = FlourSubstitution.flours(of: .spelt).first { $0.milling == .type(630) }?.id
        ?? FlourSubstitution.wheat550.id

    private var grams: Double { min(Double(gramsText.filter(\.isNumber).prefix(7)) ?? 0, Plausible.maxGrams) }
    private var source: FlourSubstitution.Flour {
        FlourSubstitution.catalog.first { $0.id == sourceID } ?? FlourSubstitution.wheat550
    }
    private var target: FlourSubstitution.Flour {
        FlourSubstitution.catalog.first { $0.id == targetID } ?? FlourSubstitution.wheat550
    }

    /// "+4 %" — what a flour binds beyond wheat 550.
    private func extraWaterText(_ share: Double) -> String {
        let percent = Int((share * 100).rounded())
        if percent == 0 { return "±0\u{00A0}%" }
        return percent > 0 ? "+\(percent)\u{00A0}%" : "−\(-percent)\u{00A0}%"
    }

    var body: some View {
        Form {
            Section {
                CalculatorResult(title: "Wasser anpassen",
                                 value: gramsDeltaText(FlourSubstitution.waterDelta(grams: grams, from: source, to: target))) {
                    Text(verbatim: "\(source.title) \(extraWaterText(source.extraWater)) → \(target.title) \(extraWaterText(target.extraWater))")
                        .font(AppFont.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }

            Section {
                HStack {
                    Text("Menge")
                    Spacer()
                    TextField("Menge", text: $gramsText)
                        .keyboardType(.numberPad)
                        .frame(width: 96)
                    Text(verbatim: "g")
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Mehl")
            }

            Section {
                FlourChoice(title: "Im Rezept", flourID: $sourceID)
            }

            Section {
                FlourChoice(title: "Ersetzen durch", flourID: $targetID)
            }

            let hints = FlourSubstitution.hints(from: source, to: target, ryeShareAfter: nil)
            if !hints.isEmpty {
                Section {
                    ForEach(hints) { hint in
                        Label {
                            flourHintText(hint)
                        } icon: {
                            Image(systemName: "info.circle")
                        }
                    }
                } header: {
                    Text("Worauf achten")
                }
            }

            Section {
                Text("Richtwerte: Mehle werden 1:1 nach Gewicht getauscht, nur das Wasser ändert sich. Wie viel ein Mehl bindet, schwankt je nach Mühle und Ernte – der Teig hat das letzte Wort.")
                    .font(AppFont.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Mehl ersetzen")
    }

}

/// The flour hints in words, as on the iPhone; shared by the calculator
/// and the sheet of a recipe line.
func flourHintText(_ hint: FlourSubstitution.Hint) -> Text {
    switch hint {
    case .speltHandling:
        return Text("Dinkelteig kürzer und schonender kneten, lieber dehnen und falten – er neigt zum Überkneten und wird sonst trocken.")
    case .speltSoaker:
        return Text("Dinkel bindet Wasser langsamer: Ein Quell- oder Kochstück aus einem Teil des Mehls hält die Krume saftig.")
    case .ryeAcidify:
        let share = FlourSubstitution.ryeAcidifyShare.formatted(.percent)
        return Text("Roggen hat kein Klebergerüst: Ab etwa \(share) Roggenanteil den Teig mit Sauerteig versäuern, sonst wird die Krume klitschig.")
    case .ryeMixOnly:
        return Text("Bei über der Hälfte Roggen den Teig nur mischen statt kneten, mit nassen Händen formen und kräftig versäuern.")
    case .emmer:
        return Text("Emmer hat einen weichen Kleber: kurz kneten, kurze Gare, am sichersten in der Kastenform backen.")
    case .einkorn:
        return Text("Einkorn bindet wenig Wasser und ist klebrig: deutlich weniger Wasser, kaum kneten, Kastenform statt freigeschoben.")
    case .durumAutolyse:
        return Text("Hartweizen quillt langsam: 30–60 Minuten Autolyse einplanen; der Teig wird fester und gelblich.")
    case .wholeGrainSoak:
        return Text("Vollkorn braucht Zeit zum Quellen: Autolyse oder ein Brüh-/Quellstück einplanen; die Krume wird dichter.")
    case .coarseMealSoak:
        return Text("Grobes Schrot quillt langsam: über Nacht als Quellstück einweichen oder als Brühstück ansetzen, sonst bleiben harte Körner in der Krume.")
    case .wheatKnead:
        return Text("Weizen hat mehr Kleber als Dinkel, Emmer oder Einkorn: etwas länger kneten, bis der Teig ein Fenster zieht.")
    case .addWaterGradually:
        return Text("Das zusätzliche Wasser nach und nach einarbeiten und nach Teiggefühl korrigieren – Mehle schwanken je nach Mühle und Ernte.")
    }

}

// MARK: - Starter TA

/// A starter of another TA in place of the recipe's: the flour it brings
/// stays the same, starter and water shift against each other
/// (StarterYieldAdjustment).
struct StarterYieldCalculator: View {
    @State var gramsText = "100"
    @State var sourceYield = 150
    @State var targetYield = AppSettings.storedStarterDoughYield

    private var grams: Double { min(Double(gramsText.filter(\.isNumber).prefix(7)) ?? 0, Plausible.maxGrams) }
    private var presets: [Int] { AppSettings.storedStarterDoughYieldPresets }

    var body: some View {
        let starterAfter = StarterYieldAdjustment.starterGrams(grams: grams, from: Double(sourceYield), to: Double(targetYield))
        let waterDelta = StarterYieldAdjustment.waterDelta(grams: grams, from: Double(sourceYield), to: Double(targetYield))
        Form {
            Section {
                CalculatorResult(title: "Anstellgut einsetzen", value: "\(Plausible.roundedInt(starterAfter)) g") {
                    Text("Wasser im Teig: \(gramsDeltaText(waterDelta))")
                    Text(verbatim: "\(Plausible.roundedInt(grams)) g TA \(sourceYield) → TA \(targetYield)")
                        .font(AppFont.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                HStack {
                    Text("Menge")
                    Spacer()
                    TextField("Menge", text: $gramsText)
                        .keyboardType(.numberPad)
                        .frame(width: 96)
                    Text(verbatim: "g")
                        .foregroundStyle(.secondary)
                }
                Stepper(value: $sourceYield,
                        in: AppSettings.minimumStarterDoughYield...AppSettings.maximumStarterDoughYield, step: 5) {
                    ValueLabel(title: "TA im Rezept", value: "TA \(sourceYield)")
                }
            } header: {
                Text("Im Rezept")
            }

            Section {
                // The TAs one keeps starters at, from the settings, as quick
                // picks; the stepper for any other value.
                Text("Mein Anstellgut")
                Picker("Mein Anstellgut", selection: $targetYield) {
                    ForEach(presets, id: \.self) { preset in
                        Text(verbatim: String(preset)).tag(preset)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                Stepper(value: $targetYield,
                        in: AppSettings.minimumStarterDoughYield...AppSettings.maximumStarterDoughYield, step: 5) {
                    ValueLabel(title: "Genauer Wert", value: "TA \(targetYield)")
                }
            } header: {
                Text("Vorhanden")
            }

            let hints = StarterYieldAdjustment.hints(from: Double(sourceYield), to: Double(targetYield), yieldSource: .name)
            if !hints.isEmpty {
                Section {
                    ForEach(hints) { hint in
                        Label {
                            starterHintText(hint)
                        } icon: {
                            Image(systemName: "info.circle")
                        }
                    }
                } header: {
                    Text("Worauf achten")
                }
            }

            Section {
                Text("Das Mehl aus dem Anstellgut bleibt gleich; nur Anstellgut und Wasser verschieben sich gegeneinander. Teigausbeute und Gesamtgewicht des Teigs ändern sich dadurch nicht.")
                    .font(AppFont.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Anstellgut-TA anpassen")
    }

}

/// The starter hints in words, as on the iPhone; shared by the calculator
/// and the sheet of a recipe line.
func starterHintText(_ hint: StarterYieldAdjustment.Hint) -> Text {
    switch hint {
    case .softer:
        return Text("Weicheres Anstellgut (höhere TA) gärt schneller und säuert milder – die Reifezeit des Sauerteigs eher etwas kürzer ansetzen.")
    case .firmer:
        return Text("Festeres Anstellgut (niedrigere TA) arbeitet langsamer und säuert kräftiger – etwas mehr Reifezeit einplanen.")
    case .bigStep:
        return Text("Bei großen TA-Unterschieden lohnt es sich, das Anstellgut vorher mit ein bis zwei Fütterungen auf die gewünschte TA umzustellen.")
    case .assumedYield:
        return Text("Das Rezept nennt keine TA für sein Anstellgut; angenommen ist die TA aus den Einstellungen. Steht sie im Rezept, trage sie in den Zutatennamen ein, etwa „Anstellgut TA 150“.")
    }

}

// MARK: - Dough weight from the tin

/// How much dough a tin or a proofing basket takes (DoughWeightFromTin):
/// a loaf or round tin by its inside measures and a fill factor per dough
/// type, a basket by the makers' ratings. The iPhone's calculator without
/// the jump into a scaled recipe; opened from a recipe's dough weight field
/// (`onApply` set) it hands the weight back into that field.
struct DoughWeightFromTinCalculator: View {
    var onApply: ((Int) -> Void)? = nil
    /// What the recipe's flours and seeds say the dough is; preselects the
    /// dough type when the calculator opens from a recipe.
    var suggestedDoughType: DoughWeightFromTin.DoughType? = nil
    /// 0 loaf tin, 1 round tin, 2 round basket, 3 oval basket.
    @State var shape = 0
    @State var lengthCm = 30
    @State var widthCm = 11
    @State var heightCm = 8
    @State var diameterCm = 22
    @State var doughTypeRaw = DoughWeightFromTin.DoughType.mixed.rawValue
    @State var fillPercent = 45

    private var doughType: DoughWeightFromTin.DoughType {
        DoughWeightFromTin.DoughType(rawValue: doughTypeRaw) ?? DoughWeightFromTin.DoughType.mixed
    }
    private var isBasket: Bool { shape >= 2 }

    private var volume: Double {
        if shape == 0 {
            return DoughWeightFromTin.volumeMilliliters(lengthCm: Double(lengthCm), widthCm: Double(widthCm), heightCm: Double(heightCm))
        }
        if shape == 1 {
            return DoughWeightFromTin.volumeMilliliters(diameterCm: Double(diameterCm), heightCm: Double(heightCm))
        }
        return 0.0
    }

    private var nominal: Int {
        if shape == 2 { return DoughWeightFromTin.basketNominalGrams(shape: .round, measureCm: Double(diameterCm)) }
        if shape == 3 { return DoughWeightFromTin.basketNominalGrams(shape: .oval, measureCm: Double(lengthCm)) }
        return 0
    }

    private var grams: Int {
        isBasket
            ? DoughWeightFromTin.basketDoughGrams(nominalGrams: nominal, doughType: doughType)
            : DoughWeightFromTin.doughGrams(volumeMilliliters: volume, fillFactor: Double(fillPercent) / 100.0)
    }

    /// "0.45" from the whole percentage, without a number formatter.
    private var fillFactorText: String {
        "0." + (fillPercent < 10 ? "0" : "") + String(fillPercent)
    }

    /// "2.6 l" from millilitres.
    private var litresText: String {
        let tenths = Int((volume / 100.0).rounded())
        return "\(tenths / 10).\(tenths % 10) l"
    }

    private var basketAdjustmentText: String {
        let percent = Int(((doughType.basketFactor - 1.0) * 100.0).rounded())
        if percent == 0 { return "±0 %" }
        return percent > 0 ? "+\(percent) %" : "−\(-percent) %"
    }

    var body: some View {
        Form {
            Section {
                CalculatorResult(title: "Teigeinlage", value: "\(grams) g") {
                    if isBasket {
                        Text("Nennwert des Körbchens: \(String(nominal)) g")
                            .font(AppFont.footnote)
                            .foregroundStyle(.secondary)
                        Text("Anpassung für die Teigart: \(basketAdjustmentText)")
                            .font(AppFont.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Volumen \(litresText) × \(fillFactorText) g/ml")
                            .font(AppFont.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section {
                Picker("Form", selection: $shape) {
                    Text("Kastenform").tag(0)
                    Text("Runde Form").tag(1)
                    Text("Gärkörbchen rund").tag(2)
                    Text("Gärkörbchen oval").tag(3)
                }
            } header: {
                Text("Form")
            }

            Section {
                if shape == 0 || shape == 3 {
                    Stepper(value: $lengthCm, in: 10...50) { ValueLabel(title: "Länge", value: "\(lengthCm) cm") }
                }
                if shape == 0 {
                    Stepper(value: $widthCm, in: 5...30) { ValueLabel(title: "Breite", value: "\(widthCm) cm") }
                }
                if shape == 1 || shape == 2 {
                    Stepper(value: $diameterCm, in: 10...40) { ValueLabel(title: "Durchmesser", value: "\(diameterCm) cm") }
                }
                if shape == 0 || shape == 1 {
                    Stepper(value: $heightCm, in: 4...20) { ValueLabel(title: "Höhe", value: "\(heightCm) cm") }
                }
            } header: {
                if isBasket {
                    Text("Maß am oberen Rand")
                } else {
                    Text("Innenmaße")
                }
            }

            Section {
                Picker("Teigart", selection: $doughTypeRaw) {
                    Text("Weizen hell, Toast").tag(DoughWeightFromTin.DoughType.lightWheat.rawValue)
                    Text("Mischbrot").tag(DoughWeightFromTin.DoughType.mixed.rawValue)
                    Text("Roggen, Vollkorn, Saaten").tag(DoughWeightFromTin.DoughType.ryeWholeGrain.rawValue)
                }
                .onChange(of: doughTypeRaw) { _, _ in
                    fillPercent = Int((doughType.fillFactor * 100.0).rounded())
                }
                if !isBasket {
                    Stepper(value: $fillPercent, in: 30...60) {
                        ValueLabel(title: "Füllfaktor", value: "\(fillFactorText) g/ml")
                    }
                }
            } header: {
                Text("Teig")
            } footer: {
                if suggestedDoughType != nil {
                    Text("Die Teigart ist aus den Mehlen und Saaten des Rezepts vorbelegt.")
                }
                if isBasket {
                    Text("Nennwerte, wie Körbchen-Anbieter sie angeben: 500 g bei Ø 18 cm, 750 g bei Ø 20 cm, 1.000 g bei Ø 22 cm, 1.500 g bei Ø 25 cm, 2.000 g bei Ø 28 cm; oval entsprechend 22, 25, 28, 32 und 35 cm Länge. Dazwischen rechnet die App linear. Roggenteig darf schwerer sein, lockerer Weizenteig leichter.")
                } else {
                    Text("Richtwerte: Weizen hell und Toast 0,35–0,40 g je ml, Mischbrot etwa 0,45, Roggen, Vollkorn und Saaten 0,50–0,55. Innen messen, bei schrägen Wänden die Breite auf halber Höhe. Nach dem ersten Backen den Füllfaktor an Dein Ergebnis anpassen.")
                }
            }

            if let onApply {
                Section {
                    Button {
                        onApply(grams)
                    } label: {
                        Label("Als Teiggewicht übernehmen", systemImage: "scalemass")
                    }
                    .disabled(grams <= 0)
                } footer: {
                    Text("Übernimmt dieses Gewicht als Teiggewicht des geöffneten Rezepts; Zutaten, Plan und Einkaufsliste rechnen damit.")
                }
            }
        }
        .navigationTitle("Teigeinlage aus der Form")
        .onAppear {
            if let suggestedDoughType {
                doughTypeRaw = suggestedDoughType.rawValue
                fillPercent = Int((suggestedDoughType.fillFactor * 100.0).rounded())
            }
        }
    }
}
