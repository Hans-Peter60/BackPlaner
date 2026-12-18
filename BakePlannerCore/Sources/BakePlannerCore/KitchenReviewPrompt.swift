//
//  KitchenReviewPrompt.swift
//  BakePlannerCore
//
//  When CookPlanner asks for a rating in the store: after a dish was
//  cooked and its record closed, never at the first dish, never after a
//  bad one, at most once per app version and not more than every 90 days.
//  The stores cap how often their sheet really shows; this keeps the app
//  from even trying at a bad moment.
//

import Foundation

public enum KitchenReviewPrompt {

    /// Records kept before the first question; one dish is too early to judge.
    public static let minimumRuns = 2
    /// Days between two questions.
    public static let minimumDaysBetween = 90
    /// A run rated below this is no moment to ask.
    public static let minimumRating = 4

    /// What was remembered about earlier questions.
    public struct History: Equatable, Sendable {
        public var lastAskedVersion: String?
        public var lastAskedAt: Date?

        public init(lastAskedVersion: String? = nil, lastAskedAt: Date? = nil) {
            self.lastAskedVersion = lastAskedVersion
            self.lastAskedAt = lastAskedAt
        }
    }

    /// Whether to ask now that `run` – just cooked, its record just closed –
    /// is kept among `keptRuns` records.
    public static func shouldAsk(after run: KitchenCookRun, keptRuns: Int, history: History,
                                 currentVersion: String, now: Date = .now) -> Bool {
        guard keptRuns >= minimumRuns else { return false }
        // Cooked to the end; an aborted run is rarely a happy one.
        guard run.isComplete else { return false }
        if let rating = run.rating, rating < minimumRating { return false }
        if history.lastAskedVersion == currentVersion { return false }
        if let last = history.lastAskedAt,
           now.timeIntervalSince(last) < TimeInterval(minimumDaysBetween) * 86_400 {
            return false
        }
        return true
    }
}
