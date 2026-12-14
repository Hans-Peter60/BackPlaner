//
//  KitchenMenuDraftTests.swift
//  BakePlannerCoreTests
//
//  Putting a menu together in CookPlanner: adding, changing and removing
//  courses by id, the limits of two and five courses, ids that are gone,
//  and the courses handed to KitchenMenu.combined.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner menu composer: add, change, remove courses")
struct KitchenMenuDraftTests {

    private let dishes: [String: KitchenDish] = [
        "s": KitchenDish(id: "s", name: "Salat", tasks: [KitchenTask(id: "wash", name: "Waschen", component: "", hands: 4)]),
        "m": KitchenDish(id: "m", name: "Pasta", tasks: [KitchenTask(id: "boil", name: "Kochen", component: "", hands: 2)]),
        "d": KitchenDish(id: "d", name: "Creme", tasks: [KitchenTask(id: "whip", name: "Schlagen", component: "", hands: 3)]),
    ]

    private func label(_ index: Int) -> String { ["Vorspeise", "Hauptgang", "Dessert"].indices.contains(index) ? ["Vorspeise", "Hauptgang", "Dessert"][index] : "\(index + 1). Gang" }

    @Test("A new menu has a starter and a main, 20 minutes apart, no dishes yet")
    func start() {
        let draft = KitchenMenuDraft()
        #expect(draft.courses.count == 2)
        #expect(draft.courses.map(\.gapAfterMinutes) == [20, 0])
        #expect(draft.courses.allSatisfy { $0.dishID.isEmpty && $0.label.isEmpty })
        #expect(draft.canAddCourse)
        #expect(!draft.canRemoveCourse)
        #expect(draft.menuCourses(label: label) { dishes[$0] } == nil)
    }

    @Test("Courses are added up to five, each at the end with its own id")
    func addUpToFive() {
        var draft = KitchenMenuDraft()
        var added: [UUID] = []
        while let id = draft.addCourse() { added.append(id) }
        #expect(added.count == 3)
        #expect(draft.courses.count == KitchenMenuDraft.maximumCourses)
        #expect(Array(draft.courses.suffix(3).map(\.id)) == added)
        #expect(Set(draft.courses.map(\.id)).count == 5)
        #expect(!draft.canAddCourse)
        let more = draft.addCourse()
        #expect(more == nil)
        #expect(draft.courses.count == 5)
    }

    @Test("Dish, label and gap change by id; the gap stays within 0–90 minutes")
    func update() throws {
        var draft = KitchenMenuDraft()
        let first = draft.courses[0].id
        let second = draft.courses[1].id
        draft.updateCourse(first) { $0.dishID = "s"; $0.label = "Salat vorweg"; $0.gapAfterMinutes = 25 }
        draft.updateCourse(second) { $0.dishID = "m" }
        #expect(draft.course(first)?.dishID == "s")
        #expect(draft.course(first)?.label == "Salat vorweg")
        #expect(draft.course(first)?.gapAfterMinutes == 25)
        #expect(draft.course(second)?.dishID == "m")
        draft.updateCourse(first) { $0.gapAfterMinutes = 500 }
        #expect(draft.course(first)?.gapAfterMinutes == 90)
        draft.updateCourse(first) { $0.gapAfterMinutes = -5 }
        #expect(draft.course(first)?.gapAfterMinutes == 0)
    }

    @Test("Removing the first, a middle and the last course; never below two",
          arguments: [0, 2, 3])
    func remove(place: Int) {
        var draft = KitchenMenuDraft()
        draft.addCourse()
        draft.addCourse()
        let ids = draft.courses.map(\.id)
        draft.removeCourse(ids[place])
        #expect(draft.courses.map(\.id) == ids.filter { $0 != ids[place] })
        #expect(draft.course(ids[place]) == nil)
        #expect(draft.index(of: ids[place]) == nil)
    }

    @Test("The last two courses stay")
    func keepTwo() {
        var draft = KitchenMenuDraft()
        draft.addCourse()
        for id in draft.courses.map(\.id) { draft.removeCourse(id) }
        #expect(draft.courses.count == 2)
        #expect(!draft.canRemoveCourse)
    }

    @Test("A course that is gone changes nothing")
    func stale() {
        var draft = KitchenMenuDraft()
        let extra = draft.addCourse()!
        draft.removeCourse(extra)
        let before = draft
        draft.updateCourse(extra) { $0.dishID = "d" }
        draft.removeCourse(extra)
        #expect(draft == before)
        #expect(!draft.isLast(extra))
    }

    @Test("The last course is known; after removing it, the one before is last")
    func last() {
        var draft = KitchenMenuDraft()
        let third = draft.addCourse()!
        #expect(draft.isLast(third))
        #expect(!draft.isLast(draft.courses[1].id))
        draft.removeCourse(third)
        #expect(draft.isLast(draft.courses[1].id))
    }

    @Test("With every course chosen, the courses go to the plan with typed or default labels")
    func menuCourses() throws {
        var draft = KitchenMenuDraft()
        let dessert = draft.addCourse()!
        draft.updateCourse(draft.courses[0].id) { $0.dishID = "s" }
        draft.updateCourse(draft.courses[1].id) { $0.dishID = "m"; $0.label = "  Pasta-Gang " ; $0.gapAfterMinutes = 15 }
        #expect(draft.menuCourses(label: label) { dishes[$0] } == nil)
        draft.updateCourse(dessert) { $0.dishID = "d" }
        let courses = try #require(draft.menuCourses(label: label) { dishes[$0] })
        #expect(courses.map(\.dish.id) == ["s", "m", "d"])
        #expect(courses.map(\.label) == ["Vorspeise", "Pasta-Gang", "Dessert"])
        #expect(courses.map(\.gapAfterMinutes) == [20, 15, 0])
        let menu = KitchenMenu.combined(name: "Abend", courses: courses, id: "menu") { "\($0) servieren" }
        #expect(menu.consistent() == menu)
    }

    @Test("A dish that no longer exists leaves the menu without a plan")
    func missingDish() {
        var draft = KitchenMenuDraft()
        draft.updateCourse(draft.courses[0].id) { $0.dishID = "s" }
        draft.updateCourse(draft.courses[1].id) { $0.dishID = "deleted" }
        #expect(draft.menuCourses(label: label) { dishes[$0] } == nil)
    }

    @Test("The plan key follows dishes and gaps, not labels")
    func planKey() {
        var draft = KitchenMenuDraft()
        let before = draft.planKey
        draft.updateCourse(draft.courses[0].id) { $0.label = "Suppe" }
        #expect(draft.planKey == before)
        draft.updateCourse(draft.courses[0].id) { $0.dishID = "s" }
        #expect(draft.planKey != before)
        let withDish = draft.planKey
        draft.updateCourse(draft.courses[0].id) { $0.gapAfterMinutes = 30 }
        #expect(draft.planKey != withDish)
    }
}
