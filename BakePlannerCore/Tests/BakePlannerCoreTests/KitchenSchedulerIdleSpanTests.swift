//
//  KitchenSchedulerIdleSpanTests.swift
//  BakePlannerCoreTests
//
//  Holding a step back for freshness used to leave minutes in which
//  nothing at all happened — no hands, no pot, no oven — while the small
//  steps that were not held back stayed early. Two imported dishes showed
//  it (a praline: nothing from minute 13 to 26; a fish main: three empty
//  spans). The steps below carry their times, stations and dependencies,
//  under neutral names. A plan now has no such span, and closing one
//  breaks no rule of the kitchen.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Kitchen scheduler: no minute in which nothing happens")
struct KitchenSchedulerIdleSpanTests {

    private func task(_ id: String, hands: Int, unattended: Int = 0, station: KitchenStation? = nil,
                      after: [String] = [], maxWait: Int? = nil, window: ClosedRange<Int>? = nil,
                      oven: Int? = nil) -> KitchenTask {
        KitchenTask(id: id, name: id, hands: hands, unattended: unattended, station: station, after: after,
                    maxWait: maxWait, window: window, ovenTemperature: oven)
    }

    /// A deep-fried praline with a frozen core, a crisp skin, a sauce, filo
    /// rings and a garnish — 27 steps, two oven temperatures.
    private var pralineSteps: [KitchenTask] {
        [
            task("s1", hands: 3, maxWait: 0),
            task("s2", hands: 1, unattended: 25, station: .oven, after: ["s1"], maxWait: 0, oven: 170),
            task("s3", hands: 2, after: ["s2"]),
            task("s4", hands: 2),
            task("s5", hands: 3, unattended: 5, after: ["s1"], maxWait: 5),
            task("s6", hands: 3, after: ["s4", "s5"], maxWait: 10),
            task("s7", hands: 2),
            task("s8", hands: 2, station: .burner, after: ["s7"], maxWait: 0),
            task("s9", hands: 2, unattended: 10, after: ["s8"], maxWait: 10),
            task("s10", hands: 2, after: ["s9"], maxWait: 5),
            task("s11", hands: 4, after: ["s6", "s10"], maxWait: 5),
            task("s12", hands: 3),
            task("s13", hands: 3, after: ["s11", "s12"], maxWait: 5),
            task("s14", hands: 2, unattended: 3, station: .burner, after: ["s13"], maxWait: 0),
            task("s15", hands: 1, unattended: 5, station: .oven, after: ["s14"], maxWait: 10, oven: 140),
            task("s16", hands: 5),
            task("s17", hands: 2, unattended: 2, station: .burner, after: ["s16"], maxWait: 0),
            task("s18", hands: 1, unattended: 15, station: .burner, after: ["s17"], maxWait: 0),
            task("s19", hands: 2, station: .burner, after: ["s18"], maxWait: 2),
            task("s20", hands: 2, after: ["s19"], maxWait: 5),
            task("s21", hands: 1, unattended: 2, station: .burner),
            task("s22", hands: 5, after: ["s21"], maxWait: 0),
            task("s23", hands: 1, unattended: 8, station: .oven, after: ["s22"], maxWait: 0, oven: 170),
            task("s24", hands: 0, unattended: 5, after: ["s23"]),
            task("s25", hands: 2, after: ["s3", "s24"], maxWait: 10),
            task("s26", hands: 1, maxWait: 10),
            task("s27", hands: 3, after: ["s15", "s20", "s25", "s26"], maxWait: 0),
        ]
    }

    /// A pan-fried fish with a velouté, fennel, fondant potatoes, a gel, a
    /// tuile and a salad — 22 steps, mostly on the burners.
    private var fishSteps: [KitchenTask] {
        [
            task("s1", hands: 1, maxWait: 10),
            task("s2", hands: 2, station: .burner, after: ["s1"], maxWait: 0),
            task("s3", hands: 1, unattended: 5, after: ["s2"]),
            task("s4", hands: 2, maxWait: 15),
            task("s5", hands: 3, unattended: 2, station: .burner, after: ["s4"], maxWait: 0),
            task("s6", hands: 1, after: ["s5"]),
            task("s7", hands: 4, maxWait: 10),
            task("s8", hands: 3, maxWait: 10),
            task("s9", hands: 2, unattended: 3, station: .burner, after: ["s7"], maxWait: 0),
            task("s10", hands: 2, station: .burner, after: ["s8", "s9"], maxWait: 0),
            task("s11", hands: 1, unattended: 10, station: .burner, after: ["s10"], maxWait: 10, window: 10...12),
            task("s12", hands: 2, maxWait: 10),
            task("s13", hands: 3, unattended: 1, station: .burner, after: ["s12"], maxWait: 0),
            task("s14", hands: 2, unattended: 10, station: .burner, after: ["s13"], maxWait: 10),
            task("s15", hands: 4, maxWait: 10),
            task("s16", hands: 2, unattended: 4, station: .burner, after: ["s15"], maxWait: 0),
            task("s17", hands: 1, station: .burner, after: ["s16"], maxWait: 5),
            task("s18", hands: 2, maxWait: 5),
            task("s19", hands: 2, unattended: 3, station: .burner, after: ["s18"], maxWait: 2),
            task("s20", hands: 2, maxWait: 5),
            task("s21", hands: 2, after: ["s14"], maxWait: 2),
            task("s22", hands: 3, after: ["s3", "s6", "s11", "s17", "s19", "s20", "s21"], maxWait: 0),
        ]
    }

