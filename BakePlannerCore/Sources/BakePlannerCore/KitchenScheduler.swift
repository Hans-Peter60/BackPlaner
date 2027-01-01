//
//  KitchenScheduler.swift
//  BakePlannerCore
//
//  One cook, a few burners, one oven and a time budget: the order in which
//  the work of a dish gets done so that everything is ready together. A
//  step binds the cook's hands for a while ("Zwiebeln würfeln", 2 min) and
//  may then run on its own ("Graupen 25 Minuten kochen") while it keeps a
//  burner or the oven — an oven takes several steps at once, but only at
//  one temperature; a step may have to wait for others ("Füllung
//  mischen" needs the barley, the meat and the mushrooms). The scheduler
//  places every step forward from minute 0 — hands never on two things,
//  never more pans than burners — and says whether the dish fits the budget
//  and, if not, why: the longest chain of steps is too long, or the hands
//  alone have more to do than the budget allows.
//
//  A step may say how long its result keeps (`maxWait`): the seared breast
//  has to be turned at once, rested meat sliced within a few minutes, a
//  sauce can stand ten. The scheduler keeps the hands free for such a
//  follow-up — no knife work that would run past the moment — and reports
//  where it still could not keep the time, and which finished parts wait
//  long enough to need keeping warm.
//
//  This is the planning core for the "cook against the clock" idea
//  (docs/cookplanner/Idee-Gegen-die-Uhr.md); BakePlan plans a bread's steps in their
//  recipe order and cannot reorder them, which a dish of four components
//  needs.
//

import Foundation

/// Where a step happens while it runs: it holds the place from its start to
/// its end, hands or no hands.
public enum KitchenStation: String, Equatable, Hashable, Sendable {
    case burner
    case oven
}

/// One piece of work. `handsMinutes` is attended work at the start of the
/// step; `unattendedMinutes` follow it without the cook ("kochen lassen").
/// A step with no hands and no station is a plain wait ("ruhen lassen").
public struct KitchenTask: Identifiable, Equatable, Hashable, Sendable {
    public let id: String
    public let name: String
    /// The part of the dish the step belongs to: "Perlhuhnbrust", "Wirsing".
    public let component: String
    public let handsMinutes: Int
    public let unattendedMinutes: Int
    public let station: KitchenStation?
    /// Ids of the steps that must be finished before this one starts.
    public let after: [String]
    /// How many minutes the finished step may wait before a step that
    /// needs it begins: 0 for "wenden" after searing, a few for rested
    /// meat, ten for a sauce kept warm. Nil when the result keeps.
    public let maxWait: Int?
    /// The span the recipe allows the unattended part ("20–25 Minuten
    /// backen"); `unattendedMinutes` is the value planned with and lies
    /// within it. Nil when the recipe names one time.
    public let unattendedWindow: ClosedRange<Int>?
    /// For a step in the oven, the temperature it needs in °C. An oven
    /// holds several steps at once, but only at one temperature; a step
    /// without one goes in at whatever the oven is at.
    public let ovenTemperature: Int?
    /// The dish's ingredients this step uses, by id — what to have at hand
    /// when it begins. Empty when the recipe does not say.
    public let ingredientIDs: [String]
    /// Whether the step belongs right before serving ("Pasta abgießen",
    /// "Fisch braten") — true — or can be done well ahead — false. Nil
    /// when nobody said; a host who eats along then takes the last steps
    /// of a course and what they need straight away as the ones that wait
    /// (KitchenScheduler.freshSteps).
    public let fresh: Bool?

    public init(id: String, name: String, component: String = "",
                hands: Int, unattended: Int = 0, station: KitchenStation? = nil, after: [String] = [],
                maxWait: Int? = nil, window: ClosedRange<Int>? = nil, ovenTemperature: Int? = nil,
                ingredientIDs: [String] = [], fresh: Bool? = nil) {
        self.id = id
        self.ingredientIDs = ingredientIDs
        self.fresh = fresh
        self.name = name
        self.component = component
        self.handsMinutes = max(0, hands)
        let window = window.map { max(0, $0.lowerBound)...max(0, $0.lowerBound, $0.upperBound) }
        self.unattendedWindow = window
        self.unattendedMinutes = window.map { min(max(max(0, unattended), $0.lowerBound), $0.upperBound) } ?? max(0, unattended)
        self.station = station
        self.after = after
        self.maxWait = maxWait.map { max(0, $0) }
        self.ovenTemperature = station == .oven ? ovenTemperature : nil
    }

    /// The same step with its unattended part set to `minutes`, within
    /// the window.
    public func shortened(to minutes: Int) -> KitchenTask {
        KitchenTask(id: id, name: name, component: component, hands: handsMinutes, unattended: minutes,
                    station: station, after: after, maxWait: maxWait, window: unattendedWindow,
                    ovenTemperature: ovenTemperature, ingredientIDs: ingredientIDs, fresh: fresh)
    }

    /// Whether two steps can be in one oven at the same time.
    public func sharesOven(with other: KitchenTask) -> Bool {
        guard let mine = ovenTemperature, let theirs = other.ovenTemperature else { return true }
        return mine == theirs
    }

    /// How far the unattended part can still be cut within the window.
    public var reducibleMinutes: Int {
        unattendedWindow.map { max(0, unattendedMinutes - $0.lowerBound) } ?? 0
    }

    /// From the first move to the moment the step is done.
    public var minutes: Int { handsMinutes + unattendedMinutes }
}

/// What the kitchen offers.
public struct Kitchen: Equatable, Sendable {
    public var burners: Int
    public var ovens: Int

    public init(burners: Int = 4, ovens: Int = 1) {
        self.burners = max(0, burners)
        self.ovens = max(0, ovens)
    }

    func capacity(of station: KitchenStation) -> Int {
        switch station {
        case .burner: return burners
        case .oven: return ovens
        }
    }
}

/// Why a dish does not fit its budget.
public enum KitchenLimit: Equatable, Sendable {
    /// The longest chain of dependent steps is longer than the budget;
    /// no amount of parallel work helps.
    case criticalPath
    /// The attended minutes alone exceed the budget: one pair of hands is
    /// not enough.
    case hands
    /// Chain and hands would fit, but steps collide on the hands or the
    /// stations; the dish needs more time than its bounds.
    case packing
}

