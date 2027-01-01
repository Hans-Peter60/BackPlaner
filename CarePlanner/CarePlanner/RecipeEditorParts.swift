//
//  RecipeEditorParts.swift
//  CarePlanner
//
//  The pieces of the recipe editor: a position as one row (what, how much,
//  which unit) with a page for the rest of it — alternatives (one material
//  or a group in its place), "only when chosen", the dosing rule, and for a
//  preservation the amount it replaces of another position — and a step as
//  one row with a page for its temperature, waits, order, positions and tips.
//

import BakePlannerCore
import SwiftUI
import UIKit

extension View {
    /// A "Fertig" button above the keyboard: the number pads of the
    /// editor have no return key to close them.
    func keyboardDoneButton() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Fertig") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }
}

/// A position of the recipe by id and name, to pick from.
struct PositionChoice: Identifiable, Hashable {
    let id: String
    let name: String
}

/// One position as one row: name, amount and what else it holds. The row
/// opens the position's page, where everything is edited; a Form row with
/// several controls would hand every tap to the first of them.
struct PositionRow: View {

    @Binding var position: CosmeticPosition
    /// Positions a replacement may take from; empty outside a preservation.
    let replaceable: [PositionChoice]
    /// The whole recipe when it is written in percent, nil otherwise.
    var formula: Binding<CosmeticRecipe>? = nil

    @Environment(CareLibrary.self) private var library

    var body: some View {
        NavigationLink {
            PositionDetailView(position: $position, replaceable: replaceable, formula: formula)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(CareFormat.name(of: position.content, materials: library.materialsByID, recipes: library.recipesByID))
                        .foregroundStyle(Theme.cardTitle)
                    Spacer()
                    Text(amount).monospacedDigit().foregroundStyle(Theme.subtitle)
                }
                if !summary.isEmpty {
                    Text(summary).font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
        }
    }

    /// The amount, or in a recipe in percent its share ("12,5 %").
    private var amount: String {
        guard let recipe = formula?.wrappedValue else { return CareFormat.quantity(position.quantity) }
        return CosmeticPercentFormula.percent(ofPosition: position.id, in: recipe, materials: library.materialsByID,
                                              recipes: library.recipesByID).map(CareFormat.percent)
            ?? CareFormat.quantity(position.quantity)
    }

    /// What the page holds beyond the amount: "1 Alternativen · nur wenn gewählt".
    private var summary: String {
        var parts: [String] = []
        if position.fillsRest { parts.append(String(localized: "füllt bis 100 % auf")) }
        if !position.alternatives.isEmpty { parts.append(String(localized: "\(position.alternatives.count) Alternativen")) }
        if position.optional { parts.append(String(localized: "nur wenn gewählt")) }
        if position.followsDosingRule { parts.append(String(localized: "nach Dosierregel")) }
        if position.replaces != nil { parts.append(String(localized: "ersetzt eine Zutat")) }
        return parts.joined(separator: " · ")
    }
}

/// A raw material or an intermediate.
struct ContentPicker: View {

    @Binding var content: CosmeticPosition.Content
    @Environment(CareLibrary.self) private var library

    var body: some View {
        Picker("Zutat", selection: tag) {
            ForEach(library.materials) { Text($0.name).tag("m:" + $0.id) }
            if !library.intermediates.isEmpty {
                Divider()
                ForEach(library.intermediates) { Text($0.name).tag("r:" + $0.id) }
            }
        }
    }

    private var tag: Binding<String> {
        Binding(get: {
            switch content {
            case .material(let id): return "m:" + id
            case .intermediate(let id): return "r:" + id
            }
        }, set: { tag in
            let id = String(tag.dropFirst(2))
            content = tag.hasPrefix("r:") ? .intermediate(recipeID: id) : .material(id: id)
        })
    }
}

/// Amount, an optional upper end, and the unit.
struct QuantityFields: View {

    @Binding var quantity: CosmeticQuantity

