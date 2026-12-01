//
//  BakeModeChime.swift
//  BakePlannerCore
//
//  Which step the bake mode chimes for next. With the app open in the bake
//  mode, the reminder of a step that comes due is a banner whose sound goes
//  under at "stumm" or in a Focus — and the phone propped against the flour
//  tin is often on silent. The bake mode therefore sounds its own chime at
//  the start of each step it sees come due. Platform-neutral: the iPhone
//  plays the sound, the choice of step is tested here.
//

import Foundation

extension AppSettingsKeys {
    public static let bakeModeChime = "settings.bakeModeChime"
}

extension AppSettings {
    public static let defaultBakeModeChime = true

    public static var storedBakeModeChime: Bool {
        UserDefaults.standard.object(forKey: AppSettingsKeys.bakeModeChime) as? Bool ?? defaultBakeModeChime
    }
}

public enum BakeModeChime {

    /// The step to chime for next: the earliest among `steps` whose start
    /// lies after `now`, that has not chimed yet and that does not ring as
    /// an alarm anyway under `alarmScope` — an alarm rings through silent
    /// mode by itself, a second sound beside it would only be noise. Steps
    /// already due when the bake mode opens never chime: they are not news.
    /// Several steps starting together chime once: asked again after the
    /// chime, their start no longer lies ahead.
    public static func next(in steps: [ScheduledStepData], after now: Date,
                            alreadyChimed: Set<UUID>, alarmScope: AlarmStepScope) -> ScheduledStepData? {
        let ringing = Set(AlarmStepSelection.steps(for: alarmScope, in: steps, now: now).compactMap(\.id))
        return steps
            .filter { step in
                guard let id = step.id else { return false }
                return step.date > now && !alreadyChimed.contains(id) && !ringing.contains(id)
            }
            .min { $0.date < $1.date }
    }
}
