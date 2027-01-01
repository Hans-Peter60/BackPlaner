import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: the plan as a timeline")
struct KitchenTimelineLayoutTests {

    private func placement(_ id: String, _ component: String, _ start: Int, _ end: Int) -> KitchenPlacement {
        KitchenPlacement(task: KitchenTask(id: id, name: id, component: component, hands: end - start),
                         start: start, handsEnd: end, end: end)
    }

    @Test("Overlapping steps share their lane side by side, a lone step keeps the width")
    func tracks() {
        let bars = KitchenTimelineLayout.bars(for: [
            placement("sauce", "A", 0, 20), placement("cut", "A", 2, 6), placement("plate", "A", 25, 28),
            placement("herbs", "A", 8, 12),
        ])
        let byID = Dictionary(uniqueKeysWithValues: bars.map { ($0.id, $0) })
        #expect(byID["sauce"]?.track == 0 && byID["sauce"]?.tracks == 2)
        #expect(byID["cut"]?.track == 1 && byID["cut"]?.tracks == 2)
        #expect(byID["herbs"]?.track == 1)
        #expect(byID["plate"]?.track == 0 && byID["plate"]?.tracks == 1)
    }

    @Test("Lanes follow the dish's components, steps without one come last")
    func lanes() throws {
        let tasks = [KitchenTask(id: "a", name: "a", component: "Fisch", hands: 5),
                     KitchenTask(id: "b", name: "b", component: "Sauce", hands: 5),
                     KitchenTask(id: "c", name: "c", hands: 3)]
        let schedule = try KitchenScheduler.schedule(tasks, kitchen: Kitchen(), budget: 30)
        let layout = KitchenTimelineLayout(schedule: schedule, components: ["Sauce", "Fisch"])
        #expect(layout.lanes.map(\.component) == ["Sauce", "Fisch", ""])
        #expect(layout.makespan == schedule.makespan)
        #expect(layout.ticks(every: 5).first == 0 && layout.ticks(every: 5).last == schedule.makespan)
    }
}

@Suite("CookPlanner timeline: long waits collapsed")
struct KitchenTimelineGapTests {

    /// Beans soaking overnight, then cooked in their sauce.
    private func beans() throws -> KitchenSchedule {
        try KitchenScheduler.schedule([
            KitchenTask(id: "a", name: "Bohnen einweichen", component: "Bohnen", hands: 2, unattended: 720),
            KitchenTask(id: "b", name: "Bohnen kochen", component: "Bohnen", hands: 2, unattended: 60, station: .burner, after: ["a"]),
            KitchenTask(id: "c", name: "Zwiebeln schneiden", component: "Sauce", hands: 5)
        ])
    }

    @Test("Twelve hours without a step boundary shrink to a band, the edges stay")
    func soaking() throws {
        let schedule = try beans()
        let layout = KitchenTimelineLayout(schedule: schedule, components: ["Bohnen", "Sauce"])
        #expect(layout.gaps.count == 1)
        let gap = try #require(layout.gaps.first)
        // The soak's hands end at 2 (or 7 behind the onions); the next boundary is its end.
        let soakEnd = try #require(schedule.placement(of: "a")).end
        #expect(gap.end == soakEnd - KitchenTimelineLayout.gapEdge)
        #expect(gap.length == KitchenTimelineLayout.gapLength)
        #expect(layout.axisLength == Double(schedule.makespan - gap.minutes) + gap.length)
        #expect(layout.axisLength < 120)
        // Linear before and after, the band in between.
        #expect(layout.position(Double(gap.start)) == gap.position)
        #expect(layout.position(Double(gap.end)) == gap.position + gap.length)
        #expect(layout.position(Double(schedule.makespan)) == layout.axisLength)
        #expect(layout.position(1) == 1)
        #expect(layout.ticks(every: 5).allSatisfy { !layout.isInGap($0) })
        #expect(layout.ticks(every: 5).last == schedule.makespan)
    }

    @Test("A plan without long waits keeps its minutes")
    func noGap() throws {
        let schedule = try KitchenScheduler.schedule(KitchenSampleDishes.haehnchen.tasks)
        let layout = KitchenTimelineLayout(schedule: schedule, components: KitchenSampleDishes.haehnchen.components)
        #expect(layout.gaps.isEmpty)
        #expect(layout.axisLength == Double(schedule.makespan))
        #expect(layout.position(17) == 17)
    }

    @Test("Axis labels in minutes, then hours")
    func labels() {
        #expect(KitchenTimelineLayout.minuteLabel(45) == "45′")
        #expect(KitchenTimelineLayout.minuteLabel(60) == "1h")
        #expect(KitchenTimelineLayout.minuteLabel(735) == "12h15")
        #expect(KitchenTimelineLayout.minuteLabel(125) == "2h05")
        #expect(KitchenTimelineLayout.durationLabel(690) == "11:30 h")
        #expect(KitchenTimelineLayout.durationLabel(125) == "2:05 h")
    }
}
