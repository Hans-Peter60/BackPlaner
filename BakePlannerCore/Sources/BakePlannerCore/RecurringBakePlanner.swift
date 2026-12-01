//
//  RecurringBakePlanner.swift
//  BakePlannerCore
//
//  Queues the next occurrence of a recipe that refreshes on a fixed rhythm
//  (a sourdough starter, say every 5 days) without anyone having to plan it
//  by hand each time. There is no background-task infrastructure in this
//  app, so the pass runs opportunistically whenever the app comes to the
//  foreground — the same moment PlanSnapshotPublisher already catches a
//  plan that moved on while the app was away.
//

import Foundation

public enum RecurringBakePlanner {

    /// Minutes a plan of the recipe takes, as `BakePlan.totalMinutes`
    /// measures it: the stored preparation time, never less than the end of
    /// the last step. The bake history records only when a plan finished;
    /// this is what turns that finish back into the plan's start.
    public static func planDuration(prepTime: Int, stepEnds: [Int]) -> Int {
        max(prepTime, stepEnds.max() ?? 0)
    }

    public static func planDuration(of recipe: RecipeExportData) -> Int {
        planDuration(prepTime: recipe.prepTime,
                     stepEnds: recipe.instructions.map { $0.startTime + $0.duration })
    }

    public static func planDuration(of recipe: RecipeFB) -> Int {
        planDuration(prepTime: recipe.prepTime,
                     stepEnds: recipe.instructions.map { ($0.startTime ?? 0) + $0.duration })
    }

    /// The next start on the rhythm `lastStart + k·intervalDays` (`k` ≥ 1)
    /// that lies after `now`, where `lastStart` is the last plan's finish
    /// less its `duration`. The rhythm hangs on the start, so the first
    /// step — the feeding of a starter, the first mixing of a bread — comes
    /// round at the same time of day every time, whatever the recipe's
    /// length; stepping by calendar days keeps that time of day across a
    /// daylight-saving change. Stepping by whole multiples of the interval
    /// — rather than by `intervalDays` from `now` — keeps the cadence
    /// anchored to the original rhythm instead of resetting it to
    /// "whenever the app was next opened", and keeps a long-unopened app
    /// from piling up a backlog of missed cycles: it always lands on
    /// exactly one, the next due one.
    public static func nextStartDate(lastFinish: Date, duration: Int, intervalDays: Int,
                              now: Date, calendar: Calendar = .current) -> Date? {
        guard intervalDays > 0,
              let lastStart = calendar.date(byAdding: .minute, value: -duration, to: lastFinish) else { return nil }

        var k = 1
        while k < 1000 {
            guard let start = calendar.date(byAdding: .day, value: intervalDays * k, to: lastStart) else {
                return nil
            }
            if start > now { return start }
            k += 1
        }
        return nil
    }

    /// The finish of the occurrence `nextStartDate` finds: its start plus
    /// the plan's `duration`.
    public static func nextFinishDate(lastFinish: Date, duration: Int, intervalDays: Int,
                               now: Date, calendar: Calendar = .current) -> Date? {
        nextStartDate(lastFinish: lastFinish, duration: duration, intervalDays: intervalDays,
                      now: now, calendar: calendar)
            .flatMap { calendar.date(byAdding: .minute, value: duration, to: $0) }
    }

    /// When the rhythm next comes round, as the recipe views show it: the
    /// start of the slot the automatic pass will queue, found the same way
    /// it finds it, so the two never disagree. `nil` without a rhythm or
    /// without a bake to measure it from.
    ///
    /// A plan still pending whose start lies ahead is that occurrence: the
    /// automatic pass queues it as soon as the rhythm is due and holds it
    /// out of the scheduled steps until `visibilityLeadTime` before it
    /// starts, so skipping it showed a starter fed every 14 days as next
    /// due a whole cycle late. Once that plan has started, the rhythm
    /// continues after it — a starter fed today at 05:20 reads tomorrow,
    /// not "Heute 05:20".
    ///
    /// The finish a rhythm is measured from. A bake: its last bake-history
    /// entry. A starter, which is fed rather than baked: the start of its
    /// last feeding plus the plan's `duration` — or a bake-history entry an
    /// older version wrote for it, when that is later, so a running rhythm
    /// does not jump.
    public static func rhythmFinish(lastBakeFinish: Date?, lastFeedingStart: Date?, duration: Int,
                                    calendar: Calendar = .current) -> Date? {
        let feedingFinish = lastFeedingStart.flatMap { calendar.date(byAdding: .minute, value: duration, to: $0) }
        switch (lastBakeFinish, feedingFinish) {
        case let (bake?, feeding?): return max(bake, feeding)
        case let (bake?, nil):      return bake
        case let (nil, feeding?):   return feeding
        case (nil, nil):            return nil
        }
    }

    public static func nextStart(lastFinish: Date?, duration: Int, intervalDays: Int,
                          now: Date, calendar: Calendar = .current) -> Date? {
        guard let lastFinish, intervalDays > 0 else { return nil }
        if let lastStart = calendar.date(byAdding: .minute, value: -duration, to: lastFinish),
           lastStart > now {
            return lastStart
        }
        return nextStartDate(lastFinish: lastFinish, duration: duration, intervalDays: intervalDays,
                             now: max(now, lastFinish), calendar: calendar)
    }

    /// How long before an automatically-queued occurrence becomes visible in
    /// the scheduled-steps views. Queuing it immediately once the rhythm is
    /// due would otherwise put it in front of the user for the recipe's full
    /// interval — a sourdough starter refreshed every 5 days would sit there
    /// for 5 days — and a reminder seen that long before it matters turns
    /// into background noise that gets overlooked.
    public static let visibilityLeadTime: TimeInterval = 2 * 24 * 60 * 60

    /// Whether a scheduled step should already be shown. Steps the user
    /// planned by hand are always visible; only the ones queued ahead of time
    /// by the automatic pass are held back until `visibilityLeadTime` before
    /// they are due.
    public static func isVisible(date: Date, isAutomaticRecurrence: Bool, at now: Date) -> Bool {
        !isAutomaticRecurrence || date <= now.addingTimeInterval(visibilityLeadTime)
    }
}
