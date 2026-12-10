//
//  BakeModeView.swift
//  BackPlaner
//
//  The kitchen view of a running plan: one step at a time in large type, the
//  component's ingredients where a step mixes one, big buttons for back,
//  next and done, the step read aloud on request, and a screen that stays
//  on. Made for floury hands and a phone propped against the flour tin.
//

import BakePlannerCore
import SwiftUI
import CoreData
import AVFoundation

struct BakeModeView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.managedObjectContext) private var managedObjectContext
    // Three buttons side by side need their titles on one line each; at the
    // accessibility text sizes they stack instead.
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @EnvironmentObject var model: RecipeModel

    @FetchRequest(sortDescriptors: [NSSortDescriptor(key: "name", ascending: true)])
    private var recipes: FetchedResults<Recipe>

    private var stepsRequest: FetchRequest<NextStep>
    /// Automatically-queued steps more than
    /// `RecurringBakePlanner.visibilityLeadTime` away are left out, so
    /// paging through the plan can't land on one held back everywhere else.
    private var steps: [NextStep] { stepsRequest.wrappedValue.filter { $0.isVisible() } }

    /// The step on display. Nil until the first appearance picks the one
    /// that matters now; afterwards the user's own choice.
    @State private var currentID: NSManagedObjectID?
    @State private var speaker = StepSpeaker()
    @State private var doneHaptic = false
    /// The hands-free mode: listens for "weiter", "zurück", "erledigt",
    /// "vorlesen" and answers by voice. A Pro feature.
    @State private var voice = BakeVoiceListener()
    @Environment(\.scenePhase) private var scenePhase

    /// The chime when a step comes due while the view is up (BakeModeChime).
    @AppStorage(AppSettingsKeys.bakeModeChime) private var chimeEnabled = AppSettings.defaultBakeModeChime
    @AppStorage(AppSettingsKeys.alarmSteps) private var alarmScope = AppSettings.defaultAlarmScope.rawValue
    @State private var chime = BakeModeChimePlayer()
    @State private var chimed: Set<UUID> = []
    @State private var chimeHaptic = false

    /// Narrowed to one plan when the list was filtered; otherwise every
    /// planned step.
    init(planFilter: PlanKey?) {
        stepsRequest = FetchRequest(
            entity: NextStep.entity(),
            sortDescriptors: [NSSortDescriptor(key: "date", ascending: true)],
            predicate: planFilter?.predicate
        )
    }

    // MARK: Which step

    private var currentIndex: Int? {
        guard let currentID else { return nil }
        return steps.firstIndex { $0.objectID == currentID }
    }

    /// The step the view opens on: the one due within the last hour, else
    /// the next one ahead, else the last of the plan — the same rule as the
    /// main-menu card and the widget.
    private func initialStep(at now: Date) -> NextStep? {
        CurrentStepRule.currentStep(in: steps, at: now, date: \.date)?.step ?? steps.last
    }

    private func show(_ step: NextStep?) {
        speaker.stop()
        currentID = step?.objectID
        // Hands-free, every step one arrives at is read out: the baker is
        // not looking at the screen.
        if voice.isActive, let step {
            speaker.speak(Self.spokenText(for: step, component: component(for: step)))
        }
    }

    // MARK: Chime

    /// The step the chime waits for, or nil. A step that rings as an alarm
    /// is left to the alarm — but only where alarms may ring at all.
    private var nextChimeStep: ScheduledStepData? {
        guard chimeEnabled else { return nil }
        let scope = BakeAlarmManager.shared.isAuthorized
            ? AlarmStepScope(rawValue: alarmScope) ?? .off
            : .off
        return BakeModeChime.next(in: steps.map { ScheduledStepData($0) }, after: Date(),
                                  alreadyChimed: chimed, alarmScope: scope)
    }

    /// What the waiting task hangs on: a new step to wait for, a moved
    /// one, or the app leaving the foreground starts it afresh.
    private struct ChimeWait: Equatable {
        var id: UUID?
        var date: Date?
        var isActive: Bool
    }

    private func waitForChime() async {
        guard scenePhase == .active, let next = nextChimeStep, let id = next.id else { return }
        let delay = next.date.timeIntervalSinceNow
        if delay > 0 {
            try? await Task.sleep(for: .seconds(delay))
        }
        guard !Task.isCancelled else { return }
        chimed.insert(id)
        chime.play(managesAudioSession: speaker.managesAudioSession)
        chimeHaptic.toggle()
        // Hands-free, the baker is not looking: the step that came due is
        // read out after the chime.
        if voice.isActive, let step = steps.first(where: { $0.id == id }) {
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { return }
            speaker.speak(Self.spokenText(for: step, component: component(for: step)))
        }
    }

    // MARK: Body

    var body: some View {
        NavigationStack {
            Group {
                if let index = currentIndex, steps.indices.contains(index) {
                    stepView(steps[index], index: index)
                } else {
                    ContentUnavailableView(
                        "Keine geplanten Schritte",
                        systemImage: "calendar",
                        description: Text("Setze Erinnerungen in der Backanleitung eines Rezepts.")
                    )
                }
            }
            .warmBackground()
            .navigationTitle("Backmodus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    ProGate(.handsFree) {
                        Button {
                            toggleHandsFree()
                        } label: {
                            Image(systemName: voice.isActive ? "mic.fill" : "mic")
                        }
                        .tint(voice.isActive ? Theme.accentText : nil)
                        .accessibilityLabel(voice.isActive ? "Freihändig beenden" : "Freihändig starten")
                        .accessibilityIdentifier("bakeMode.handsFree")
                    } label: {
                        Image(systemName: "mic")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Schließen") { dismiss() }
                        .accessibilityIdentifier("bakeMode.close")
                }
            }
        }
        // The microphone is dropped while the app talks, and a moment after,
        // so the room's echo of its own voice is not taken for a command.
        .onChange(of: speaker.isSpeaking) { _, speaking in
            if speaking {
                voice.isMuted = true
            } else {
                Task {
                    try? await Task.sleep(for: .milliseconds(400))
                    if !speaker.isSpeaking { voice.isMuted = false }
                }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active, voice.isActive {
                stopHandsFree()
            }
        }
        .task(id: ChimeWait(id: nextChimeStep?.id, date: nextChimeStep?.date, isActive: scenePhase == .active)) {
            await waitForChime()
        }
        .sensoryFeedback(.warning, trigger: chimeHaptic)
        .onAppear {
            // Baking takes longer than the auto-lock; the screen stays on
            // for as long as this view is up.
            UIApplication.shared.isIdleTimerDisabled = true
            if currentID == nil {
                currentID = initialStep(at: Date())?.objectID
            }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            chime.stop()
            speaker.stop()
            stopHandsFree()
        }
        // A step removed elsewhere — marked done from a reminder, say —
        // must not leave the view pointing at nothing.
        .onChange(of: steps.count) { _, _ in
            if currentIndex == nil {
                currentID = initialStep(at: Date())?.objectID
            }
        }
        .sensoryFeedback(.success, trigger: doneHaptic)
    }

    // MARK: One step

    private func stepView(_ step: NextStep, index: Int) -> some View {
        let component = component(for: step)

        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                header(for: step, index: index)

                if voice.isActive {
                    voiceStatus
                }

                Text(step.instruction)
                    .font(Theme.brandFont(26))
                    .foregroundColor(Theme.cardTitle)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)

                // The chosen oven's dial setting for a step that names a
                // temperature, when the oven runs hot or cold or bakes with
                // the fan; a generated oven step carries it in its text.
                if let dialNote = dialNote(for: step) {
                    Label(dialNote, systemImage: "dial.medium")
                        .font(Theme.bodyFont(17))
                        .foregroundColor(Theme.subtitle)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let component {
                    ingredientsCard(component, scale: step.effectiveServingScale)
                }
            }
            .padding()
        }
        // A bar, not a sibling below the scroll view: the step text and the
        // ingredients scroll underneath the Liquid Glass controls, which is
        // what makes the glass read as glass. The bar also extends the
        // scroll edge effect, so long content fades out under it.
        .safeAreaBar(edge: .bottom) {
            controls(for: step, index: index, component: component)
        }
    }

    /// "Am Regler 240 °C · Miele", or nil: the oven the plan was made for,
    /// else the settings' oven.
    private func dialNote(for step: NextStep) -> String? {
        guard let oven = OvenProfiles.stored(id: step.ovenProfileID) ?? OvenProfiles.selected,
              let note = oven.dialNote(forInstruction: step.instruction,
                                       languageCode: AppSettings.locale.identifier,
                                       convection: step.usesConvection) else { return nil }
        let sentence = note.prefix(1).uppercased() + note.dropFirst()
        return oven.name.isEmpty ? sentence : "\(sentence) · \(oven.name)"
    }

    private func header(for step: NextStep, index: Int) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let isDue = step.date <= context.date

            VStack(alignment: .leading, spacing: 8) {
                // Two lines rather than one row: a recipe name like
                // "Sauerteigbrot mit Kartoffeln und Saaten" does not fit
                // beside the step counter.
                VStack(alignment: .leading, spacing: 2) {
                    Text(step.recipeName)
                        .font(Theme.brandFont(15))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Schritt \(index + 1) von \(steps.count)")
                        .font(Theme.bodyFont(15))
                }
                .foregroundColor(Theme.subtitle)

                // Capsule and distance side by side, until the accessibility
                // sizes: there the row squeezed the capsule into two narrow
                // columns ("He / ute", "06: / 32"), so the two stack and the
                // capsule keeps its natural width.
                let timeRowLayout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                    : AnyLayout(HStackLayout(spacing: 10))

                timeRowLayout {
                    HStack(spacing: 4) {
                        Image(systemName: isDue ? "bell.fill" : "clock.fill")
                        StepTiming.dayLabel(for: step.date, now: context.date)
                        Text(step.date, format: .dateTime.hour().minute())
                    }
                    .fixedSize()
                    .font(Theme.brandFont(17))
                    .foregroundColor(Theme.accentText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    // Untinted glass: a tint strong enough to show would
                    // need white text, and white fails on the light orange
                    // accent of dark mode. The accent text on frosted glass
                    // over the warm background reads like it did on the
                    // old 12 % tint.
                    .glassEffect(.regular, in: Capsule())

                    Group {
                        if isDue {
                            Text("seit \(StepTiming.distanceText(from: context.date, to: step.date))")
                        } else {
                            Text("in \(StepTiming.distanceText(from: context.date, to: step.date))")
                        }
                    }
                    .font(Theme.bodyFont(17))
                    .foregroundColor(Theme.subtitle)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                }
            }
        }
    }

    private func ingredientsCard(_ component: ComponentColumn, scale: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Zutaten für „\(component.name)“")
                .font(Theme.brandFont(17))
                .foregroundColor(Theme.title)

            ForEach(Array(component.ingredients.enumerated()), id: \.offset) { _, ingredient in
                Text(Self.ingredientLine(ingredient, scale: scale))
                    .font(Theme.bodyFont(20))
                    .foregroundColor(Theme.cardTitle)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func controls(for step: NextStep, index: Int, component: ComponentColumn?) -> some View {
        let rowLayout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

        // One container for all four buttons: the glass shapes are rendered
        // together, and when they come close they blend into one another.
        // No material behind the bar any more — glass on a material would
        // be glass on glass, and the content is meant to show through.
        return GlassEffectContainer(spacing: 12) {
            VStack(spacing: 12) {
                rowLayout {
                    bigButton(systemImage: "chevron.left", title: "Zurück", enabled: index > 0) {
                        show(steps[index - 1])
                    }
                    .accessibilityLabel("Vorheriger Schritt")

                    bigButton(systemImage: speaker.isSpeaking ? "stop.fill" : "speaker.wave.2.fill",
                              title: speaker.isSpeaking ? "Stopp" : "Vorlesen",
                              enabled: true) {
                        if speaker.isSpeaking {
                            speaker.stop()
                        } else {
                            speaker.speak(Self.spokenText(for: step, component: component))
                        }
                    }
                    .accessibilityLabel(speaker.isSpeaking ? "Vorlesen beenden" : "Schritt vorlesen")

                    bigButton(systemImage: "chevron.right", title: "Weiter", enabled: index + 1 < steps.count) {
                        show(steps[index + 1])
                    }
                    .accessibilityLabel("Nächster Schritt")
                }

                Button {
                    markDone(step, at: index)
                } label: {
                    // Not a `Label`: inside the prominent button its title kept
                    // to one line and the French "Marquer comme terminé" ended
                    // as "Marquer com…" at the accessibility sizes. A plain
                    // stack lets the title wrap.
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                        Text("Erledigt")
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .lineLimit(nil)
                    .font(Theme.brandFont(18))
                    .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.glassProminent)
                .tint(Theme.accentTop)
                // The checkmark symbol would make VoiceOver add "selected".
                .accessibilityRemoveTraits(.isSelected)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private func bigButton(systemImage: String, title: LocalizedStringKey, enabled: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.title3.weight(.semibold))
                Text(title)
                    .font(Theme.bodyFont(13))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.glass)
        .tint(Theme.accentText)
        .disabled(!enabled)
    }

    // MARK: Hands-free

    /// What the hands-free mode is doing, under the header.
    @ViewBuilder
    private var voiceStatus: some View {
        VStack(alignment: .leading, spacing: 6) {
            switch voice.state {
            case .off:
                EmptyView()
            case .preparing:
                Label("Spracherkennung wird vorbereitet …", systemImage: "waveform")
            case .listening:
                let words = BakeVoiceCommands.hintWords(languageCode: AppSettings.locale.identifier)
                Label(String(format: String(localized: "Sage „%@“, „%@“, „%@“ oder „%@“."),
                             words[0], words[1], words[2], words[3]),
                      systemImage: "waveform")
                if let heard = voice.lastHeard {
                    Text("Gehört: „\(commandWord(heard))“")
                        .foregroundColor(Theme.accentText)
                }
            case .microphoneDenied:
                Label("Ohne Mikrofon kann der Backmodus nicht zuhören. Erlaube den Zugriff in den Einstellungen.", systemImage: "mic.slash")
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    Link("Einstellungen öffnen", destination: url)
                        .foregroundColor(Theme.accentText)
                }
            case .unavailable:
                Label("Die Spracherkennung ist für diese Sprache auf diesem Gerät nicht verfügbar.", systemImage: "mic.slash")
            case .failed(let message):
                Label("Spracherkennung fehlgeschlagen: \(message)", systemImage: "exclamationmark.triangle")
            }
        }
        .font(Theme.bodyFont(15))
        .foregroundColor(Theme.subtitle)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// The word on screen for a command that was heard.
    private func commandWord(_ command: BakeVoiceCommand) -> String {
        let words = BakeVoiceCommands.hintWords(languageCode: AppSettings.locale.identifier)
        switch command {
        case .next: return words[0]
        case .previous: return words[1]
        case .done: return words[2]
        case .read: return words[3]
        case .ingredients: return spoken("Zutaten")
        case .timing: return spoken("Wie lange")
        case .stop: return spoken("Stopp")
        }
    }

    private func toggleHandsFree() {
        if voice.isActive {
            stopHandsFree()
        } else {
            speaker.managesAudioSession = false
            voice.onCommand = { command in handle(command) }
            Task {
                await voice.start(languageCode: AppSettings.locale.identifier)
                if voice.state == .listening {
                    let words = BakeVoiceCommands.hintWords(languageCode: AppSettings.locale.identifier)
                    speaker.speak(String(format: spoken("Freihändiger Backmodus. Sage %@, %@, %@ oder %@."),
                                         words[0], words[1], words[2], words[3]))
                }
            }
        }
    }

    private func stopHandsFree() {
        guard voice.isActive else { return }
        speaker.stop()
        voice.stop()
        speaker.managesAudioSession = true
    }

    /// Carries out a spoken command on the step on display.
    private func handle(_ command: BakeVoiceCommand) {
        guard let index = currentIndex, steps.indices.contains(index) else { return }
        let step = steps[index]
        switch command {
        case .next:
            if index + 1 < steps.count {
                show(steps[index + 1])
            } else {
                speaker.speak(spoken("Das war der letzte Schritt."))
            }
        case .previous:
            if index > 0 {
                show(steps[index - 1])
            } else {
                speaker.speak(spoken("Das ist der erste Schritt."))
            }
        case .done:
            // The successor is picked before the step goes, as the fetched
            // list only catches up afterwards.
            let successor = index + 1 < steps.count ? steps[index + 1] : nil
            markDone(step, at: index)
            var text = spoken("Erledigt.")
            if let successor {
                text += " " + Self.spokenText(for: successor, component: component(for: successor))
            } else {
                text += " " + spoken("Das war der letzte Schritt.")
            }
            speaker.speak(text)
        case .read:
            speaker.speak(Self.spokenText(for: step, component: component(for: step)))
        case .ingredients:
            if let component = component(for: step), !component.ingredients.isEmpty {
                speaker.speak(Self.spokenIngredients(for: step, component: component))
            } else {
                speaker.speak(spoken("Dieser Schritt hat keine Zutaten."))
            }
        case .timing:
            let now = Date()
            let distance = StepTiming.distanceText(from: now, to: step.date)
            speaker.speak(step.date > now
                          ? String(format: spoken("Fällig in %@."), distance)
                          : String(format: spoken("Seit %@ fällig."), distance))
        case .stop:
            speaker.stop()
        }
    }

    /// A sentence the app says, in the app's language.
    private func spoken(_ key: String.LocalizationValue) -> String {
        String(localized: key, bundle: AppSettings.localizationBundle, locale: AppSettings.locale)
    }

    // MARK: Actions

    /// Removes the step and its reminder, then moves on to the step that
    /// follows it — or back to the one before, at the end of the plan.
    private func markDone(_ step: NextStep, at index: Int) {
        speaker.stop()

        let successor: NextStep? = index + 1 < steps.count
            ? steps[index + 1]
            : (index > 0 ? steps[index - 1] : nil)

        NotificationActions.cancelPendingNotification(for: step)
        managedObjectContext.delete(step)
        do {
            try managedObjectContext.save()
            doneHaptic.toggle()
            // A plan whose end has come books its pantry amounts.
            PantryLedgerService.reconcile(in: managedObjectContext)
        } catch {
            managedObjectContext.rollback()
            AppLog.persistence.error("Could not mark step done in bake mode")
            return
        }

        currentID = successor?.objectID
    }

    // MARK: Helpers

    private func component(for step: NextStep) -> ComponentColumn? {
        let recipeFB = model.recipesFB.first { $0.name == step.recipeName }
        let recipe = step.ownRecipe(among: recipes)
        switch PlannedStepSource.source(
            ofStep: step.step, instruction: step.instruction,
            publicSteps: recipeFB?.instructions.map { PlannedStepSource.Step(step: $0.step, instruction: $0.instruction) },
            ownSteps: recipe?.instructionsArray.map { PlannedStepSource.Step(step: $0.step, instruction: $0.instruction) }
        ) {
        case .publicRecipe:
            return recipeFB.flatMap { ScheduledStepComponent.column(for: $0, step: step.step, instructionText: step.instruction) }
        case .ownRecipe:
            return recipe.flatMap { ScheduledStepComponent.column(for: $0, step: step.step, instructionText: step.instruction) }
        case nil:
            return nil
        }
    }

    /// One ingredient at the scale the plan was made at — the amount that
    /// is actually weighed out, as in the reminder.
    private static func ingredientLine(_ ingredient: TotalIngredientData, scale: Double) -> String {
        "• " + Rational.portionWithGrams(unit: ingredient.unit, name: ingredient.name,
                                   weight: ingredient.weight,
                                   num: ingredient.numerator,
                                   denom: ingredient.denominator,
                                   scale: scale)
            + ingredient.name
    }

    /// What the speaker says: the step, then the ingredients if there are
    /// any, as sentences rather than bullet points.
    private static func spokenText(for step: NextStep, component: ComponentColumn?) -> String {
        var parts = [step.instruction.replacingOccurrences(of: "\n", with: ". ")]
        if let component, !component.ingredients.isEmpty {
            parts.append(spokenIngredients(for: step, component: component))
        }
        return parts.joined(separator: " ")
    }

    /// The ingredients alone: "Zutaten für „Hauptteig“: 500 Gramm Mehl. …"
    private static func spokenIngredients(for step: NextStep, component: ComponentColumn) -> String {
        let heading = String(
            format: String(localized: "Zutaten für „%@“:", bundle: AppSettings.localizationBundle, locale: AppSettings.locale),
            component.name
        )
        let lines = component.ingredients.map { ingredient in
            // Spelled out: "TL" or "tsp" read aloud is just letters.
            Rational.getPortion(unit: ingredient.unit,
                                weight: ingredient.weight,
                                num: ingredient.numerator,
                                denom: ingredient.denominator,
                                scale: step.effectiveServingScale,
                                unitStyle: .name)
                + ingredient.name
        }
        return heading + " " + lines.joined(separator: ". ")
    }
}

// MARK: - Timing text

/// Shared wording for "when" a step is, used by the main-menu card and the
/// bake mode.
enum StepTiming {

    /// "17 Min.", "2 Std., 15 Min." or "1 Tag, 3 Std." — never seconds.
    static func distanceText(from now: Date, to date: Date) -> String {
        let seconds = max(60, abs(date.timeIntervalSince(now)).rounded(.up))
        // The in-app language, not the device's: `formatted` does not see the
        // locale SwiftUI carries in its environment.
        return Duration.seconds(seconds).formatted(
            .units(allowed: [.days, .hours, .minutes],
                   width: .abbreviated,
                   maximumUnitCount: 2)
            .locale(AppSettings.locale)
        )
    }

    /// "Heute", "Morgen", or the short date for anything further away.
    static func dayLabel(for date: Date, now: Date) -> Text {
        let calendar = Calendar.current
        if calendar.isDate(date, inSameDayAs: now) {
            return Text("Heute")
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now),
           calendar.isDate(date, inSameDayAs: tomorrow) {
            return Text("Morgen")
        }
        return Text(date, format: .dateTime.day().month())
    }
}

// MARK: - Speech

/// Reads a step aloud in the app's language. Plays through the speaker even
/// with the ring switch muted, since the point is to be heard across the
/// kitchen, and ducks other audio while it talks.
///
/// Main-actor isolated: the view drives it, and AVSpeechSynthesizerDelegate is
/// Sendable, which a plain class with mutable state cannot be. The delegate
/// callbacks arrive on the synthesizer's own queue and hop over.
@MainActor
@Observable
final class StepSpeaker: NSObject, AVSpeechSynthesizerDelegate {

    private let synthesizer = AVSpeechSynthesizer()
    private(set) var isSpeaking = false
    /// False while the hands-free mode holds the audio session for the
    /// microphone: then the speaker neither reconfigures nor releases it.
    var managesAudioSession = true

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String) {
        stop()

        if managesAudioSession {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try? session.setActive(true)
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: Self.voiceLanguage)
        synthesizer.speak(utterance)
        isSpeaking = true
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    /// The BCP 47 tag of the in-app language; falls back to German, the
    /// app's source language, for anything else.
    private static var voiceLanguage: String {
        switch AppSettings.locale.language.languageCode?.identifier {
        case "en": return "en-US"
        case "fr": return "fr-FR"
        default:   return "de-DE"
        }
    }

    private func finished() {
        isSpeaking = false
        if managesAudioSession {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.finished() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.finished() }
    }
}
