import BakePlannerCore
import Foundation
import SwiftUI

/// What a tapped ingredient line hands to a sheet: the recipe as stored and
/// the position of the line within it. The grams are shown at the scale the
/// recipe screen uses, so they match the line that was tapped; a copy keeps
/// the base amounts, as every recipe does.
struct IngredientLineRequest {
    let recipe: StoredRecipe
    let componentIndex: Int
    let ingredientIndex: Int
    let scale: Double
}

/// Writes an adjusted recipe the way the iPhone does: a new copy marked as
/// adjusted, or — when the recipe on screen is itself such a copy — the
/// change into that copy, so a second adjustment does not stack copies.
/// Hands back the recipe to show afterwards, nil when saving failed.
@MainActor
private func keepAdjusted(_ content: RecipeExportData, note: String, of recipe: StoredRecipe, in model: AppModel) -> StoredRecipe? {
    if recipe.adjustedOn != nil {
        var changed = recipe
        changed.content = content
        changed.adjustedOn = Date()
        return model.save(changed) ? model.recipe(id: recipe.id) : nil
    }
    // A copy of an own recipe is its variant; a public recipe's copy (no
    // store key of its own yet) stands on its own.
    let origin = model.recipe(id: recipe.id) != nil ? recipe.id : nil
    return model.addAdjustedCopy(content, originID: origin, note: note)
}

/// Common pieces of both sheets: dough yield before and after, the warning
/// when the component has no liquid to move, and the footer about the scale.
struct YieldChangeRows: View {
    let before: DoughComposition.Result?
    let after: DoughComposition.Result?