public enum KitchenSchedulingError: Error, Equatable {
    case duplicateTask(String)
    case unknownDependency(task: String, dependency: String)
    case cycle
    case stationMissing(KitchenStation)
}

/// A follow-up that began later than its predecessor's `maxWait` allowed.
public struct KitchenLateFollowUp: Equatable, Sendable {
    public let task: String
    public let after: String
    /// Minutes beyond the allowed wait.
    public let minutes: Int
}

/// A finished step that waits for the step that needs it.
public struct KitchenWait: Equatable, Sendable {
    public let task: String
    public let minutes: Int
}

/// A step with a number of minutes: the hands' minutes of a step that
/// fall into a meal.
public struct KitchenStepMinutes: Equatable, Sendable {
    public let task: String
    public let minutes: Int
}

/// One meal of a menu the cook eats along: from serving a course to
/// plating the next.
public struct KitchenTableWindow: Equatable, Sendable {
    /// The serving step ("Vorspeise servieren").
    public let meal: String
    public let start: Int
    public let end: Int
    /// Hands-on work that falls into the meal, with its minutes there:
    /// what has to be done fresh, or could not be done ahead.
    public let during: [KitchenStepMinutes]
    /// The work that waits for the meal's end: getting up to finish and
    /// plate the next course.
    public let after: [KitchenStepMinutes]

    public var duringMinutes: Int { during.reduce(0) { $0 + $1.minutes } }
    public var afterMinutes: Int { after.reduce(0) { $0 + $1.minutes } }
}

/// A step's unattended part cut within its window to fit the budget.
public struct KitchenShortening: Equatable, Sendable {
    public let task: String
    public let from: Int
    public let to: Int
}

/// A dish fitted into its budget by cutting windowed steps.
public struct KitchenFit: Equatable, Sendable {
    /// The plan with the cuts applied; the nominal plan when none helped.
    public let schedule: KitchenSchedule
    public let shortenings: [KitchenShortening]
}

/// A step placed on the timeline, in minutes from the start of cooking.
public struct KitchenPlacement: Identifiable, Equatable, Sendable {
    public let task: KitchenTask
    public let start: Int
    /// When the hands are free again; as planned, or as it actually went.
    public let handsEnd: Int
    /// When the step is done; as planned, or as it actually went.
    public let end: Int
    public var id: String { task.id }

    /// The step as planned: hands first, then the unattended part.
    public init(task: KitchenTask, start: Int) {
        self.task = task
        self.start = start
        self.handsEnd = start + task.handsMinutes
        self.end = start + task.minutes
    }

    /// The step as it went while cooking.
    public init(task: KitchenTask, start: Int, handsEnd: Int, end: Int) {
        self.task = task
        self.start = start
        self.handsEnd = max(start, handsEnd)
        self.end = max(self.handsEnd, end)
    }
}

/// Where the cooking stands: the minute on the clock and the steps the
/// cook has ticked off, with the minute each was done.
public struct KitchenProgress: Equatable, Sendable {
    public var now: Int
    /// The steps ticked off, with the minute each was done.
    public var finished: [String: Int]
    /// Steps with an unattended part whose hands-on part the cook ticked
    /// off, with the minute: the pot is on, the oven door shut. From that
    /// minute the step runs on its own for its unattended time; it is not
    /// done until the clock says so or the cook ticks it off.
    public var handsDone: [String: Int]

    public init(now: Int, finished: [String: Int] = [:], handsDone: [String: Int] = [:]) {
        self.now = max(0, now)
        self.finished = finished
        self.handsDone = handsDone
    }
}

public struct KitchenSchedule: Equatable, Sendable {
    public let placements: [KitchenPlacement]
    public let kitchen: Kitchen
    public let budget: Int?
    /// When the last step is done.
    public let makespan: Int
    /// The longest chain of dependent steps, by their full durations.
    public let criticalPathMinutes: Int
    /// The ids on that chain, first to last.
    public let criticalPath: [String]
    /// All attended minutes together.
    public let handsMinutes: Int
    /// The steps during which the cook sits at the table with the guests
    /// ("Vorspeise servieren" in a menu the cook eats along); empty when
    /// the cook does not eat along.
    public let table: Set<String>

    /// Minutes at the start in which only the oven heats up
    /// (KitchenPreheat): switched on before the cooking begins, they are
    /// not cooking time and do not count against the budget. 0 when the
    /// first step of the dish itself comes first.
    public var lead: Int {
        guard placements.contains(where: { KitchenPreheat.isPreheat($0.task.id) }) else { return 0 }
        let begin = placements.map(\.start).min() ?? 0
        let cooking = placements.filter { !KitchenPreheat.isPreheat($0.task.id) }.map(\.start).min() ?? begin
        return max(0, cooking - begin)
    }

    /// From the first step of the dish itself to the end: the plan's
    /// length without the preheating ahead of it, what the budget measures.
    public var cookingMinutes: Int { makespan - lead }

    public var fits: Bool { budget.map { cookingMinutes <= $0 } ?? true }

    /// Minutes missing to the budget; 0 when the dish fits.
    public var shortfall: Int { budget.map { max(0, cookingMinutes - $0) } ?? 0 }

    /// Minutes left over within the budget; 0 when the dish does not fit.
    public var slack: Int { budget.map { max(0, $0 - cookingMinutes) } ?? 0 }

    /// The reason the dish does not fit, nil when it does. Where both the
    /// chain and the hands exceed the budget, the larger of the two.
    public var limit: KitchenLimit? {
        guard let budget, cookingMinutes > budget else { return nil }
        let chainOver = criticalPathMinutes > budget
        let handsOver = handsMinutes > budget
        switch (chainOver, handsOver) {
        case (true, true): return criticalPathMinutes >= handsMinutes ? .criticalPath : .hands
        case (true, false): return .criticalPath
        case (false, true): return .hands
        case (false, false): return .packing
        }
    }

