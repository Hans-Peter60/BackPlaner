//
//  KitchenMenuDraft.swift
//  BakePlannerCore
//
//  The courses of a menu while it is put together (CookPlanner's menu
//  composer): two to five courses, each with its dish, its label and the
//  minutes until the next one. Courses are reached by id, never by index —
//  on Android, Compose draws a removed course once more, and an index then
//  points past the end. An id that is gone changes nothing.
//

import Foundation

public struct KitchenMenuDraft: Equatable, Sendable {

    public struct Course: Identifiable, Equatable, Sendable {
        public let id: UUID
        /// The chosen whole dish's id; empty when the course is made of
        /// components only, or until something is chosen.
        public var dishID: String
        /// Components of any dishes on the same plate as the dish — the
        /// roast of one, the dumplings of another, the sauce of a third.
        public var parts: [KitchenComponentRef]
        /// The typed label; empty takes the default ("Vorspeise", …).
        public var label: String
        public var gapAfterMinutes: Int

        public init(id: UUID = UUID(), dishID: String = "", parts: [KitchenComponentRef] = [], label: String = "",
                    gapAfterMinutes: Int = 0) {
            self.id = id
            self.dishID = dishID
            self.parts = parts
            self.label = label
            self.gapAfterMinutes = gapAfterMinutes
        }

        /// Whether nothing is chosen for the course yet.
        public var isEmpty: Bool { dishID.isEmpty && parts.isEmpty }
    }

    public static let minimumCourses = 2
    public static let maximumCourses = 5
    public static let gapRange = 0...90

    public private(set) var courses: [Course]

    /// Starter and main, the main 20 minutes after the starter.
    public init() {
        courses = [Course(gapAfterMinutes: 20), Course()]
    }

    public init(courses: [Course]) {
        self.courses = courses
    }

    public var canAddCourse: Bool { courses.count < Self.maximumCourses }
    public var canRemoveCourse: Bool { courses.count > Self.minimumCourses }

    public func course(_ id: UUID) -> Course? {
        courses.first { $0.id == id }
    }

    /// The course's place, from 0; nil once it is gone.
    public func index(of id: UUID) -> Int? {
        courses.firstIndex { $0.id == id }
    }

    /// Whether the course is the last one (its gap is not asked for).
    public func isLast(_ id: UUID) -> Bool {
        courses.last?.id == id
    }

    /// A new course at the end, no dish yet; nil when there are five.
    @discardableResult
    public mutating func addCourse() -> UUID? {
        guard canAddCourse else { return nil }
        let course = Course()
        courses.append(course)
        return course.id
    }

    /// Removes the course, never below two.
    public mutating func removeCourse(_ id: UUID) {
        guard canRemoveCourse else { return }
        courses.removeAll { $0.id == id }
    }

    /// Changes the course; the gap stays within 0–90 minutes.
    public mutating func updateCourse(_ id: UUID, _ change: (inout Course) -> Void) {
        guard let index = index(of: id) else { return }
        change(&courses[index])
        courses[index].gapAfterMinutes = min(max(courses[index].gapAfterMinutes, Self.gapRange.lowerBound),
                                             Self.gapRange.upperBound)
    }

    /// Adds a component to the course; one already there is not added twice.
    public mutating func addPart(_ ref: KitchenComponentRef, to id: UUID) {
        updateCourse(id) { course in
            if !course.parts.contains(ref) { course.parts.append(ref) }
        }
    }

    public mutating func removePart(_ ref: KitchenComponentRef, from id: UUID) {
        updateCourse(id) { $0.parts.removeAll { $0 == ref } }
    }

    /// The courses with what they name, in order; nil while a course has
    /// nothing chosen, or names a dish or component that no longer exists.
    /// `label` gives the default label for a place, `dish` resolves a dish
    /// id (already at the portions to cook), `plateTitle` words the step
    /// that puts the parts of one course on the plate; nil takes the
    /// course's label.
    public func menuCourses(label: (Int) -> String, dish: (String) -> KitchenDish?,
                            plateTitle: ((String) -> String)? = nil) -> [KitchenMenuCourse]? {
        var result: [KitchenMenuCourse] = []
        for (index, course) in courses.enumerated() {
            guard !course.isEmpty else { return nil }
            let typed = course.label.trimmingCharacters(in: .whitespaces)
            let courseLabel = typed.isEmpty ? label(index) : typed
            var pieces: [KitchenDish] = []
            if !course.dishID.isEmpty {
                guard let whole = dish(course.dishID) else { return nil }
                pieces.append(whole)
            }
            // The components of one dish are taken together, in the order
            // they were first chosen; a component of the whole dish already
            // on the plate adds nothing.
            var dishOrder: [String] = []
            for ref in course.parts where ref.dishID != course.dishID && !dishOrder.contains(ref.dishID) {
                dishOrder.append(ref.dishID)
            }
            for dishID in dishOrder {
                guard let source = dish(dishID),
                      let slice = KitchenComponents.slice(course.parts.filter { $0.dishID == dishID }.map(\.component),
                                                          of: source) else { return nil }
                pieces.append(slice)
            }
            guard !pieces.isEmpty else { return nil }
            let courseDish = KitchenMenu.course(name: courseLabel, parts: pieces,
                                                plateTitle: plateTitle?(courseLabel) ?? courseLabel)
            result.append(KitchenMenuCourse(dish: courseDish, label: courseLabel, gapAfterMinutes: course.gapAfterMinutes))
        }
        return result
    }

    /// What the plan depends on: the dishes, components and gaps, not the
    /// labels.
    public var planKey: String {
        courses.map { course in
            ([course.dishID] + course.parts.map { $0.dishID + ":" + $0.component }).joined(separator: "+")
        }.joined(separator: ",") + "|" + courses.map { String($0.gapAfterMinutes) }.joined(separator: ",")
    }
}