    /// The minutes from `from` to the end of the plan in which no step runs.
    private func emptyMinutes(_ schedule: KitchenSchedule, from: Int = 0) -> [Int] {
        (from..<schedule.makespan).filter { minute in
            !schedule.placements.contains { $0.start <= minute && minute < $0.end }
        }
    }

    /// Every rule of the kitchen: each step after the ones it waits for,
    /// the hands on one thing at a time, no more pans than burners, one
    /// temperature per oven.
    private func expectValid(_ schedule: KitchenSchedule, _ tasks: [KitchenTask],
                             sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(schedule.placements.count == tasks.count, sourceLocation: sourceLocation)
        for placement in schedule.placements {
            for before in placement.task.after {
                let end = schedule.placement(of: before)?.end ?? .max
                #expect(end <= placement.start, "\(placement.id) starts before \(before) ends", sourceLocation: sourceLocation)
            }
        }
        let hands = schedule.placements.filter { $0.handsEnd > $0.start }.sorted { $0.start < $1.start }
        for (a, b) in zip(hands, hands.dropFirst()) {
            #expect(a.handsEnd <= b.start, "hands on \(a.id) and \(b.id) at once", sourceLocation: sourceLocation)
        }
        for minute in 0..<schedule.makespan {
            let running = schedule.placements.filter { $0.start <= minute && minute < $0.end }
            let burners = running.filter { $0.task.station == .burner }.count
            #expect(burners <= schedule.kitchen.burners, "\(burners) pans at minute \(minute)", sourceLocation: sourceLocation)
            let temperatures = Set(running.filter { $0.task.station == .oven }.compactMap(\.task.ovenTemperature))
            #expect(temperatures.count <= schedule.kitchen.ovens, "oven at \(temperatures) in minute \(minute)",
                    sourceLocation: sourceLocation)
        }
    }

    @Test("The praline: no empty minute, and the plan is shorter than the 78 minutes it had with the gap")
    func praline() throws {
        let schedule = try KitchenScheduler.schedule(pralineSteps, budget: 60)
        expectValid(schedule, pralineSteps)
        #expect(emptyMinutes(schedule).isEmpty)
        #expect(schedule.makespan < 78)
        #expect(schedule.makespan >= schedule.handsMinutes)
    }

    @Test("The fish main: no empty minute, and the plan is shorter than the 58 minutes it had with three gaps")
    func fishMain() throws {
        let schedule = try KitchenScheduler.schedule(fishSteps, budget: 45)
        expectValid(schedule, fishSteps)
        #expect(emptyMinutes(schedule).isEmpty)
        #expect(schedule.makespan < 58)
    }

    @Test("The example dishes keep their plans free of empty minutes and within every rule",
          arguments: KitchenSampleDishes.all.map(\.id))
    func examples(id: String) throws {
        let dish = try #require(KitchenSampleDishes.all.first { $0.id == id })
        let schedule = try KitchenScheduler.schedule(dish.tasks, budget: KitchenSampleDishes.budget)
        expectValid(schedule, dish.tasks)
        #expect(emptyMinutes(schedule).isEmpty)
    }

    @Test("While cooking, the steps already started stay where they went, and nothing moves before now")
    func replanKeepsWhatHappened() throws {
        let plan = try KitchenScheduler.schedule(pralineSteps, budget: 60)
        let first = plan.placements.sorted { $0.start < $1.start }.prefix(3)
        var finished = [String: Int]()
        for placement in first { finished[placement.id] = placement.end }
        let now = (first.map(\.end).max() ?? 0) + 4
        let live = try KitchenScheduler.replan(pralineSteps, budget: 60, previous: plan,
                                               progress: KitchenProgress(now: now, finished: finished))
        for placement in first {
            #expect(live.placement(of: placement.id)?.start == placement.start)
            #expect(live.placement(of: placement.id)?.end == placement.end)
        }
        // A step planned to have begun may count as running (replan's own
        // rule); one planned from now on is never put before now.
        for placement in live.placements where (plan.placement(of: placement.id)?.start ?? 0) >= now {
            #expect(placement.start >= now, "\(placement.id) planned at \(placement.start), before minute \(now)")
        }
        #expect(emptyMinutes(live, from: now).isEmpty)
    }
}

@Suite("CookPlanner: prepared parts do not lie about")
struct KitchenStaleWaitTests {

    /// Gigantes: beans soaked overnight, a tomato sauce begun when they are
    /// cooked.
    private let tasks = [
        KitchenTask(id: "b1", name: "Bohnen einweichen", component: "Bohnen", hands: 2, unattended: 720),
        KitchenTask(id: "b2", name: "Bohnen weich kochen", component: "Bohnen", hands: 2, unattended: 60,
                    station: .burner, after: ["b1"]),
        KitchenTask(id: "t1", name: "Zwiebeln fein würfeln, Knoblauch hacken", component: "Tomatensauce", hands: 6),
        KitchenTask(id: "t2", name: "Zwiebeln andünsten, Tomaten und Bohnen zugeben", component: "Tomatensauce",
                    hands: 3, unattended: 20, station: .burner, after: ["t1", "b2"]),
        KitchenTask(id: "x", name: "Anrichten", hands: 3, after: ["t2"])
    ]

    @Test("The onions are diced right before the sauce, not twelve hours ahead")
    func onionsLate() throws {
        let schedule = try KitchenScheduler.schedule(tasks)
        let dice = try #require(schedule.placement(of: "t1"))
        let sauce = try #require(schedule.placement(of: "t2"))
        #expect(sauce.start - dice.end <= KitchenScheduler.staleAfter)
        #expect(dice.start > 60)
        // No longer for it: soak, cook, sauce, plate.
        #expect(schedule.makespan == 2 + 720 + 2 + 60 + 3 + 20 + 3)
    }
}