    /// Minutes in which the hands have nothing to do before the last step
    /// ends — the room for the budget's other demands, or for a drink.
    public var idleHandsMinutes: Int { max(0, cookingMinutes - handsMinutes) }

    public func placement(of id: String) -> KitchenPlacement? {
        placements.first { $0.task.id == id }
    }

    /// The meals in a menu the cook eats along, in order: what is left
    /// for the hands while the guests eat, and what has to be done after
    /// it before the next course is on the table. Empty when the cook does
    /// not eat along.
    public var tableWindows: [KitchenTableWindow] {
        placements.filter { table.contains($0.task.id) }
            .sorted { ($0.start, $0.task.id) < ($1.start, $1.task.id) }
            .map { meal in
                var during = [KitchenStepMinutes]()
                var after = [KitchenStepMinutes]()
                for placement in placements.sorted(by: { ($0.start, $0.task.id) < ($1.start, $1.task.id) })
                where placement.task.handsMinutes > 0 && !table.contains(placement.task.id) {
                    let overlap = min(placement.handsEnd, meal.end) - max(placement.start, meal.start)
                    if overlap > 0 {
                        during.append(KitchenStepMinutes(task: placement.task.id, minutes: overlap))
                    } else if placement.task.after.contains(meal.task.id) {
                        after.append(KitchenStepMinutes(task: placement.task.id, minutes: placement.task.handsMinutes))
                    }
                }
                return KitchenTableWindow(meal: meal.task.id, start: meal.start, end: meal.end, during: during, after: after)
            }
    }

    /// All attended minutes that fall into the meals.
    public var tableHandsMinutes: Int {
        tableWindows.reduce(0) { $0 + $1.duringMinutes }
    }

    /// How long a finished step waits until the first step that needs it
    /// begins — or until the end, for a step nothing waits for. A pear
    /// glazed in minute 8 and plated in minute 34 waits 26 minutes.
    public func waitingMinutes(of id: String) -> Int? {
        guard let placement = placement(of: id) else { return nil }
        let dependents = placements.filter { $0.task.after.contains(id) }
        let next = dependents.map(\.start).min() ?? makespan
        return max(0, next - placement.end)
    }

    /// Steps with a `maxWait` whose result waited longer than that for the
    /// first follow-up to take it: another predecessor was still running,
    /// or a station was taken. Only the first follow-up counts — the seared
    /// meat goes straight back into the pan for deglazing, and may then
    /// rest until the sauce is done. Empty when every "sofort" was kept.
    public var lateFollowUps: [KitchenLateFollowUp] {
        placements.compactMap { before -> KitchenLateFollowUp? in
            guard let allowed = before.task.maxWait else { return nil }
            let first = placements
                .filter { $0.task.after.contains(before.task.id) }
                .min { ($0.start, $0.task.id) < ($1.start, $1.task.id) }
            guard let first else { return nil }
            let late = first.start - before.end - allowed
            return late > 0 ? KitchenLateFollowUp(task: first.task.id, after: before.task.id, minutes: late) : nil
        }
    }

    /// Finished parts that wait at least `minutes` for the step that needs
    /// them — the sauce done in minute 16 and plated in minute 31 wants
    /// keeping warm. Longest wait first.
    public func waits(atLeast minutes: Int) -> [KitchenWait] {
        placements.compactMap { placement -> KitchenWait? in
            // A hot oven waiting is no dish to keep warm.
            guard !KitchenPreheat.isPreheat(placement.task.id),
                  let wait = waitingMinutes(of: placement.task.id), wait >= minutes else { return nil }
            return KitchenWait(task: placement.task.id, minutes: wait)
        }
        .sorted { $0.minutes != $1.minutes ? $0.minutes > $1.minutes : $0.task < $1.task }
    }

    /// The attended minutes per component, largest first — where the
    /// hands' time goes when it is the hands that do not fit.
    public var handsByComponent: [(component: String, minutes: Int)] {
        var minutes = [String: Int]()
        for placement in placements {
            minutes[placement.task.component, default: 0] += placement.task.handsMinutes
        }
        return minutes.map { (component: $0.key, minutes: $0.value) }
            .sorted { $0.minutes != $1.minutes ? $0.minutes > $1.minutes : $0.component < $1.component }
    }

    /// The start of a step on the clock when the dish is to be ready at
    /// `serving`.
    public func startDate(of id: String, serving: Date) -> Date? {
        placement(of: id).map { serving.addingTimeInterval(TimeInterval(($0.start - makespan) * 60)) }
    }

    /// The timeline as text, one line per step in start order, for tests
    /// and for looking at a plan: "  0– 3  ✋ 3   Perlhuhn vorbereiten".
    public var timelineText: String {
        placements.sorted { $0.start != $1.start ? $0.start < $1.start : $0.task.id < $1.task.id }
            .map { placement in
                let task = placement.task
                let hands = task.handsMinutes > 0 ? "✋\(task.handsMinutes)" : "   "
                let station: String
                switch task.station {
                case .burner: station = " 🔥"
                case .oven: station = " ♨︎"
                case nil: station = "   "
                }
                let span = String(format: "%2d–%2d", placement.start, placement.end)
                return "\(span) \(hands.padding(toLength: 4, withPad: " ", startingAt: 0))\(station)  \(task.name)"
            }
            .joined(separator: "\n")
    }
}

public enum KitchenScheduler {

    /// How long a prepared part may wait for the step that needs it before
    /// the plan makes it later, where that costs no time.
    public static let staleAfter = 30

