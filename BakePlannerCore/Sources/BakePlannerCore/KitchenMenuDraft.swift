//
//  KitchenMenuDraft.swift
//  BakePlannerCore
//
//  The courses of a menu while it is put together (CookPlanner's menu
//  composer): two to eight courses, each with its dish, its kind
//  (starter, soup, cheese, …), an optional typed label and the minutes
//  until the next one. Courses are reached by id, never by index —
//  on Android, Compose draws a removed course once more, and an index then
//  points past the end. An id that is gone changes nothing.
//

import Foundation

/// How a menu was put together, kept with the dish it became (in the
/// store, the .cookplanner file and the iCloud record) so the composer can
/// open it again: per course the whole dish, the components of other
/// dishes, the kind, the typed label and the gap. Dishes and components
/// are named by reference; reopening takes them as they are then.
public struct KitchenMenuRecipe: Codable, Equatable, Sendable {

    public struct Course: Codable, Equatable, Sendable {
        /// The whole dish's id; empty for a course of components only.
        public var dishID: String
        public var parts: [KitchenComponentRef]
        /// The kind's raw value; one a later version adds reads as none.
        public var kind: String?
        public var label: String
        public var gapAfterMinutes: Int

        public init(dishID: String, parts: [KitchenComponentRef], kind: String?, label: String, gapAfterMinutes: Int) {
            self.dishID = dishID
            self.parts = parts
            self.kind = kind
            self.label = label
            self.gapAfterMinutes = gapAfterMinutes
        }
    }

    public var courses: [Course]
    /// Whether the cook eats along: the work is done ahead as far as it
    /// keeps, so little is left for the time at the table. Nil (left out
    /// of the file) when not.
    public var hostEats: Bool?

    public init(courses: [Course], hostEats: Bool? = nil) {
        self.courses = courses
        self.hostEats = hostEats == true ? true : nil
    }
}

public struct KitchenMenuDraft: Equatable, Sendable {

    public struct Course: Identifiable, Equatable, Sendable {
        public let id: UUID
        /// The chosen whole dish's id; empty when the course is made of
        /// components only, or until something is chosen.
        public var dishID: String
        /// Components of any dishes on the same plate as the dish — the
        /// roast of one, the dumplings of another, the sauce of a third.
        public var parts: [KitchenComponentRef]
        /// What the course is in a classic menu; nil for a course of the
        /// cook's own, which is called by its place ("4. Gang").
        public var kind: KitchenCourseKind?
        /// The typed label; empty takes the kind's name, else the default.
        public var label: String
        public var gapAfterMinutes: Int

        public init(id: UUID = UUID(), dishID: String = "", parts: [KitchenComponentRef] = [],
                    kind: KitchenCourseKind? = nil, label: String = "", gapAfterMinutes: Int = 0) {
            self.id = id
            self.dishID = dishID
            self.parts = parts
            self.kind = kind
            self.label = label
            self.gapAfterMinutes = gapAfterMinutes
        }

        /// Whether nothing is chosen for the course yet.
        public var isEmpty: Bool { dishID.isEmpty && parts.isEmpty }
    }

    /// The course's name: what was typed, else its kind's name, else its
    /// place. `kindName` and `placeName` give the localized words.
    public func label(of id: UUID, kindName: (KitchenCourseKind) -> String, placeName: (Int) -> String) -> String {
        guard let index = index(of: id) else { return "" }
        let course = courses[index]
        let typed = course.label.trimmingCharacters(in: .whitespaces)
        if !typed.isEmpty { return typed }
        if let kind = course.kind { return kindName(kind) }
        return placeName(index)
    }

    public static let minimumCourses = 2
    public static let maximumCourses = 8
    public static let gapRange = 0...90
    /// The gap a course gets when it is put between two others.
    public static let insertedGapMinutes = 15

    public private(set) var courses: [Course]
    /// Whether the cook eats along (KitchenMenuRecipe.hostEats).
    public var hostEats = false

    /// Starter and main, the main 20 minutes after the starter.
    public init() {
        courses = [Course(kind: .starter, gapAfterMinutes: 20), Course(kind: .main)]
    }

