//
//  KitchenTimelineLayout.swift
//  BakePlannerCore
//
//  A CookPlanner plan laid out as a timeline: one lane per component, a bar
//  per step from its start to its end. Steps of one component that run at
//  the same time — the sauce reducing while the shallots are cut — share
//  the lane side by side: each bar gets a track within the group of bars
//  that overlap it, so a lone bar keeps the whole width.
//
//  The axis runs in minutes, but a long stretch in which no step begins or
//  ends — beans soaking for twelve hours — is collapsed as BakePlanner's
//  timeline collapses the night (PlanTimelineScale): its first and last
//  quarter of an hour stay at full scale, the middle becomes a band of a
//  few minutes' room that says how long it is.
//

import Foundation

public struct KitchenTimelineLayout: Equatable, Sendable {

    public struct Bar: Identifiable, Equatable, Sendable {
        public let placement: KitchenPlacement
        /// Its column within the lane, from 0.
        public let track: Int
        /// How many columns the overlapping group it belongs to needs.
        public let tracks: Int
        public var id: String { placement.id }
    }

    public struct Lane: Identifiable, Equatable, Sendable {
        /// The component; empty for the steps without one.
        public let component: String
        public let bars: [Bar]
        public var id: String { component }
    }

    /// A collapsed stretch: the minutes it covers and where it lies on
    /// the axis, in axis minutes.
    public struct Gap: Equatable, Sendable {
        public let start: Int
        public let end: Int
        public let position: Double
        public let length: Double
        public var minutes: Int { end - start }
    }

    public let lanes: [Lane]
    /// The plan's length in minutes, the end of the time axis.
    public let makespan: Int
    public let gaps: [Gap]
    /// The axis length in axis minutes: the makespan, less what the gaps
    /// collapse.
    public let axisLength: Double

    /// A stretch without a step boundary longer than this is collapsed.
    public static let gapThreshold = 120
    /// Minutes at either end of a collapsed stretch kept at full scale.
    public static let gapEdge = 15
    /// The room the collapsed middle takes, in axis minutes.
    public static let gapLength: Double = 4

    /// The lanes in the dish's order of components, then any the plan has
    /// beyond them, then the steps without a component.
    public init(schedule: KitchenSchedule, components: [String]) {
        var order = components
        for placement in schedule.placements where !order.contains(placement.task.component) {
            if !placement.task.component.isEmpty { order.append(placement.task.component) }
        }
        if schedule.placements.contains(where: { $0.task.component.isEmpty }) { order.append("") }
        lanes = order.compactMap { component in
            let placements = schedule.placements.filter { $0.task.component == component }
            return placements.isEmpty ? nil : Lane(component: component, bars: Self.bars(for: placements))
        }
        makespan = schedule.makespan
        let boundaries = Set([0, schedule.makespan] + schedule.placements.flatMap { [$0.start, $0.handsEnd, $0.end] }).sorted()
        var gaps: [Gap] = []
        var position = 0.0
        for (from, to) in zip(boundaries, boundaries.dropFirst()) {
            if to - from > Self.gapThreshold, to - from > 2 * Self.gapEdge {
                position += Double(Self.gapEdge)
                gaps.append(Gap(start: from + Self.gapEdge, end: to - Self.gapEdge, position: position, length: Self.gapLength))
                position += Self.gapLength + Double(Self.gapEdge)
            } else {
                position += Double(to - from)
            }
        }
        self.gaps = gaps
        axisLength = gaps.isEmpty ? Double(schedule.makespan) : position
    }

    /// Where `minute` lies on the axis, in axis minutes: linear outside the
    /// gaps, squeezed into the band inside one.
    public func position(_ minute: Double) -> Double {
        var collapsed = 0.0
        for gap in gaps {
            let start = Double(gap.start), end = Double(gap.end)
            if minute <= start { break }
            if minute < end {
                return start - collapsed + (minute - start) / (end - start) * gap.length
            }
            collapsed += end - start - gap.length
        }
        return minute - collapsed
    }

    /// Whether `minute` lies inside a collapsed stretch.
    public func isInGap(_ minute: Int) -> Bool {
        gaps.contains { $0.start < minute && minute < $0.end }
    }

    /// A minute for the axis: "45′" within the first hour, "12h15" beyond.
    public static func minuteLabel(_ minute: Int) -> String {
        guard minute >= 60 else { return "\(minute)′" }
        let rest = minute % 60
        return rest == 0 ? "\(minute / 60)h" : "\(minute / 60)h" + (rest < 10 ? "0" : "") + "\(rest)"
    }

    /// How long a gap is, for its band: "11:30 h".
    public static func durationLabel(_ minutes: Int) -> String {
        let rest = minutes % 60
        return "\(minutes / 60):" + (rest < 10 ? "0" : "") + "\(rest) h"
    }

    /// Tracks by first fit, groups by overlap: a group ends where no bar of
    /// it reaches past the next start.
    static func bars(for placements: [KitchenPlacement]) -> [Bar] {
        let sorted = placements.sorted { ($0.start, -$0.end, $0.id) < ($1.start, -$1.end, $1.id) }
        var result: [Bar] = []
        var group: [(placement: KitchenPlacement, track: Int)] = []
        var trackEnds: [Int] = []
        var groupEnd = Int.min

        func closeGroup() {
            let count = max(1, trackEnds.count)
            result += group.map { Bar(placement: $0.placement, track: $0.track, tracks: count) }
            group = []
            trackEnds = []
        }

        for placement in sorted {
            // A bar of no length still needs a minute to be seen.
            let end = max(placement.end, placement.start + 1)
            if !group.isEmpty && placement.start >= groupEnd { closeGroup() }
            if let free = trackEnds.firstIndex(where: { $0 <= placement.start }) {
                trackEnds[free] = end
                group.append((placement, free))
            } else {
                trackEnds.append(end)
                group.append((placement, trackEnds.count - 1))
            }
            groupEnd = group.count == 1 ? end : max(groupEnd, end)
        }
        if !group.isEmpty { closeGroup() }
        return result
    }

    /// The minutes the axis labels: every `step` minutes, and the end;
    /// none inside a gap.
    public func ticks(every step: Int) -> [Int] {
        guard step > 0 else { return [0, makespan] }
        var ticks = Array(stride(from: 0, through: makespan, by: step)).filter { !isInGap($0) }
        if ticks.last != makespan { ticks.append(makespan) }
        return ticks
    }
}