    /// Places the steps forward from minute 0: at every moment the step
    /// with the longest chain still ahead of it goes first, provided the
    /// hands and its station are free. Steps with unattended time are
    /// preferred among equals, so a pot gets going before the knife work.
    ///
    /// Once a step with a `maxWait` has started, its follow-ups have a
    /// moment by which they must begin; until then no other hands-on work
    /// may start that would run past that moment — except work the
    /// follow-up itself still waits for. A moment that passes unmet stops
    /// holding the hands and shows up in `lateFollowUps`.
    ///
    /// Throws for duplicate ids, unknown dependencies, a cycle, or a step
    /// that needs a station the kitchen does not have.
    ///
    /// `table` names the steps during which the cook sits at the table
    /// (the meals of a menu the cook eats along, `KitchenDish.tableSteps`):
    /// no hands-on work then, except what belongs right before serving
    /// (`freshSteps`); the work is done ahead as far as it keeps, and of
    /// the possible plans the one with the fewest hands' minutes at the
    /// table wins, before its length.
    public static func schedule(_ tasks: [KitchenTask], kitchen: Kitchen = Kitchen(),
                                budget: Int? = nil, table: Set<String> = []) throws -> KitchenSchedule {
        try schedule(tasks, kitchen: kitchen, budget: budget, table: table, fixed: [], from: 0)
    }