    var body: some View {
        if let before, let after {
            HStack {
                Text("Teigausbeute")
                Spacer()
                Text(verbatim: "TA \(Int(before.doughYield.rounded())) → \(Int(after.doughYield.rounded()))")
                    .foregroundStyle(.secondary)
            }
            HStack {
                Text("Hydration")
                Spacer()
                Text(verbatim: "\(Int(before.hydration.rounded())) % → \(Int(after.hydration.rounded())) %")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct ScaleFooter: View {
    let recipe: RecipeExportData
    let scale: Double

    var body: some View {
        if scale != 1 {
            let factor = scale.formatted(.number.precision(.fractionLength(1...2)))
            let grams = String(Plausible.roundedInt(recipe.totalWeight * scale))
            Text("Mengen für Faktor ×\(factor), also \(grams) g Teig. Die Kopie wird mit den Grundmengen des Rezepts angelegt und zeigt denselben Faktor beim Öffnen.")
        }
    }
}

// MARK: - Flour

/// Swaps the flour of a tapped line for another and moves the component's
/// liquid by what the new flour binds; written into a copy of the recipe,
/// or into the copy on screen (FlourSubstitution, as on the iPhone).
struct FlourSubstitutionSheet: View {
    let model: AppModel
    let request: IngredientLineRequest
    /// Told which recipe to show once the sheet is gone.
    let onKept: (StoredRecipe) -> Void
    @State var targetID: String
    @State var saveFailed = false
    @Environment(\.dismiss) var dismiss

    init(model: AppModel, request: IngredientLineRequest, onKept: @escaping (StoredRecipe) -> Void) {
        self.model = model
        self.request = request
        self.onKept = onKept
        // Start on the most common swap: wheat for anything else, spelt for wheat.
        let ingredient = request.recipe.content.components[request.componentIndex].ingredients[request.ingredientIndex]
        let source = FlourSubstitution.recognize(ingredient.name)
        let initial: FlourSubstitution.Flour
        if let source, source == FlourSubstitution.wheat550,
           let spelt = FlourSubstitution.flours(of: .spelt).first(where: { $0.milling == .type(630) }) {
            initial = spelt
        } else {
            initial = FlourSubstitution.wheat550
        }
        _targetID = State(initialValue: initial.id)
    }

    private var content: RecipeExportData { request.recipe.content }
    private var component: RecipeExportComponent { content.components[request.componentIndex] }
    private var ingredient: RecipeExportIngredient { component.ingredients[request.ingredientIndex] }
    private var source: FlourSubstitution.Flour? { FlourSubstitution.recognize(ingredient.name) }
    private var target: FlourSubstitution.Flour {
        FlourSubstitution.catalog.first { $0.id == targetID } ?? FlourSubstitution.wheat550
    }
    private var grams: Double { ingredient.normWeight > 0 ? ingredient.normWeight : ingredient.weight }

    private var applied: FlourSubstitution.Applied? {
        FlourSubstitution.apply(to: content, componentIndex: request.componentIndex,
                                ingredientIndex: request.ingredientIndex, target: target)
    }

    var body: some View {
        let applied = self.applied
        Form {
            Section {
                HStack {
                    Text(verbatim: component.name)
                    Spacer()
                    Text(verbatim: "\(Int((grams * request.scale).rounded())) g \(ingredient.name)")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
                if let source {
                    HStack {
                        Text("Erkannt als")
                        Spacer()
                        Text(verbatim: source.title)
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Im Rezept")
            }

            Section {
                FlourChoice(title: "Ersetzen durch", flourID: $targetID)
            }

            if let applied {
                Section {
                    HStack {
                        if let liquid = applied.adjustedLiquidName {
                            Text(verbatim: liquid)
                        } else {
                            Text("Wasser")
                        }
                        Spacer()
                        Text(verbatim: gramsDeltaText(applied.waterDelta * request.scale))
                            .foregroundStyle(.secondary)
                    }
                    YieldChangeRows(before: DoughComposition.compute(DoughComposition.components(of: content)),
                                    after: DoughComposition.compute(DoughComposition.components(of: applied.recipe)))
                    if applied.waterDelta != 0, !applied.waterAdjusted {
                        Label("In dieser Komponente gibt es keine Flüssigkeit (Wasser, Milch …) – die Flüssigkeit bitte von Hand anpassen.",
                              systemImage: "exclamationmark.triangle.fill")
                            .font(AppFont.footnote)
                            .foregroundStyle(Color.orange)
                    }
                } header: {
                    Text("Ergebnis")
                } footer: {
                    ScaleFooter(recipe: content, scale: request.scale)
                }

                let hints = FlourSubstitution.hints(from: applied.source, to: applied.target,
                                                    ryeShareAfter: FlourSubstitution.ryeShare(in: applied.recipe))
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
                    if request.recipe.adjustedOn != nil {
                        Button("Änderung übernehmen") {
                            keep(applied.recipe, note: applied.variantNote)
                        }
                    } else {
                        Button("Kopie mit Ersatz anlegen") {
                            keep(applied.recipe, note: applied.variantNote)
                        }
                    }
                } footer: {
                    if request.recipe.adjustedOn != nil {
                        Text("Dieses Rezept ist bereits eine angepasste Kopie. Die Änderung wird direkt übernommen, es entsteht keine weitere Kopie.")
                    } else {
                        Text("Legt unter „Eigene Rezepte“ ein neues Rezept mit dem getauschten Mehl und dem angepassten Wasser an, mit dem heutigen Datum im Namen, und öffnet es. Das Original bleibt unverändert.")
                    }
                }
            } else {
                Section {
                    Text("Diese Zutat wird nicht als Mehl erkannt.")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Text("Richtwerte: Mehle werden 1:1 nach Gewicht getauscht, nur das Wasser ändert sich. Wie viel ein Mehl bindet, schwankt je nach Mühle und Ernte – der Teig hat das letzte Wort.")
                    .font(AppFont.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Mehl ersetzen")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
        }
        .alert("Speichern fehlgeschlagen", isPresented: $saveFailed) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        }
    }

    private func keep(_ content: RecipeExportData, note: String) {
        if let kept = keepAdjusted(content, note: note, of: request.recipe, in: model) {
            onKept(kept)
            dismiss()
        } else {
            saveFailed = true
        }
    }
}

// MARK: - Starter TA

/// Exchanges the starter of a tapped line for one of another TA and moves
/// the component's liquid so flour and water stay as the recipe meant them;
/// written into a copy, or into the copy on screen (StarterYieldAdjustment).
struct StarterYieldSheet: View {
    let model: AppModel
    let request: IngredientLineRequest
    let onKept: (StoredRecipe) -> Void
    @State var targetYield: Int
    @State var saveFailed = false
    @Environment(\.dismiss) var dismiss

    init(model: AppModel, request: IngredientLineRequest, onKept: @escaping (StoredRecipe) -> Void) {
        self.model = model
        self.request = request
        self.onKept = onKept
        let content = request.recipe.content
        let ingredient = content.components[request.componentIndex].ingredients[request.ingredientIndex]
        let source = StarterYieldAdjustment.recognize(ingredient, componentNames: content.components.map(\.name))
        // Start on the starter one keeps, as set in the settings.
        _targetYield = State(initialValue: source?.kind == .lievitoMadre
                             ? AppSettings.storedLievitoMadreDoughYield
                             : AppSettings.storedStarterDoughYield)
    }

    private var content: RecipeExportData { request.recipe.content }
    private var component: RecipeExportComponent { content.components[request.componentIndex] }
    private var ingredient: RecipeExportIngredient { component.ingredients[request.ingredientIndex] }
    private var source: StarterYieldAdjustment.Source? {
        StarterYieldAdjustment.recognize(ingredient, componentNames: content.components.map(\.name))
    }
    private var grams: Double { ingredient.normWeight > 0 ? ingredient.normWeight : ingredient.weight }
    private var presets: [Int] { AppSettings.storedStarterDoughYieldPresets }

    private var applied: StarterYieldAdjustment.Applied? {
        StarterYieldAdjustment.apply(to: content, componentIndex: request.componentIndex,
                                     ingredientIndex: request.ingredientIndex, targetYield: Double(targetYield))
    }

    /// Grams as the recipe screen shows them, at its scale.
    private func shown(_ baseGrams: Double) -> String {
        "\(Int((baseGrams * request.scale).rounded())) g"
    }

    var body: some View {
        let applied = self.applied
        Form {
            Section {
                HStack {
                    Text(verbatim: component.name)
                    Spacer()
                    Text(verbatim: "\(shown(grams)) \(ingredient.name)")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
                if let source {
                    HStack {
                        Text("Erkannt als")
                        Spacer()
                        HStack(spacing: 0) {
                            starterKindText(source.kind)
                            Text(verbatim: ", TA \(Int(source.doughYield.rounded()))")
                        }
                        .foregroundStyle(.secondary)
                    }
                    if source.yieldSource == .setting {
                        HStack {
                            Text("TA laut")
                            Spacer()
                            Text("Einstellungen")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("Im Rezept")
            }

            Section {
                Text("Vorhandenes Anstellgut")
                Picker("Vorhandenes Anstellgut", selection: $targetYield) {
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
            }

            if let applied {
                Section {
                    HStack {
                        starterKindText(applied.source.kind)
                        Spacer()
                        Text(verbatim: "\(shown(applied.source.grams)) → \(shown(applied.starterGrams))")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        if let liquid = applied.adjustedLiquidName {
                            Text(verbatim: liquid)
                        } else {
                            Text("Wasser")
                        }
                        Spacer()
                        Text(verbatim: gramsDeltaText(applied.waterDelta * request.scale))
                            .foregroundStyle(.secondary)
                    }
                    YieldChangeRows(before: DoughComposition.compute(DoughComposition.components(of: content)),
                                    after: DoughComposition.compute(DoughComposition.components(of: applied.recipe)))
                    if applied.waterDelta != 0, !applied.waterAdjusted {
                        Label("In dieser Komponente gibt es keine Flüssigkeit (Wasser, Milch …) – die Flüssigkeit bitte von Hand anpassen.",
                              systemImage: "exclamationmark.triangle.fill")
                            .font(AppFont.footnote)
                            .foregroundStyle(Color.orange)
                    }
                    if applied.waterShortfall > 0 {
                        Label {
                            Text("Die Komponente hat nicht genug Flüssigkeit, um \(shown(applied.waterShortfall)) wegzunehmen – bitte an anderer Stelle im Rezept ausgleichen.")
                                .font(AppFont.footnote)
                        } icon: {
                            Image(systemName: "exclamationmark.triangle.fill")
                        }
                        .foregroundStyle(Color.orange)
                    }
                } header: {
                    Text("Ergebnis")
                } footer: {
                    ScaleFooter(recipe: content, scale: request.scale)
                }

                let hints = StarterYieldAdjustment.hints(from: applied.source.doughYield, to: applied.targetYield,
                                                         yieldSource: applied.source.yieldSource)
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
                    if request.recipe.adjustedOn != nil {
                        Button("Änderung übernehmen") {
                            keep(applied.recipe, note: applied.variantNote)
                        }
                    } else {
                        Button("Kopie mit Anpassung anlegen") {
                            keep(applied.recipe, note: applied.variantNote)
                        }
                    }
                } footer: {
                    if request.recipe.adjustedOn != nil {
                        Text("Dieses Rezept ist bereits eine angepasste Kopie. Die Änderung wird direkt übernommen, es entsteht keine weitere Kopie.")
                    } else {
                        Text("Legt unter „Eigene Rezepte“ ein neues Rezept mit dem angepassten Anstellgut und Wasser an, mit dem heutigen Datum im Namen, und öffnet es. Das Original bleibt unverändert.")
                    }
                }
            } else {
                Section {
                    Text("Diese Zutat wird nicht als Anstellgut oder Sauerteig erkannt.")
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Text("Das Mehl aus dem Anstellgut bleibt gleich; nur Anstellgut und Wasser verschieben sich gegeneinander. Teigausbeute und Gesamtgewicht des Teigs ändern sich dadurch nicht.")
                    .font(AppFont.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Anstellgut-TA anpassen")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
        }
        .alert("Speichern fehlgeschlagen", isPresented: $saveFailed) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        }
    }

    private func keep(_ content: RecipeExportData, note: String) {
        if let kept = keepAdjusted(content, note: note, of: request.recipe, in: model) {
            onKept(kept)
            dismiss()
        } else {
            saveFailed = true
        }
    }

    /// "Anstellgut" in the app's language; the Italian and French kinds
    /// keep their names, as on the iPhone.
    private func starterKindText(_ kind: DoughComposition.StarterKind) -> Text {
        switch kind {
        case .sourdough: return Text("Anstellgut")
        case .lievitoMadre: return Text(verbatim: "Lievito Madre")
        case .pateFermentee: return Text(verbatim: "Pâte fermentée")
        case .biga: return Text(verbatim: "Biga")
        case .poolish: return Text(verbatim: "Poolish")
        }
    }
}

// MARK: - Sourdough and yeast swapped

/// "Triebmittel tauschen", as on the iPhone: yeast in place of the
/// sourdough or the other way round, written into a new variant
/// (LeaveningSwap). Amount and time are tied: either one's − and + sets
/// it, the other follows. Steppers count in whole steps of the amount.
struct LeaveningSwapSheet: View {
    let model: AppModel
    let recipe: StoredRecipe
    let onKept: (StoredRecipe) -> Void
    @State var directionRaw: String
    @State var draft: LeaveningSwap.Draft?
    @State var saveFailed = false
    @State var confirmsInPlace = false
    @Environment(\.dismiss) var dismiss

    private let analysis: LeaveningSwap.Analysis
    private let starterYield = AppSettings.storedStarterDoughYield

    init(model: AppModel, recipe: StoredRecipe, onKept: @escaping (StoredRecipe) -> Void) {
        self.model = model
        self.recipe = recipe
        self.onKept = onKept
        let analysis = LeaveningSwap.analyze(recipe.content)
        self.analysis = analysis
        let first = analysis.directions.first ?? .toYeast
        _directionRaw = State(initialValue: first.rawValue)
        _draft = State(initialValue: LeaveningSwap.Draft(analysis, direction: first))
    }

    private var applied: LeaveningSwap.Applied? {
        guard let draft else { return nil }
        return LeaveningSwap.apply(draft, to: recipe.content, starterYield: Double(starterYield))
    }

    var body: some View {
        Form {
            if analysis.directions.count > 1 {
                Section {
                    Picker("Triebmittel tauschen", selection: $directionRaw) {
                        ForEach(analysis.directions) { direction in
                            Text(verbatim: direction.title()).tag(direction.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
            }

            Section {
                ForEach(LeaveningSwap.recipeLines(analysis), id: \.self) { line in
                    Text(verbatim: line)
                }
            } header: {
                Text("Im Rezept")
            }

            if let draft {
                Section {
                    if draft.direction == .toYeast {
                        Picker("Hefe", selection: Binding(get: { draft.yeastKind.rawValue },
                                                          set: { raw in
                                                              if let kind = LeaveningSwap.YeastKind(rawValue: raw) { self.draft?.setYeastKind(kind) }
                                                          })) {
                            ForEach(LeaveningSwap.YeastKind.allCases) { kind in
                                Text(verbatim: kind.title()).tag(kind.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                    Stepper(value: amountSteps(draft), in: stepRange(draft)) {
                        // The name is already in the app's language.
                        HStack {
                            Text(verbatim: LeaveningSwap.leaveningName(draft, starterYield: starterYield))
                            Spacer()
                            Text(verbatim: "\(LeaveningSwap.gramsText(draft.grams, direction: draft.direction)) · \(LeaveningSwap.percentText(draft.share))")
                                .foregroundStyle(.secondary)
                        }
                    }
                    Stepper(value: Binding(get: { draft.minutes / 15 }, set: { self.draft?.setMinutes($0 * 15) }),
                            in: (LeaveningSwap.minutesRange.lowerBound / 15)...(LeaveningSwap.minutesRange.upperBound / 15)) {
                        ValueLabel(title: "Stock- und Stückgare", value: DurationInput.text(forMinutes: draft.minutes))
                    }
                } header: {
                    Text(verbatim: draft.direction.title())
                } footer: {
                    Text("Menge und Zeit hängen zusammen: Änderst Du das eine, rechnet die App das andere aus. Faustwerte für etwa 22 °C; die Schritte für Stock- und Stückgare bekommen die neue Zeit.")
                }

                if let applied {
                    if !applied.hints.isEmpty {
                        Section {
                            ForEach(applied.hints) { hint in
                                Label {
                                    Text(verbatim: hint.text())
                                } icon: {
                                    Image(systemName: "info.circle")
                                }
                            }
                        } header: {
                            Text("Worauf achten")
                        }
                    }
                    Section {
                        Button("Im Rezept übernehmen") {
                            confirmsInPlace = true
                        }
                        Button("Variante anlegen") {
                            keep(applied)
                        }
                    } footer: {
                        Text("„Im Rezept übernehmen“ ändert Zutaten und Schritte dieses Rezepts. „Variante anlegen“ lässt es unverändert und legt eine Variante mit dem neuen Triebmittel an. Das Mehl und das Wasser des Teigs bleiben in beiden Fällen gleich.")
                    }
                }
            } else {
                Section {
                    Text("Das Rezept enthält weder Sauerteig noch Hefe.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Triebmittel tauschen")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Abbrechen") {
                    dismiss()
                }
            }
        }
        .onChange(of: directionRaw) { _, raw in
            if let direction = LeaveningSwap.Direction(rawValue: raw) {
                draft = LeaveningSwap.Draft(analysis, direction: direction)
            }
        }
        .alert("Rezept ändern?", isPresented: $confirmsInPlace) {
            Button("Im Rezept übernehmen") {
                if let applied { applyInPlace(applied) }
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text(verbatim: applied?.variantNote ?? "")
        }
        .alert("Speichern fehlgeschlagen", isPresented: $saveFailed) {
            Button {
            } label: {
                Text(verbatim: "OK")
            }
        }
    }

    /// The amount counted in the draft's steps (half grams of fresh yeast,
    /// ten grams of sourdough …).
    private func amountSteps(_ draft: LeaveningSwap.Draft) -> Binding<Int> {
        Binding(get: { Int((draft.grams / draft.gramsStep).rounded()) },
                set: { self.draft?.setGrams(Double($0) * draft.gramsStep) })
    }

    private func stepRange(_ draft: LeaveningSwap.Draft) -> ClosedRange<Int> {
        let lower = Int((draft.gramsRange.lowerBound / draft.gramsStep).rounded(.up))
        let upper = max(lower, Int((draft.gramsRange.upperBound / draft.gramsStep).rounded(.down)))
        return lower...upper
    }

    /// Writes the swap into the recipe itself; the name stays.
    private func applyInPlace(_ applied: LeaveningSwap.Applied) {
        var changed = recipe
        var content = applied.recipe
        content.name = recipe.content.name
        changed.content = content
        if model.save(changed), let saved = model.recipe(id: recipe.id) {
            onKept(saved)
            dismiss()
        } else {
            saveFailed = true
        }
    }

    private func keep(_ applied: LeaveningSwap.Applied) {
        if let kept = model.addAdjustedCopy(applied.recipe, originID: recipe.id, note: applied.variantNote) {
            onKept(kept)
            dismiss()
        } else {
            saveFailed = true
        }
    }
}