    var body: some View {
        HStack {
            TextField("Menge", value: $quantity.amount, format: .number)
                .keyboardType(.decimalPad)
                .frame(maxWidth: 80)
            Text(verbatim: "–").foregroundStyle(Theme.subtitle)
            TextField("bis", value: $quantity.amountMax, format: .number)
                .keyboardType(.decimalPad)
                .frame(maxWidth: 80)
            Picker("Einheit", selection: $quantity.unit) {
                ForEach(CosmeticQuantity.Unit.allCases, id: \.self) { Text($0.label).tag($0) }
            }
            .labelsHidden()
        }
    }
}

struct PositionDetailView: View {

    @Binding var position: CosmeticPosition
    let replaceable: [PositionChoice]
    var formula: Binding<CosmeticRecipe>? = nil

    @Environment(CareLibrary.self) private var library

    /// The share of a position or a part of an alternative, set through the
    /// whole recipe so the rest is filled again.
    private func percent(_ id: String) -> Binding<Double?> {
        Binding(get: {
            formula.flatMap { CosmeticPercentFormula.percent(ofPosition: id, in: $0.wrappedValue, materials: library.materialsByID,
                                                             recipes: library.recipesByID) }
        }, set: { value in
            guard let formula, let value else { return }
            CosmeticPercentFormula.setPercent(value, ofPosition: id, in: &formula.wrappedValue,
                                              materials: library.materialsByID, recipes: library.recipesByID)
        })
    }

    /// The share as a field, or as text where the recipe sets it (the rest, a dosing rule).
    @ViewBuilder
    private func percentRow(_ id: String, fixed: Bool) -> some View {
        if fixed {
            LabeledContent("Anteil", value: percent(id).wrappedValue.map(CareFormat.percent) ?? "–")
        } else {
            HStack {
                Text("Anteil in %")
                Spacer()
                TextField("Anteil", value: percent(id), format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 100)
            }
        }
    }

    private var dosingRule: CosmeticMaterial.DosingRule? {
        guard case .material(let id) = position.content else { return nil }
        return library.materialsByID[id]?.dosingRule
    }

    var body: some View {
        Form {
            Section {
                ContentPicker(content: $position.content)
                if formula != nil {
                    percentRow(position.id, fixed: position.fillsRest || position.followsDosingRule)
                } else {
                    QuantityFields(quantity: $position.quantity)
                }
                Toggle("ca.", isOn: $position.quantity.approximate)
            } footer: {
                if position.fillsRest {
                    Text("füllt bis 100 % auf")
                }
            }
            Section {
                Toggle("nur wenn gewählt", isOn: $position.optional)
                if position.optional {
                    TextField("Bedingung (z. B. bei trockener Haut)", text: $position.condition)
                }
                if let rule = dosingRule {
                    Toggle(isOn: $position.followsDosingRule) {
                        VStack(alignment: .leading) {
                            Text("nach Dosierregel")
                            Text("\(CareFormat.quantity(rule.amount)) je \(CareFormat.number(rule.perGrams)) g Produkt")
                                .font(.footnote).foregroundStyle(Theme.subtitle)
                        }
                    }
                }
            }
            alternativesSection
            if !replaceable.isEmpty {
                replacementSection
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .keyboardDoneButton()
        .navigationTitle(CareFormat.name(of: position.content, materials: library.materialsByID, recipes: library.recipesByID))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Alternatives

    /// A part of an alternative that stays safe when the row goes: a text
    /// field still focused writes once more as it leaves, after the removal.
    private func alternativePart<Value>(_ index: Int, _ part: Int, _ keyPath: WritableKeyPath<CosmeticPosition, Value>,
                                        _ fallback: Value) -> Binding<Value> {
        Binding(
            get: {
                guard position.alternatives.indices.contains(index), position.alternatives[index].indices.contains(part) else { return fallback }
                return position.alternatives[index][part][keyPath: keyPath]
            },
            set: { value in
                guard position.alternatives.indices.contains(index), position.alternatives[index].indices.contains(part) else { return }
                position.alternatives[index][part][keyPath: keyPath] = value
            })
    }

    /// Ends the typing first, then removes on the next turn.
    private func removeAlternative(_ removal: @escaping () -> Void) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        DispatchQueue.main.async { removal() }
    }

    private var alternativesSection: some View {
        Section {
            ForEach(position.alternatives.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Alternative \(index + 1)").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
                        Spacer()
                        Button(role: .destructive) {
                            removeAlternative { position.alternatives.remove(at: index) }
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Alternative löschen")
                    }
                    ForEach(position.alternatives[index].indices, id: \.self) { part in
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 6) {
                                ContentPicker(content: alternativePart(index, part, \.content, position.content))
                                if formula != nil {
                                    percentRow(position.alternatives[index][part].id, fixed: false)
                                } else {
                                    QuantityFields(quantity: alternativePart(index, part, \.quantity, position.quantity))
                                }
                            }
                            if position.alternatives[index].count > 1 {
                                Button {
                                    removeAlternative { position.alternatives[index].remove(at: part) }
                                } label: {
                                    Image(systemName: "minus.circle")
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel("Zutat entfernen")
                            }
                        }
                    }
                    Button("Zutat dazu (z. B. Kakaobutter und Bienenwachs)", systemImage: "plus") {
                        position.alternatives[index].append(.material(firstMaterialID, position.quantity))
                    }
                    .buttonStyle(.borderless)
                    .font(.footnote)
                }
            }
            Button("Alternative hinzufügen", systemImage: "plus") {
                position.alternatives.append([CosmeticPosition(position.content, position.quantity)])
            }
        } header: {
            Text("Alternativen")
        } footer: {
            Text("Eine Alternative ersetzt diese Zutat ganz; sie kann aus mehreren Zutaten bestehen. Gewählt wird auf der Rezeptseite.")
        }
    }