    /// The steps whose hands-on part belongs right before serving, and so
    /// may fall into a meal: those marked so, and — unless marked as work
    /// that can be done ahead — the last steps of a course (the ones a
    /// meal waits for, or that wait for one) and the steps whose result
    /// keeps only so long (`maxWait`) for one of them.
    public static func freshSteps(_ tasks: [KitchenTask], table: Set<String>) -> Set<String> {
        let dependents = Dictionary(grouping: tasks.flatMap { task in task.after.map { ($0, task.id) } },
                                    by: { $0.0 }).mapValues { $0.map { $0.1 } }
        let byID = Dictionary(tasks.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let beforeMeal = Set(tasks.filter { table.contains($0.id) }.flatMap(\.after))
        var memo = [String: Bool]()
        func isFresh(_ id: String, depth: Int) -> Bool {
            if let known = memo[id] { return known }
            guard let task = byID[id], !table.contains(id), depth < tasks.count + 1 else { return false }
            let result: Bool
            if let marked = task.fresh {
                result = marked
            } else if beforeMeal.contains(id) || task.after.contains(where: table.contains) {
                result = true
            } else if task.maxWait != nil || KitchenPreheat.isPreheat(id) {
                // A preheated oven is as fresh as what goes into it.
                result = (dependents[id] ?? []).contains { isFresh($0, depth: depth + 1) }
            } else {
                result = false
            }
            memo[id] = result
            return result
        }
        return Set(tasks.map(\.id).filter { isFresh($0, depth: 0) })
    }

    /// The dish fitted into `budget` by cutting the unattended parts of
    /// steps with a window, shortest first where it counts: a step on the
    /// longest chain, else — when steps merely collide — any. Cutting goes
    /// no further than the budget needs or the windows allow; the hands'
    /// minutes cannot be cut, so a dish the hands do not fit stays as it is.
    public static func fit(_ tasks: [KitchenTask], kitchen: Kitchen = Kitchen(), budget: Int,
                           table: Set<String> = []) throws -> KitchenFit {
        var current = tasks
        var cuts = [String: KitchenShortening]()
        var schedule = try self.schedule(current, kitchen: kitchen, budget: budget, table: table)
        for _ in 0..<(tasks.count * 4 + 1) {
            guard !schedule.fits, schedule.limit != .hands else { break }
            let onChain = Set(schedule.criticalPath)
            let candidates = current.filter { $0.reducibleMinutes > 0 }
            guard let pick = candidates.filter({ onChain.contains($0.id) }).max(by: { $0.reducibleMinutes < $1.reducibleMinutes })
                    ?? candidates.max(by: { $0.reducibleMinutes < $1.reducibleMinutes }) else { break }
            let cut = min(pick.reducibleMinutes, max(1, schedule.shortfall))
            let shortened = pick.shortened(to: pick.unattendedMinutes - cut)
            current = current.map { $0.id == pick.id ? shortened : $0 }
            let original = tasks.first { $0.id == pick.id }?.unattendedMinutes ?? pick.unattendedMinutes
            cuts[pick.id] = KitchenShortening(task: pick.id, from: original, to: shortened.unattendedMinutes)
            schedule = try self.schedule(current, kitchen: kitchen, budget: budget, table: table)
        }
        return KitchenFit(schedule: schedule, shortenings: tasks.compactMap { cuts[$0.id] })
    }

    /// The plan continued from the middle of cooking. Steps the cook has
    /// ticked off keep their start and end when they did; a step that is
    /// running keeps its start — a hands-only step not yet ticked off holds
    /// the hands until it is, a step with an unattended part ends when it
    /// was planned to. Everything not yet begun is placed afresh from
    /// `progress.now`, around what is running, so a pot that boiled early
    /// pulls its follow-ups forward and a chopping that took longer pushes
    /// them back. The cook still eats along when the plan said so.
    public static func replan(_ tasks: [KitchenTask], kitchen: Kitchen = Kitchen(), budget: Int? = nil,
                              previous: KitchenSchedule, progress: KitchenProgress) throws -> KitchenSchedule {
        let now = progress.now
        var fixed = [KitchenPlacement]()
        var fixedByID = [String: KitchenPlacement]()
        /// Whether the hands were on a fixed step at `minute`.
        func handsTaken(at minute: Int) -> Bool {
            fixed.contains { $0.task.handsMinutes > 0 && $0.start <= minute && minute < $0.handsEnd }
        }
        // What was ticked off is a fact and comes first. Then, in planned
        // order, a step counts as begun only when what it waits for had
        // ended and the hands were free by then: behind an overdue chopping
        // nothing else has started, whatever the plan said.
        for placement in previous.placements {
            guard let done = progress.finished[placement.task.id] else { continue }
            let task = placement.task
            let start = min(placement.start, done)
            let handsEnd = task.unattendedMinutes == 0 ? done : min(placement.handsEnd, done)
            let actual = KitchenPlacement(task: task, start: start, handsEnd: handsEnd, end: done)
            fixed.append(actual)
            fixedByID[task.id] = actual
        }
        // A pot the cook has put on is a fact as well: its hands-on part
        // ended at the tick, its unattended time runs from there — and,
        // with a window, goes on past its planned end until the window
        // closes, like a pot that was never ticked.
        for placement in previous.placements {
            let task = placement.task
            guard progress.finished[task.id] == nil, task.unattendedMinutes > 0,
                  let handsDone = progress.handsDone[task.id] else { continue }
            let start = min(placement.start, handsDone)
            var end = handsDone + task.unattendedMinutes
            if let window = task.unattendedWindow, end <= now {
                end = min(max(end, now + 1), handsDone + window.upperBound)
            }
            let actual = KitchenPlacement(task: task, start: start, handsEnd: handsDone, end: max(end, handsDone))
            fixed.append(actual)
            fixedByID[task.id] = actual
        }
        for placement in previous.placements.sorted(by: { ($0.start, $0.task.id) < ($1.start, $1.task.id) })
        where progress.finished[placement.task.id] == nil && fixedByID[placement.task.id] == nil {
            let task = placement.task
            var actual: KitchenPlacement?
            if placement.start < now {
                let dependenciesMet = task.after.allSatisfy { id in fixedByID[id].map { $0.end <= placement.start } ?? false }
                let handsFree = task.handsMinutes == 0 || !handsTaken(at: placement.start)
                if dependenciesMet && handsFree {
                    // From its start with the task's own durations, not the
                    // placement's: a tick taken back leaves the placement
                    // with the tick's end.
                    if task.unattendedMinutes == 0 && task.handsMinutes > 0 {
                        // Still in the cook's hands until ticked off; overdue,
                        // it is taken to need another minute, and so on.
                        let end = max(placement.start + task.handsMinutes, now + 1)
                        actual = KitchenPlacement(task: task, start: placement.start, handsEnd: end, end: end)
                    } else if task.handsMinutes > 0 && placement.start + task.handsMinutes <= now {
                        // A pot nobody has put on (no "hands done" tick) is
                        // not on: its hands-on part is overdue like any
                        // other, and its time on its own has not begun.
                        let handsEnd = now + 1
                        actual = KitchenPlacement(task: task, start: placement.start, handsEnd: handsEnd,
                                                  end: handsEnd + task.unattendedMinutes)
                    } else if let window = task.unattendedWindow, placement.start + task.minutes <= now {
                        // Past its planned end without a tick, a step with a
                        // window is taken to go on, a minute at a time, until
                        // the window's end — then it is done by the clock.
                        let planned = KitchenPlacement(task: task, start: placement.start)
                        let latest = placement.start + task.handsMinutes + window.upperBound
                        let end = min(max(planned.end, now + 1), latest)
                        actual = KitchenPlacement(task: task, start: placement.start, handsEnd: planned.handsEnd, end: end)
                    } else {
                        actual = KitchenPlacement(task: task, start: placement.start)
                    }
                }
            }
            if let actual {
                fixed.append(actual)
                fixedByID[task.id] = actual
            }
        }
        return try schedule(tasks, kitchen: kitchen, budget: budget, table: previous.table, fixed: fixed, from: now)
    }

    private static func schedule(_ tasks: [KitchenTask], kitchen: Kitchen, budget: Int?, table requested: Set<String>,
                                 fixed: [KitchenPlacement], from startTime: Int) throws -> KitchenSchedule {
        try checkIDs(tasks)
        let order = try topologicalOrder(tasks)
        for task in tasks {
            if let station = task.station, kitchen.capacity(of: station) == 0 {
                throw KitchenSchedulingError.stationMissing(station)
            }
        }

        // The longest chain from each step to the end, the step included,
        // computed from the last step backwards.
        var tail = [String: Int]()
        var tailNext = [String: String]()
        let dependents = Dictionary(grouping: tasks.flatMap { task in task.after.map { ($0, task.id) } },
                                    by: { $0.0 }).mapValues { $0.map { $0.1 } }
        for task in order.reversed() {
            var best = 0
            var next: String?
            for dependent in dependents[task.id] ?? [] {
                if let length = tail[dependent], length > best || (length == best && (next.map { dependent < $0 } ?? true)) {
                    best = length
                    next = dependent
                }
            }
            tail[task.id] = task.minutes + best
            tailNext[task.id] = next
        }
        // The chain of the dish itself: preheating runs ahead of it.
        let criticalStart = order.filter { !KitchenPreheat.isPreheat($0.id) }
            .max { (tail[$0.id] ?? 0, $1.id) < (tail[$1.id] ?? 0, $0.id) }
        var criticalPath = [String]()
        var cursor = criticalStart?.id
        while let id = cursor {
            criticalPath.append(id)
            cursor = tailNext[id]
        }

        let taskByID = Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, $0) })
        // The meals: steps without hands or station only; a step that
        // needs the cook cannot be time at the table.
        let table = requested.filter { id in taskByID[id].map { $0.handsMinutes == 0 && $0.station == nil } ?? false }
        let fresh = freshSteps(tasks, table: table)

        // Every step a task waits for, directly or further back.
        var ancestors = [String: Set<String>]()
        for task in order {
            var all = Set(task.after)
            for id in task.after { all.formUnion(ancestors[id] ?? []) }
            ancestors[task.id] = all
        }

        /// Which ready step goes first. The plan is placed once per
        /// ordering and the best result kept: one ordering suits a dish
        /// whose pots must get going, another one whose fresh parts
        /// should not be made long before the plate.
        enum Ordering: CaseIterable {
            /// Work without hands first — it never collides and may set a
            /// moment for a follow-up — then the longest chain ahead.
            case handsFreeFirst
            /// The longest chain ahead first, hands or not.
            case chainFirst
            /// Steps whose result keeps only so long go last among the
            /// ready ones, so they land next to the step that needs them.
            case freshLast
            /// For a cook who eats along: everything that can be done
            /// ahead first, what belongs right before serving last.
            case prepAhead
        }
        let orderings: [Ordering] = table.isEmpty ? [.handsFreeFirst, .chainFirst, .freshLast]
            : [.prepAhead, .handsFreeFirst, .chainFirst, .freshLast]

        func priority(_ ordering: Ordering) -> (KitchenTask, KitchenTask) -> Bool {
            { a, b in
                // The oven is switched on before anything else that is
                // ready; when it would be hot too early, the step is held
                // back (below) and comes first at its minute.
                let pa = KitchenPreheat.isPreheat(a.id), pb = KitchenPreheat.isPreheat(b.id)
                if pa != pb { return pa }
                switch ordering {
                case .handsFreeFirst:
                    if (a.handsMinutes == 0) != (b.handsMinutes == 0) { return a.handsMinutes == 0 }
                case .chainFirst:
                    break
                case .freshLast:
                    if (a.maxWait == nil) != (b.maxWait == nil) { return a.maxWait == nil }
                    if (a.handsMinutes == 0) != (b.handsMinutes == 0) { return a.handsMinutes == 0 }
                case .prepAhead:
                    // Only the quick work at the plate waits; a pot that
                    // has to be on in time keeps its place by its chain.
                    let fa = fresh.contains(a.id) && a.unattendedMinutes == 0
                    let fb = fresh.contains(b.id) && b.unattendedMinutes == 0
                    if fa != fb { return !fa }
                }
                let ta = tail[a.id] ?? 0, tb = tail[b.id] ?? 0
                if ta != tb { return ta > tb }
                if a.unattendedMinutes != b.unattendedMinutes { return a.unattendedMinutes > b.unattendedMinutes }
                return a.id < b.id
            }
        }

        func schedule(placements: [KitchenPlacement]) -> KitchenSchedule {
            KitchenSchedule(placements: placements, kitchen: kitchen, budget: budget,
                            makespan: placements.map(\.end).max() ?? 0,
                            criticalPathMinutes: criticalStart.flatMap { tail[$0.id] } ?? 0,
                            criticalPath: criticalPath,
                            handsMinutes: tasks.filter { !KitchenPreheat.isPreheat($0.id) }.reduce(0) { $0 + $1.handsMinutes },
                            table: table)
        }

        // A step whose result keeps only so long should not be done long
        // before the step that needs it — the sauce's finish not twenty
        // minutes before the skin leaves the oven. The forward placement
        // cannot know that in advance, so it runs again with the late
        // predecessors held back by the minutes their follow-up was late,
        // until every moment is kept or holding back changes nothing.
        let fixedIDs = Set(fixed.map(\.task.id))

        /// How long each preheated oven stands hot before its first step
        /// goes in.
        func preheatWaits(_ schedule: KitchenSchedule) -> [(id: String, minutes: Int)] {
            schedule.placements.compactMap { placement -> (id: String, minutes: Int)? in
                guard KitchenPreheat.isPreheat(placement.task.id),
                      let first = schedule.placements.filter({ $0.task.after.contains(placement.task.id) }).map(\.start).min()
                else { return nil }
                let wait = first - placement.end
                return wait > 0 ? (placement.task.id, wait) : nil
            }
        }

        /// Steps whose result lies about longer than `staleAfter` minutes
        /// before the step that needs it — onions diced at minute 2 for a
        /// sauce begun after the beans' twelve hours — with the minutes
        /// beyond that. Steps with a `maxWait` have their own rule, the
        /// oven its own; for a cook who eats along only what belongs right
        /// before serving counts.
        func staleWaits(_ schedule: KitchenSchedule) -> [(id: String, minutes: Int)] {
            schedule.placements.compactMap { placement -> (id: String, minutes: Int)? in
                let id = placement.task.id
                // A cook who eats along does ahead what keeps, on purpose.
                guard placement.task.maxWait == nil, !KitchenPreheat.isPreheat(id), !fixedIDs.contains(id),
                      table.isEmpty || fresh.contains(id),
                      let first = schedule.placements.filter({ $0.task.after.contains(id) }).map(\.start).min()
                else { return nil }
                let stale = first - placement.end - Self.staleAfter
                return stale > 0 ? (id, stale) : nil
            }
        }

        /// Lateness and length together: a late minute weighs as much as a
        /// plan minute, so holding back or another ordering is worth it
        /// only while it saves more freshness than it costs in time. For a
        /// cook who eats along, the minutes at the table count first. A
        /// minute of a hot oven waiting, or of a prepared part lying about
        /// too long, weighs a tenth: worth doing it later, not a longer plan.
        func score(_ schedule: KitchenSchedule) -> (Int, Int, Int) {
            let lateness = schedule.lateFollowUps.reduce(0) { $0 + $1.minutes }
            let hotOven = preheatWaits(schedule).reduce(0) { $0 + $1.minutes }
                + staleWaits(schedule).reduce(0) { $0 + $1.minutes }
            guard !table.isEmpty else { return (10 * (lateness + schedule.cookingMinutes) + hotOven, lateness, 0) }
            // For a cook who eats along, the plan begins whenever it has to;
            // what counts is the evening from the first course on — how
            // long the guests sit, a minute up from the table weighing
            // double — then the whole length.
            let firstMeal = schedule.placements.filter { table.contains($0.task.id) }.map(\.start).min() ?? 0
            let evening = schedule.makespan - firstMeal
            return (10 * (2 * schedule.tableHandsMinutes + evening + lateness) + hotOven, lateness + schedule.cookingMinutes, lateness)
        }

        // When the oven is needed before it can be hot, it is switched on
        // ahead of the cooking: the dish's own steps wait for `lead`
        // minutes, and what heats before them is not cooking time. Tried
        // after the plan without a lead, which wins a tie.
        let preheatMinutes = tasks.filter { KitchenPreheat.isPreheat($0.id) }.map(\.minutes).max() ?? 0
        let leads = startTime == 0 && fixed.isEmpty && preheatMinutes > 0 ? [0, preheatMinutes] : [0]

        /// Whether an oven in `schedule` kept a step waiting while it heated:
        /// the step goes in the moment the preheating ends, though the rest
        /// of what it waits for was done before. Only then can a lead help.
        func ovenHeldUp(_ schedule: KitchenSchedule) -> Bool {
            schedule.placements.contains { preheat in
                guard KitchenPreheat.isPreheat(preheat.task.id) else { return false }
                return schedule.placements.contains { step in
                    guard step.task.after.contains(preheat.task.id), step.start == preheat.end else { return false }
                    let othersDone = step.task.after.filter { $0 != preheat.task.id }
                        .compactMap { schedule.placement(of: $0)?.end }.max() ?? startTime
                    return othersDone < preheat.end
                }
            }
        }

        var best: KitchenSchedule?
        for lead in leads {
        if lead > 0, let best, !ovenHeldUp(best) { continue }
        for ordering in orderings {
          for lookAhead in [false, true] {
            let comparator = priority(ordering)
            var notBefore = [String: Int]()
            if lead > 0 {
                for task in tasks where !KitchenPreheat.isPreheat(task.id) { notBefore[task.id] = lead }
            }
            // The hold-backs of one round set those of the next; a set seen
            // before would only repeat its plans.
            var tried = Set<[String: Int]>()
            for _ in 0..<(tasks.count + 1) {
                guard tried.insert(notBefore).inserted else { break }
                let attempt = schedule(placements: closingIdleSpans(
                    try place(order, notBefore: notBefore, priority: comparator, lookAhead: lookAhead)))
                if best.map({ score(attempt) < score($0) }) ?? true { best = attempt }
                var changed = false
                for late in attempt.lateFollowUps where !fixedIDs.contains(late.after) {
                    guard let start = attempt.placement(of: late.after)?.start else { continue }
                    let held = start + late.minutes
                    if held > notBefore[late.after] ?? 0 {
                        notBefore[late.after] = held
                        changed = true
                    }
                }
                // A prepared part that would lie about too long is made later.
                for stale in staleWaits(attempt) {
                    guard let start = attempt.placement(of: stale.id)?.start else { continue }
                    let held = start + stale.minutes
                    if held > notBefore[stale.id] ?? 0 {
                        notBefore[stale.id] = held
                        changed = true
                    }
                }
                // An oven is switched on so that it is hot when the rest of
                // what its first step waits for is done — earlier or later
                // than in this attempt.
                for placement in attempt.placements
                where KitchenPreheat.isPreheat(placement.task.id) && !fixedIDs.contains(placement.task.id) {
                    guard let first = attempt.placements.filter({ $0.task.after.contains(placement.task.id) })
                        .min(by: { ($0.start, $0.task.id) < ($1.start, $1.task.id) }) else { continue }
                    let othersDone = first.task.after.filter { $0 != placement.task.id }
                        .compactMap { attempt.placement(of: $0)?.end }.max() ?? startTime
                    let wanted = max(startTime, othersDone - placement.task.minutes)
                    if wanted != notBefore[placement.task.id] ?? startTime {
                        notBefore[placement.task.id] = wanted
                        changed = true
                    }
                }
                if !changed { break }
            }
          }
        }
        }
        return best ?? schedule(placements: [])

        /// Holding a step back for freshness can leave minutes in which
        /// nothing at all happens — no hands, no pot, no oven — while the
        /// small steps that were not held back stay early (the egg wash at
        /// minute 10, then nothing until minute 26). Such a span only makes
        /// the plan longer: everything after it moves forward by its
        /// length. Nothing runs across the span, so every step still
        /// follows the ones it waits for, no station is used twice, and
        /// what was done before waits less, never more. Steps already
        /// started stay where they are; nothing moves before `startTime`.
        func closingIdleSpans(_ placements: [KitchenPlacement]) -> [KitchenPlacement] {
            var shifted = [String: KitchenPlacement]()
            var reach = startTime
            var shift = 0
            for placement in placements.sorted(by: { ($0.start, $0.id) < ($1.start, $1.id) }) {
                if fixedIDs.contains(placement.id) {
                    shifted[placement.id] = placement
                    reach = max(reach, placement.end)
                    continue
                }
                let start = placement.start - shift
                if start > reach {
                    shift += start - reach
                }
                let moved = KitchenPlacement(task: placement.task, start: placement.start - shift)
                shifted[placement.id] = moved
                reach = max(reach, moved.end)
            }
            return placements.compactMap { shifted[$0.id] }
        }

        /// The simulation: time jumps from event to event; at each, every
        /// ready step that can start, starts, best first. A step in
        /// `notBefore` waits for its minute.
        /// With `lookAhead`, hands-on work does not start when a step with
        /// a longer chain ahead becomes ready before that work would be
        /// done: the hands wait for it rather than chop the side salad
        /// while the Wellington's wrapping waits. Tried as one more
        /// variant; the best plan is kept.
        func place(_ order: [KitchenTask], notBefore: [String: Int],
                   priority: (KitchenTask, KitchenTask) -> Bool, lookAhead: Bool = false) throws -> [KitchenPlacement] {
        var placements = [String: KitchenPlacement]()
        var handsFreeAt = startTime
        var burnersFreeAt = Array(repeating: startTime, count: kitchen.burners)
        // Each oven with what is in it; several steps share an oven at one
        // temperature.
        var ovenLoads = Array(repeating: [KitchenPlacement](), count: kitchen.ovens)
        var time = startTime
        var remaining = Set(tasks.map(\.id)).subtracting(fixedIDs)

        /// The oven `task` can go into at `time`: one already at its
        /// temperature first, else an empty one.
        func ovenIndex(for task: KitchenTask, at time: Int) -> Int? {
            var empty: Int?
            for (index, load) in ovenLoads.enumerated() {
                let running = load.filter { $0.end > time }
                if running.isEmpty {
                    if empty == nil { empty = index }
                } else if running.allSatisfy({ $0.task.sharesOven(with: task) }) {
                    return index
                }
            }
            return empty
        }

        // What has happened or is running occupies the hands and the
        // stations as it does, not as it was planned.
        for placement in fixed {
            placements[placement.task.id] = placement
            if placement.task.handsMinutes > 0 { handsFreeAt = max(handsFreeAt, placement.handsEnd) }
            guard placement.end > time else { continue }
            switch placement.task.station {
            case .burner:
                if let slot = burnersFreeAt.indices.min(by: { burnersFreeAt[$0] < burnersFreeAt[$1] }) {
                    burnersFreeAt[slot] = max(burnersFreeAt[slot], placement.end)
                }
            case .oven:
                if !ovenLoads.isEmpty {
                    ovenLoads[ovenIndex(for: placement.task, at: time) ?? 0].append(placement)
                }
            case nil:
                break
            }
        }

        /// The unstarted steps that have to begin by a moment because a
        /// predecessor with a `maxWait` has started, with that moment —
        /// while it has not passed. Once one follow-up has taken the
        /// result, the predecessor binds no other.
        func deadlines() -> [String: Int] {
            var result = [String: Int]()
            for id in remaining {
                guard let task = taskByID[id] else { continue }
                let moments = task.after.compactMap { before -> Int? in
                    guard let placement = placements[before], let allowed = placement.task.maxWait else { return nil }
                    if (dependents[before] ?? []).contains(where: { $0 != id && placements[$0] != nil }) { return nil }
                    return placement.end + allowed
                }
                if let moment = moments.min(), moment >= time { result[id] = moment }
            }
            return result
        }

        /// The meals as far as they are known: placed, or about to begin
        /// because everything they wait for is placed.
        func meals() -> [(start: Int, end: Int)] {
            table.compactMap { id -> (start: Int, end: Int)? in
                if let placement = placements[id] { return (placement.start, placement.end) }
                guard remaining.contains(id), let task = taskByID[id] else { return nil }
                let ends = task.after.compactMap { placements[$0]?.end }
                guard ends.count == task.after.count else { return nil }
                let start = max(ends.max() ?? time, notBefore[id] ?? 0, time)
                return (start, start + task.minutes)
            }
        }

        var guardCounter = 0
        while !remaining.isEmpty {
            guardCounter += 1
            if guardCounter > tasks.count * 4 + 100_000 { throw KitchenSchedulingError.cycle }

            let ready = order.filter { task in
                remaining.contains(task.id)
                    && (notBefore[task.id] ?? 0) <= time
                    && task.after.allSatisfy { placements[$0].map { $0.end <= time } ?? false }
            }.sorted(by: priority)

            let due = deadlines()
            let atTable = table.isEmpty ? [] : meals()
            var startedOne = false
            // The steps not yet ready whose predecessors are all placed,
            // with the minute they become ready — for the look-ahead.
            var soonReady = [(task: KitchenTask, at: Int)]()
            if lookAhead {
                for task in order where remaining.contains(task.id) && task.handsMinutes > 0 {
                    let ends = task.after.compactMap { placements[$0]?.end }
                    guard ends.count == task.after.count else { continue }
                    let at = max(ends.max() ?? time, notBefore[task.id] ?? 0)
                    if at > time { soonReady.append((task, at)) }
                }
            }
            for task in ready {
                if task.handsMinutes > 0, handsFreeAt > time { continue }
                // While the cook is at the table, only what belongs right
                // before serving gets done.
                if task.handsMinutes > 0, !fresh.contains(task.id),
                   atTable.contains(where: { time < $0.end && time + task.handsMinutes > $0.start }) {
                    continue
                }
                if lookAhead, task.handsMinutes > 0,
                   soonReady.contains(where: { (tail[$0.task.id] ?? 0) > (tail[task.id] ?? 0) && $0.at < time + task.handsMinutes }) {
                    continue
                }
                // Hands-on work may not run past the moment a follow-up is
                // due, unless the follow-up is this step or waits for it.
                if task.handsMinutes > 0, due.contains(where: { urgent, moment in
                    urgent != task.id && !(ancestors[urgent]?.contains(task.id) ?? false) && time + task.handsMinutes > moment
                }) { continue }
                var stationIndex: Int?
                switch task.station {
                case .burner:
                    guard let index = burnersFreeAt.firstIndex(where: { $0 <= time }) else { continue }
                    stationIndex = index
                case .oven:
                    guard let index = ovenIndex(for: task, at: time) else { continue }
                    stationIndex = index
                case nil:
                    break
                }
                let placement = KitchenPlacement(task: task, start: time)
                placements[task.id] = placement
                remaining.remove(task.id)
                if task.handsMinutes > 0 { handsFreeAt = placement.handsEnd }
                switch task.station {
                case .burner: if let index = stationIndex { burnersFreeAt[index] = placement.end }
                case .oven: if let index = stationIndex { ovenLoads[index].append(placement) }
                case nil: break
                }
                startedOne = true
                // Hands or a station changed; look at the list afresh.
                break
            }
            if startedOne { continue }

            // Nothing can start now: move to the next moment something frees up.
            var events = [Int]()
            if handsFreeAt > time { events.append(handsFreeAt) }
            events += burnersFreeAt.filter { $0 > time }
            events += placements.values.map(\.end).filter { $0 > time }
            // A moment that passes frees the hands again.
            events += due.values.map { $0 + 1 }
            events += notBefore.values.filter { $0 > time }
            events += atTable.map(\.end).filter { $0 > time }
            guard let next = events.min() else {
                // Only dependencies are open and none ends later: impossible
                // after the cycle check, kept so the loop cannot spin.
                throw KitchenSchedulingError.cycle
            }
            time = next
        }

        return order.compactMap { placements[$0.id] }
        }
    }

    private static func checkIDs(_ tasks: [KitchenTask]) throws {
        var byID = [String: KitchenTask]()
        for task in tasks {
            if byID[task.id] != nil { throw KitchenSchedulingError.duplicateTask(task.id) }
            byID[task.id] = task
        }
        for task in tasks {
            for dependency in task.after where byID[dependency] == nil {
                throw KitchenSchedulingError.unknownDependency(task: task.id, dependency: dependency)
            }
        }
    }

    /// Kahn's algorithm; the input order breaks ties, so the result is
    /// stable for equal recipes.
    private static func topologicalOrder(_ tasks: [KitchenTask]) throws -> [KitchenTask] {
        var open = Dictionary(uniqueKeysWithValues: tasks.map { ($0.id, Set($0.after)) })
        var order = [KitchenTask]()
        while order.count < tasks.count {
            guard let next = tasks.first(where: { open[$0.id]?.isEmpty == true }) else {
                throw KitchenSchedulingError.cycle
            }
            order.append(next)
            open[next.id] = nil
            for id in open.keys { open[id]?.remove(next.id) }
        }
        return order
    }
}
