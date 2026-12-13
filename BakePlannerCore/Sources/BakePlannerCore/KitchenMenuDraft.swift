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
        /// The chosen dish's id; empty until one is chosen.
        public var dishID: String
        /// The typed label; empty takes the default ("Vorspeise", …).
        public var label: String
        public var gapAfterMinutes: Int

        public init(id: UUID = UUID(), dishID: String = "", label: String = "", gapAfterMinutes: Int = 0) {
            self.id = id
            self.dishID = dishID
            self.label = label
            self.gapAfterMinutes = gapAfterMinutes
        }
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

    /// The courses with the dishes they name, in order; nil while a course
    /// has no dish (or one that no longer exists). `label` gives the
    /// default label for a place, `dish` resolves a dish id.
    public func menuCourses(label: (Int) -> String, dish: (String) -> KitchenDish?) -> [KitchenMenuCourse]? {
        var result: [KitchenMenuCourse] = []
        for (index, course) in courses.enumerated() {
            guard let found = dish(course.dishID) else { return nil }
            let typed = course.label.trimmingCharacters(in: .whitespaces)
            result.append(KitchenMenuCourse(dish: found, label: typed.isEmpty ? label(index) : typed,
                                            gapAfterMinutes: course.gapAfterMinutes))
        }
        return result
    }

    /// What the plan depends on: the dishes and the gaps, not the labels.
    public var planKey: String {
        courses.map(\.dishID).joined(separator: ",") + "|" + courses.map { String($0.gapAfterMinutes) }.joined(separator: ",")
    }
}