    private var firstMaterialID: String { library.materials.first?.id ?? "" }

    // MARK: Replacement

    private var replacementSection: some View {
        Section {
            Picker("Ersetzt", selection: replacedID) {
                Text("nichts").tag("")
                ForEach(replaceable) { Text($0.name).tag($0.id) }
            }
            if position.replaces != nil {
                QuantityFields(quantity: replacedQuantity)
            }
        } header: {
            Text("Ersatz")
        } footer: {
            Text("Zum Beispiel: Basiswasser ersetzt 11 ml Wasser. Die Menge wird von der gewählten Zutat abgezogen, die Gesamtmenge bleibt gleich.")
        }
    }

    private var replacedID: Binding<String> {
        Binding(get: { position.replaces?.positionID ?? "" },
                set: { id in
                    position.replaces = id.isEmpty ? nil
                        : CosmeticPosition.Replacement(positionID: id, quantity: position.replaces?.quantity ?? position.quantity)
                })
    }

    private var replacedQuantity: Binding<CosmeticQuantity> {
        Binding(get: { position.replaces?.quantity ?? position.quantity },
                set: { position.replaces?.quantity = $0 })
    }
}

// MARK: Steps

/// A step in the editor's list: its text and what else it holds.
struct StepSummary: View {
    let step: CosmeticStep

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(step.text.isEmpty ? String(localized: "Neuer Schritt") : step.text)
                .foregroundStyle(step.text.isEmpty ? Theme.subtitle : Theme.cardTitle)
                .lineLimit(2)
            let details = details
            if !details.isEmpty {
                Text(details).font(.footnote).foregroundStyle(Theme.subtitle)
            }
        }
    }

    private var details: String {
        var parts: [String] = []
        if let temperature = step.temperature { parts.append("\(CareFormat.number(temperature.celsius)) °C") }
        if let wait = step.waitMinutes { parts.append(String(localized: "\(CareFormat.range(wait)) min")) }
        if let rest = step.restHours { parts.append(String(localized: "\(CareFormat.range(rest)) h Ruhe")) }
        if !step.after.isEmpty { parts.append(String(localized: "nach \(step.after.count) Schritten")) }
        if !step.troubleshooting.isEmpty { parts.append(String(localized: "\(step.troubleshooting.count) Hinweise")) }
        return parts.joined(separator: " · ")
    }
}

struct StepEditorView: View {

    @Binding var step: CosmeticStep
    /// The steps before this one, which it may wait for.
    let earlierSteps: [CosmeticStep]
    let positions: [PositionChoice]

    @State private var tips: String = ""