    public init(courses: [Course], hostEats: Bool = false) {
        self.courses = courses
        self.hostEats = hostEats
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

    /// A new course at the end, no dish yet; nil when there are eight.
    @discardableResult
    public mutating func addCourse() -> UUID? {
        guard canAddCourse else { return nil }
        let course = Course()
        courses.append(course)
        return course.id
    }

    /// A new course of `kind`, put where a classic menu serves it: before
    /// the first course that comes later in the menu (cheese before the
    /// dessert, soup after the starter). Courses of the cook's own kind
    /// stay where they are and are passed over. Put between two courses it
    /// comes 15 minutes before the next; put last, the course before it
    /// gets those 15 minutes if it had none. Nil when there are eight.
    @discardableResult
    public mutating func addCourse(_ kind: KitchenCourseKind) -> UUID? {
        guard canAddCourse else { return nil }
        var course = Course(kind: kind)
        let place = courses.firstIndex { other in
            guard let otherKind = other.kind else { return false }
            return otherKind.order > kind.order
        } ?? courses.endIndex
        if place < courses.endIndex {
            course.gapAfterMinutes = Self.insertedGapMinutes
        } else if let last = courses.indices.last, courses[last].gapAfterMinutes == 0 {
            courses[last].gapAfterMinutes = Self.insertedGapMinutes
        }
        courses.insert(course, at: place)
        return course.id
    }

    /// The kinds a classic menu still lacks, in menu order: what the
    /// composer offers to add.
    public var missingKinds: [KitchenCourseKind] {
        let used = Set(courses.compactMap(\.kind))
        return KitchenCourseKind.allCases.filter { !used.contains($0) }
    }

    public func canMove(_ id: UUID, by offset: Int) -> Bool {
        guard let index = index(of: id) else { return false }
        return courses.indices.contains(index + offset)
    }

    /// Moves the course up (-1) or down (+1). The gaps stay with their
    /// places, so the last course still has none to ask for.
    public mutating func moveCourse(_ id: UUID, by offset: Int) {
        guard canMove(id, by: offset), let index = index(of: id) else { return }
        let gaps = courses.map(\.gapAfterMinutes)
        courses.swapAt(index, index + offset)
        for place in courses.indices { courses[place].gapAfterMinutes = gaps[place] }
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

    /// The courses as they are kept with the menu.
    public var recipe: KitchenMenuRecipe {
        KitchenMenuRecipe(courses: courses.map { course in
            KitchenMenuRecipe.Course(dishID: course.dishID, parts: course.parts, kind: course.kind?.rawValue,
                                     label: course.label, gapAfterMinutes: course.gapAfterMinutes)
        }, hostEats: hostEats)
    }

    /// A kept menu opened again in the composer, with `dish` resolving
    /// the dishes there are now. A dish that is gone leaves its course,
    /// a component no longer in its dish leaves its part; `dropped` counts
    /// both, so the composer can say so. A course left with nothing waits
    /// for a new choice; the course count is held to two to eight, gaps to
    /// 0–90 minutes.
    public static func reopened(_ recipe: KitchenMenuRecipe,
                                dish: (String) -> KitchenDish?) -> (draft: KitchenMenuDraft, dropped: Int) {
        var dropped = 0
        var courses: [Course] = recipe.courses.prefix(maximumCourses).map { kept in
            var dishID = kept.dishID
            if !dishID.isEmpty, dish(dishID) == nil {
                dishID = ""
                dropped += 1
            }
            var parts: [KitchenComponentRef] = []
            for ref in kept.parts where !parts.contains(ref) {
                if let source = dish(ref.dishID), source.components.contains(ref.component) {
                    parts.append(ref)
                } else {
                    dropped += 1
                }
            }
            return Course(dishID: dishID, parts: parts, kind: kept.kind.flatMap(KitchenCourseKind.init(rawValue:)),
                          label: kept.label,
                          gapAfterMinutes: min(max(kept.gapAfterMinutes, gapRange.lowerBound), gapRange.upperBound))
        }
        while courses.count < minimumCourses { courses.append(Course()) }
        return (KitchenMenuDraft(courses: courses, hostEats: recipe.hostEats == true), dropped)
    }

    /// What the plan depends on: the dishes, components, gaps and whether
    /// the cook eats along, not the labels.
    public var planKey: String {
        courses.map { course in
            ([course.dishID] + course.parts.map { $0.dishID + ":" + $0.component }).joined(separator: "+")
        }.joined(separator: ",") + "|" + courses.map { String($0.gapAfterMinutes) }.joined(separator: ",")
            + (hostEats ? "|host" : "")
    }
}
