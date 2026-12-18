//
//  ReminderReliability.swift
//  BakePlannerCore
//
//  Whether Android will deliver a plan's reminders on time, and so which
//  hint the timeline shows. Without "Alarme & Erinnerungen" (off by default
//  from Android 14 on) Android may hold a reminder back – on Samsung phones
//  for hours, as a tester saw on 18 Dec 2026 (20:00 came at 22:43). With
//  the app's battery use restricted, the alarms go off only once the app
//  is opened again. On the iPhone everything is always on time.
//

import Foundation

public enum ReminderReliability: Equatable, Sendable {
    /// Exact alarms are allowed and the app may run in the background.
    case onTime
    /// No exact alarms: Android decides when, possibly hours late.
    case mayBeLate
    /// The app's battery use is restricted: nothing comes until it is opened.
    case heldBack

    /// The worse problem wins: a restricted app gets no alarm at all, exact
    /// or not.
    public static func of(exactAllowed: Bool, backgroundRestricted: Bool) -> ReminderReliability {
        if backgroundRestricted { return .heldBack }
        return exactAllowed ? .onTime : .mayBeLate
    }

    /// Whether the timeline shows a hint: only when something is wrong and
    /// a reminder is still to come – without one it would only nag.
    public func showsHint(hasUpcomingReminders: Bool) -> Bool {
        self != .onTime && hasUpcomingReminders
    }
}
