//
//  KitchenReviewPromptTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("When CookPlanner asks for a store rating")
struct KitchenReviewPromptTests {

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func run(done: Int = 3, of total: Int = 3, rating: Int? = nil) -> KitchenCookRun {
        let steps = (0..<done).map { index in
            KitchenCookRun.Step(taskID: "t\(index)", name: "Schritt \(index)", component: "", plannedMinutes: 5,
                                plannedStart: index * 5, startedSecond: index * 300, doneSecond: index * 300 + 290,
                                tickedByCook: true)
        }
        var run = KitchenCookRun(dishID: "d", dishName: "Gulasch", startedAt: now, totalSeconds: 900,
                                 plannedMinutes: 15, steps: steps, totalSteps: total)
        run.rating = rating
        return run
    }

    @Test("Not after the very first dish, but after the second")
    func notAtTheFirstDish() {
        #expect(!KitchenReviewPrompt.shouldAsk(after: run(), keptRuns: 1, history: .init(), currentVersion: "1.1", now: now))
        #expect(KitchenReviewPrompt.shouldAsk(after: run(), keptRuns: 2, history: .init(), currentVersion: "1.1", now: now))
    }

    @Test("Not after cooking was ended early or the dish was rated badly")
    func notAfterABadRun() {
        #expect(!KitchenReviewPrompt.shouldAsk(after: run(done: 2, of: 3), keptRuns: 5, history: .init(),
                                               currentVersion: "1.1", now: now))
        #expect(!KitchenReviewPrompt.shouldAsk(after: run(rating: 3), keptRuns: 5, history: .init(),
                                               currentVersion: "1.1", now: now))
        #expect(KitchenReviewPrompt.shouldAsk(after: run(rating: 4), keptRuns: 5, history: .init(),
                                              currentVersion: "1.1", now: now))
    }

    @Test("Once per version, and not again within 90 days")
    func notTooOften() {
        let askedRecently = KitchenReviewPrompt.History(lastAskedVersion: "1.0", lastAskedAt: now.addingTimeInterval(-30 * 86_400))
        let askedLongAgo = KitchenReviewPrompt.History(lastAskedVersion: "1.0", lastAskedAt: now.addingTimeInterval(-91 * 86_400))
        let sameVersion = KitchenReviewPrompt.History(lastAskedVersion: "1.1", lastAskedAt: now.addingTimeInterval(-200 * 86_400))
        #expect(!KitchenReviewPrompt.shouldAsk(after: run(), keptRuns: 5, history: askedRecently, currentVersion: "1.1", now: now))
        #expect(KitchenReviewPrompt.shouldAsk(after: run(), keptRuns: 5, history: askedLongAgo, currentVersion: "1.1", now: now))
        #expect(!KitchenReviewPrompt.shouldAsk(after: run(), keptRuns: 5, history: sameVersion, currentVersion: "1.1", now: now))
    }
}