    var body: some View {
        Form {
            Section {
                TextField("Was ist zu tun?", text: $step.text, axis: .vertical)
            }
            Section("Temperatur") {
                Picker("Temperatur", selection: direction) {
                    Text("keine").tag(0)
                    Text("erwärmen auf").tag(1)
                    Text("abkühlen auf").tag(2)
                }
                if let temperature = step.temperature {
                    Stepper(value: Binding(get: { temperature.celsius }, set: { step.temperature?.celsius = $0 }),
                            in: 20...95, step: 5) {
                        Text("\(CareFormat.number(temperature.celsius)) °C")
                    }
                }
            }
            Section {
                rangeRow("Warten (Minuten)", $step.waitMinutes, default: 2...3, step: 1, limit: 0...120)
                rangeRow("Ruhen lassen (Stunden)", $step.restHours, default: 2...4, step: 1, limit: 0...48)
            } header: {
                Text("Zeit")
            } footer: {
                Text("Warten: ein Timer im Rührmodus, z. B. Quellen lassen. Ruhen: eine Erinnerung, z. B. Durchhärten im Kühlschrank.")
            }
            if !positions.isEmpty {
                Section("Kommt in diesem Schritt dazu") {
                    ForEach(positions) { choice in
                        Toggle(choice.name, isOn: member(choice.id, of: $step.positionIDs))
                    }
                }
            }
            if !earlierSteps.isEmpty {
                Section {
                    ForEach(earlierSteps) { earlier in
                        Toggle(earlier.text.isEmpty ? String(localized: "Neuer Schritt") : earlier.text,
                               isOn: member(earlier.id, of: $step.after))
                    }
                } header: {
                    Text("Erst wenn fertig")
                } footer: {
                    Text("Ohne Auswahl folgt der Schritt dem vorigen. Wartet ein Schritt auf mehrere, laufen diese nebeneinander, z. B. Fettphase und Wasser erwärmen.")
                }
            }
            Section {
                TextField("Eine Zeile je Hinweis, z. B. zu dick: etwas Wasser", text: $tips, axis: .vertical)
                    .onChange(of: tips) { _, text in
                        step.troubleshooting = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                    }
            } header: {
                Text("Was tun, wenn …")
            }
        }
        .navigationTitle("Schritt")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { tips = step.troubleshooting.joined(separator: "\n") }
    }

    private var direction: Binding<Int> {
        Binding(get: {
            switch step.temperature?.direction {
            case .heatTo: return 1
            case .coolTo: return 2
            case nil: return 0
            }
        }, set: { value in
            switch value {
            case 1: step.temperature = .init(step.temperature?.celsius ?? 70, .heatTo)
            case 2: step.temperature = .init(step.temperature?.celsius ?? 30, .coolTo)
            default: step.temperature = nil
            }
        })
    }

    /// A toggle for a range, and two steppers for its ends once on.
    @ViewBuilder
    private func rangeRow(_ title: LocalizedStringKey, _ range: Binding<ClosedRange<Double>?>, default initial: ClosedRange<Double>,
                          step: Double, limit: ClosedRange<Double>) -> some View {
        Toggle(title, isOn: Binding(get: { range.wrappedValue != nil }, set: { range.wrappedValue = $0 ? initial : nil }))
        if let current = range.wrappedValue {
            Stepper(value: Binding(get: { current.lowerBound },
                                   set: { range.wrappedValue = min($0, current.upperBound)...current.upperBound }),
                    in: limit, step: step) {
                Text("von \(CareFormat.number(current.lowerBound))")
            }
            Stepper(value: Binding(get: { current.upperBound },
                                   set: { range.wrappedValue = current.lowerBound...max($0, current.lowerBound) }),
                    in: limit, step: step) {
                Text("bis \(CareFormat.number(current.upperBound))")
            }
        }
    }

    private func member(_ id: String, of list: Binding<[String]>) -> Binding<Bool> {
        Binding(get: { list.wrappedValue.contains(id) },
                set: { on in
                    if on { if !list.wrappedValue.contains(id) { list.wrappedValue.append(id) } }
                    else { list.wrappedValue.removeAll { $0 == id } }
                })
    }
}
