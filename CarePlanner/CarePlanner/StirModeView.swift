//
//  StirModeView.swift
//  CarePlanner
//
//  Stirring a batch step by step, with the phone on the worktop: first
//  everything to have at hand, then page by page the steps that run side
//  by side (CosmeticStirPlan), each with its ingredients, "70 °C reached"
//  to tap, a timer for a short wait, a reminder for a long rest and its
//  tips; at the end the batch is made. The screen stays on meanwhile.
//

import BakePlannerCore
import SwiftUI
import UIKit

struct StirModeView: View {

    let recipe: CosmeticRecipe
    let selection: CosmeticSelection
    let factor: Double

    @Environment(CareLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss
    /// 0 = have at hand, 1…n = the stages, n + 1 = done.
    @State private var page = 0
    @State private var ready: Set<String> = []
    @State private var done: Set<String> = []
    /// When a step's timer runs out, by step id.
    @State private var timers: [String: Date] = [:]
    @State private var reminded: Set<String> = []
    @State private var made: CareLibrary.MadeBatch?

    private var composition: CosmeticComposition {
        CosmeticComposer.compose(recipe, selection, factor: factor, materials: library.materialsByID, recipes: library.recipesByID)
    }
    private var stages: [[CosmeticStep]] { CosmeticStirPlan.stages(of: recipe.steps) }
    private var lastPage: Int { stages.count + 1 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if page == 0 {
                        atHand
                    } else if page <= stages.count {
                        ForEach(stages[page - 1]) { stepCard($0) }
                        if stages[page - 1].count > 1 {
                            Text("Diese Schritte laufen nebeneinander.")
                                .font(Theme.bodyFont(14)).foregroundStyle(Theme.subtitle)
                        }
                    } else {
                        finish
                    }
                }
                .padding()
            }
            .warmBackground()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Beenden") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) { navigation }
        }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            for id in timers.keys { CareReminders.shared.cancel(id: "timer-\(id)") }
        }
    }

    private var title: String {
        if page == 0 { return String(localized: "Bereitstellen") }
        if page > stages.count { return String(localized: "Fertig") }
        return String(localized: "Schritt \(page) von \(stages.count)")
    }

    // MARK: Have at hand

    private var atHand: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(recipe.name).font(Theme.brandFont(24)).foregroundStyle(Theme.title)
            Text("\(CareFormat.number(factor)) × Rezept · \(CareFormat.grams(composition.totalGrams, estimated: composition.isEstimated))")
                .font(Theme.bodyFont(15)).foregroundStyle(Theme.subtitle)
            VStack(spacing: 0) {
                ForEach(composition.parts, id: \.position.id) { part in
                    Button {
                        toggle(part.position.id, in: &ready)
                    } label: {
                        partRow(part, checked: ready.contains(part.position.id))
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
            .cardStyle()
            Text("Gefäße und Löffel vorher abkochen oder mit Alkohol reinigen.")
                .font(Theme.bodyFont(14)).foregroundStyle(Theme.subtitle)
        }
    }

    private func partRow(_ part: CosmeticComposition.Part, checked: Bool) -> some View {
        HStack {
            Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(checked ? Theme.good : Theme.subtitle)
            Text(CareFormat.name(of: part.position.content, materials: library.materialsByID, recipes: library.recipesByID))
                .foregroundStyle(Theme.cardTitle)
            Spacer()
            VStack(alignment: .trailing) {
                Text(CareFormat.quantity(part.quantity)).monospacedDigit()
                if let grams = part.grams, part.quantity.unit != .gram {
                    Text(CareFormat.grams(grams.grams, estimated: grams.estimated)).font(.footnote).foregroundStyle(Theme.subtitle)
                }
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    // MARK: A step

    private func stepCard(_ step: CosmeticStep) -> some View {
        let finished = done.contains(step.id)
        return VStack(alignment: .leading, spacing: 12) {
            Text(step.text.isEmpty ? String(localized: "Neuer Schritt") : step.text)
                .font(Theme.bodyFont(20))
                .foregroundStyle(Theme.cardTitle)
            let parts = CosmeticStirPlan.parts(of: step, in: recipe, composition)
            if !parts.isEmpty {
                VStack(spacing: 0) {
                    ForEach(parts, id: \.position.id) { partRow($0, checked: finished) }
                }
            }
            if let wait = step.waitMinutes {
                timerRow(step, minutes: wait)
            }
            if let rest = step.restHours {
                restRow(step, hours: rest)
            }
            if step.id == recipe.steps.last?.id {
                let rest = CosmeticStirPlan.unassignedParts(of: recipe, composition)
                if !rest.isEmpty {
                    Text("Noch einrühren").font(.footnote.weight(.semibold)).foregroundStyle(Theme.subtitle)
                    VStack(spacing: 0) {
                        ForEach(rest, id: \.position.id) { partRow($0, checked: finished) }
                    }
                }
            }
            ForEach(step.troubleshooting, id: \.self) { tip in
                Label(tip, systemImage: "lightbulb").font(Theme.bodyFont(15)).foregroundStyle(Theme.subtitle)
            }
            Button {
                toggle(step.id, in: &done)
            } label: {
                Label(doneTitle(step, finished: finished),
                      systemImage: finished ? "checkmark.circle.fill" : (step.temperature == nil ? "circle" : "thermometer.medium"))
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(finished ? Theme.good : Theme.accentText)
            .controlSize(.large)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    /// "70 °C erreicht", "auf 30 °C abgekühlt" or "Erledigt".
    private func doneTitle(_ step: CosmeticStep, finished: Bool) -> String {
        if finished { return String(localized: "Erledigt") }
        guard let temperature = step.temperature else { return String(localized: "Erledigt") }
        let degrees = CareFormat.number(temperature.celsius)
        return temperature.direction == .heatTo ? String(localized: "\(degrees) °C erreicht")
                                                : String(localized: "Auf \(degrees) °C abgekühlt")
    }

    @ViewBuilder
    private func timerRow(_ step: CosmeticStep, minutes: ClosedRange<Double>) -> some View {
        if let end = timers[step.id] {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let left = max(0, end.timeIntervalSince(context.date))
                HStack {
                    Label(left > 0 ? Duration.seconds(left.rounded(.up)).formatted(.time(pattern: .minuteSecond))
                                   : String(localized: "Zeit ist um"),
                          systemImage: left > 0 ? "timer" : "bell.fill")
                        .font(Theme.bodyFont(22).monospacedDigit())
                        .foregroundStyle(left > 0 ? Theme.accentText : Theme.warning)
                    Spacer()
                    Button("Stopp") {
                        timers[step.id] = nil
                        CareReminders.shared.cancel(id: "timer-\(step.id)")
                    }
                    .buttonStyle(.bordered)
                }
            }
        } else {
            Button {
                let end = Date.now.addingTimeInterval(minutes.upperBound * 60)
                timers[step.id] = end
                CareReminders.shared.schedule(id: "timer-\(step.id)", at: end, title: recipe.name,
                                              body: String(localized: "Zeit ist um: \(step.text)"))
            } label: {
                Label("Timer \(CareFormat.range(minutes)) Min.", systemImage: "timer")
            }
            .buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    private func restRow(_ step: CosmeticStep, hours: ClosedRange<Double>) -> some View {
        if reminded.contains(step.id) {
            Label("Erinnerung in \(CareFormat.number(hours.upperBound)) Stunden", systemImage: "bell")
                .foregroundStyle(Theme.good)
        } else {
            Button {
                reminded.insert(step.id)
                CareReminders.shared.schedule(id: "rest-\(step.id)", at: .now.addingTimeInterval(hours.upperBound * 3600),
                                              title: recipe.name, body: String(localized: "Fertig: \(step.text)"))
            } label: {
                Label("In \(CareFormat.range(hours)) Stunden erinnern", systemImage: "bell")
            }
            .buttonStyle(.bordered)
        }
    }

    // MARK: Finish

    @ViewBuilder
    private var finish: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(recipe.name).font(Theme.brandFont(24)).foregroundStyle(Theme.title)
            if let made {
                Label("Charge hergestellt", systemImage: "checkmark.seal.fill")
                    .font(Theme.bodyFont(20)).foregroundStyle(Theme.good)
                BestBeforeLabel(batch: made.batch)
                ForEach(made.missingMaterials.sorted { $0.key < $1.key }, id: \.key) { id, grams in
                    Text("Im Vorrat fehlten \(CareFormat.grams(grams, estimated: true)) \(library.materialsByID[id]?.name ?? id).")
                        .foregroundStyle(Theme.warning)
                }
                Button { dismiss() } label: {
                    Text("Schließen").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            } else {
                if let target = recipe.targetPH ?? recipe.productType.targetPH {
                    Label("pH-Wert prüfen: \(CareFormat.number(target.lowerBound))–\(CareFormat.number(target.upperBound))",
                          systemImage: "gauge.with.dots.needle.50percent")
                }
                Text("Abfüllen, beschriften und die Charge festhalten. Rohstoffe und Fettphase werden dabei aus dem Vorrat abgebucht.")
                    .foregroundStyle(Theme.subtitle)
                Button {
                    made = library.makeBatch(recipe, selection, factor: factor)
                } label: {
                    Label("Charge herstellen", systemImage: "checkmark.seal").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: Navigation

    private var navigation: some View {
        HStack {
            Button {
                page -= 1
            } label: {
                Label("Zurück", systemImage: "chevron.left")
            }
            // Once the batch is made, going back would only invite a second one.
            .disabled(page == 0 || made != nil)
            Spacer()
            if page < lastPage {
                Button {
                    page += 1
                } label: {
                    Label(page == 0 ? String(localized: "Los geht’s") : String(localized: "Weiter"), systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(.bar)
    }

    private func toggle(_ id: String, in set: inout Set<String>) {
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
    }
}
