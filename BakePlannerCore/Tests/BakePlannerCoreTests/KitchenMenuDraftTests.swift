//
//  KitchenMenuDraftTests.swift
//  BakePlannerCoreTests
//
//  Putting a menu together in CookPlanner: adding, changing and removing
//  courses by id, the limits of two and eight courses, course kinds in menu order, ids that are gone,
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

    @Test("Courses are added up to eight, each at the end with its own id")
    func addUpToEight() {
        var draft = KitchenMenuDraft()
        var added: [UUID] = []
        while let id = draft.addCourse() { added.append(id) }
        #expect(added.count == 6)
        #expect(draft.courses.count == KitchenMenuDraft.maximumCourses)
        #expect(Array(draft.courses.suffix(6).map(\.id)) == added)
        #expect(Set(draft.courses.map(\.id)).count == 8)
        #expect(!draft.canAddCourse)
        #expect(draft.addCourse() == nil)
        #expect(draft.addCourse(.cheese) == nil)
        #expect(draft.courses.count == 8)
    }

    @Test("A new menu starts as starter and main")
    func startKinds() {
        let draft = KitchenMenuDraft()
        #expect(draft.courses.map(\.kind) == [.starter, .main])
        #expect(!draft.missingKinds.contains(.starter))
        #expect(draft.missingKinds.first == .aperitif)
        #expect(draft.missingKinds.count == KitchenCourseKind.allCases.count - 2)
    }

    @Test("A course of a kind goes where a classic menu serves it")
    func addKindInMenuOrder() {
        var draft = KitchenMenuDraft()
        draft.addCourse(.dessert)
        draft.addCourse(.cheese)
        draft.addCourse(.soup)
        draft.addCourse(.aperitif)
        draft.addCourse(.sorbet)
        #expect(draft.courses.map(\.kind) == [.aperitif, .starter, .soup, .sorbet, .main, .cheese, .dessert])
    }

    @Test("Inserted between courses a course comes 15 minutes before the next; put last, the one before gets 15")
    func addKindGaps() {
        var draft = KitchenMenuDraft()
        draft.addCourse(.dessert)
        #expect(draft.courses.map(\.gapAfterMinutes) == [20, 15, 0])
        draft.addCourse(.soup)
        #expect(draft.courses.map(\.kind) == [.starter, .soup, .main, .dessert])
        #expect(draft.courses.map(\.gapAfterMinutes) == [20, 15, 15, 0])
    }

    @Test("Courses of the cook's own kind stay in place and are passed over")
    func addKindPastOwnCourses() {
        var draft = KitchenMenuDraft()
        let own = draft.addCourse()!
        draft.addCourse(.cheese)
        #expect(draft.courses.map(\.kind) == [.starter, .main, nil, .cheese])
        #expect(draft.index(of: own) == 2)
    }

    @Test("A course moves up and down; the gaps stay with their places")
    func move() {
        var draft = KitchenMenuDraft()
        let dessert = draft.addCourse(.dessert)!
        let starter = draft.courses[0].id
        #expect(!draft.canMove(starter, by: -1))
        #expect(!draft.canMove(dessert, by: 1))
        draft.moveCourse(dessert, by: -1)
        #expect(draft.courses.map(\.kind) == [.starter, .dessert, .main])
        #expect(draft.courses.map(\.gapAfterMinutes) == [20, 15, 0])
        draft.moveCourse(starter, by: -1)
        #expect(draft.courses.map(\.kind) == [.starter, .dessert, .main])
        draft.moveCourse(UUID(), by: 1)
        #expect(draft.courses.count == 3)
    }

    @Test("A course is called by what was typed, else its kind, else its place")
    func labels() {
        var draft = KitchenMenuDraft()
        let own = draft.addCourse()!
        let first = draft.courses[0].id
        let kindName: (KitchenCourseKind) -> String = { $0.rawValue }
        let placeName: (Int) -> String = { "\($0 + 1). Gang" }
        #expect(draft.label(of: first, kindName: kindName, placeName: placeName) == "starter")
        #expect(draft.label(of: own, kindName: kindName, placeName: placeName) == "3. Gang")
        draft.updateCourse(own) { $0.label = "  Käse vom Hof " }
        #expect(draft.label(of: own, kindName: kindName, placeName: placeName) == "Käse vom Hof")
        #expect(draft.label(of: UUID(), kindName: kindName, placeName: placeName) == "")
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

    // MARK: Opening a kept menu again

    private let roast = KitchenDish(id: "r", name: "Braten", tasks: [
        KitchenTask(id: "r1", name: "Braten", component: "Fleisch", hands: 5, unattended: 60, station: .oven),
        KitchenTask(id: "r2", name: "Knödel formen", component: "Knödel", hands: 10),
    ])

    @Test("A kept menu opens again as it was put together: dishes, parts, kinds, labels and gaps")
    func reopenRoundTrip() throws {
        var draft = KitchenMenuDraft()
        let first = draft.courses[0].id, second = draft.courses[1].id
        draft.updateCourse(first) { $0.dishID = "s"; $0.label = "Zum Anfang" }
        draft.updateCourse(second) { $0.dishID = "m" }
        draft.addPart(KitchenComponentRef(dishID: "r", component: "Knödel"), to: second)
        let added = draft.addCourse(.dessert)
        let dessert = try #require(added)
        draft.updateCourse(dessert) { $0.dishID = "d" }
        let all = dishes.merging(["r": roast]) { $1 }

        // The recipe survives JSON, as in the store, the file and iCloud.
        let data = try JSONEncoder().encode(draft.recipe)
        let recipe = try JSONDecoder().decode(KitchenMenuRecipe.self, from: data)
        let (reopened, dropped) = KitchenMenuDraft.reopened(recipe) { all[$0] }
        #expect(dropped == 0)
        #expect(reopened.recipe == draft.recipe)
        #expect(reopened.courses.map(\.kind) == draft.courses.map(\.kind))
        #expect(reopened.planKey == draft.planKey)
        // New ids, so the composer's rows are fresh.
        #expect(Set(reopened.courses.map(\.id)).isDisjoint(with: draft.courses.map(\.id)))
    }

    @Test("Opening again leaves out what is gone and says how much")
    func reopenWithGaps() {
        let recipe = KitchenMenuRecipe(courses: [
            .init(dishID: "gone", parts: [], kind: "starter", label: "", gapAfterMinutes: 500),
            .init(dishID: "m", parts: [KitchenComponentRef(dishID: "r", component: "Knödel"),
                                       KitchenComponentRef(dishID: "r", component: "Rotkohl"),
                                       KitchenComponentRef(dishID: "weg", component: "Sauce")],
                  kind: "laterKind", label: "Hauptsache", gapAfterMinutes: -5),
        ])
        let all = dishes.merging(["r": roast]) { $1 }
        let (draft, dropped) = KitchenMenuDraft.reopened(recipe) { all[$0] }
        #expect(dropped == 3)
        #expect(draft.courses[0].isEmpty && draft.courses[0].kind == .starter)
        #expect(draft.courses[0].gapAfterMinutes == KitchenMenuDraft.gapRange.upperBound)
        #expect(draft.courses[1].parts == [KitchenComponentRef(dishID: "r", component: "Knödel")])
        #expect(draft.courses[1].kind == nil && draft.courses[1].label == "Hauptsache")
        #expect(draft.courses[1].gapAfterMinutes == 0)
        // A course left empty must be chosen again before the menu plans.
        #expect(draft.menuCourses(label: label) { all[$0] } == nil)
    }

    @Test("A recipe of one course or more than eight is held to the composer's limits")
    func reopenLimits() {
        let one = KitchenMenuRecipe(courses: [.init(dishID: "s", parts: [], kind: nil, label: "", gapAfterMinutes: 0)])
        #expect(KitchenMenuDraft.reopened(one) { dishes[$0] }.draft.courses.count == 2)
        let many = KitchenMenuRecipe(courses: Array(repeating: .init(dishID: "s", parts: [], kind: nil, label: "", gapAfterMinutes: 5),
                                                    count: 11))
        #expect(KitchenMenuDraft.reopened(many) { dishes[$0] }.draft.courses.count == KitchenMenuDraft.maximumCourses)
    }

    @Test("A menu with its recipe is written as format 4, others keep their lower version")
    func fileVersion() throws {
        var draft = KitchenMenuDraft()
        draft.updateCourse(draft.courses[0].id) { $0.dishID = "s" }
        draft.updateCourse(draft.courses[1].id) { $0.dishID = "m" }
        var menu = KitchenMenu.combined(name: "Menü", courses: try #require(draft.menuCourses(label: label) { dishes[$0] }),
                                        id: "menu", createdAt: Date(timeIntervalSince1970: 1_800_000_000)) { "\($0) servieren" }
        menu.menu = draft.recipe
        let file = KitchenDishFile(dishes: [menu])
        #expect(file.formatVersion == 4)
        let read = try KitchenDishFile.decode(try file.encoded())
        #expect(read.kitchenDishes.first?.menu == draft.recipe)
        #expect(read.kitchenDishes.first == menu.consistent())

        #expect(KitchenDishFile(dishes: [dishes["s"]!]).formatVersion == 2)
        #expect(KitchenDishFile(dishes: [dishes["s"]!], runs: []).formatVersion == 3)
        // A copy taken as a template stays a menu that opens in the composer.
        #expect(menu.duplicate().menu == draft.recipe && menu.duplicate().source == .menu)
        #expect(dishes["s"]!.duplicate().menu == nil && dishes["s"]!.duplicate().source == .manual)
    }

    @Test("A menu the cook eats along is kept as format 5 with the switch, reopened with it, and planned anew")
    func hostEats() throws {
        var draft = KitchenMenuDraft()
        draft.updateCourse(draft.courses[0].id) { $0.dishID = "s" }
        draft.updateCourse(draft.courses[1].id) { $0.dishID = "m" }
        let key = draft.planKey
        #expect(draft.recipe.hostEats == nil)
        draft.hostEats = true
        #expect(draft.planKey != key)
        var menu = KitchenMenu.combined(name: "Menü", courses: try #require(draft.menuCourses(label: label) { dishes[$0] }),
                                        id: "menu", createdAt: Date(timeIntervalSince1970: 1_800_000_000)) { "\($0) servieren" }
        menu.menu = draft.recipe
        let file = KitchenDishFile(dishes: [menu])
        #expect(file.formatVersion == 5)
        let read = try #require(try KitchenDishFile.decode(try file.encoded()).kitchenDishes.first)
        #expect(read.menu?.hostEats == true)
        #expect(KitchenMenuDraft.reopened(try #require(read.menu)) { dishes[$0] }.draft.hostEats)
        // Switched off again, the field is left out and the file goes back to 4.
        draft.hostEats = false
        menu.menu = draft.recipe
        #expect(KitchenDishFile(dishes: [menu]).formatVersion == 4)
        #expect(!(try String(decoding: JSONEncoder().encode(draft.recipe), as: UTF8.self)).contains("hostEats"))
    }

    @Test("A step's mark for right before serving goes through a menu and the file")
    func freshMarks() throws {
        let marked = KitchenDish(id: "f", name: "Pasta", tasks: [
            KitchenTask(id: "a", name: "Soße", hands: 5, fresh: false),
            KitchenTask(id: "b", name: "Abgießen", hands: 1, after: ["a"], fresh: true),
        ])
        let menu = KitchenMenu.combined(name: "Menü", courses: [KitchenMenuCourse(dish: marked, label: "Hauptgang")]) { $0 }
        #expect(menu.tasks.map(\.fresh) == [false, true])
        let file = KitchenDishFile(dishes: [marked])
        #expect(file.formatVersion == 5)
        #expect(try KitchenDishFile.decode(try file.encoded()).kitchenDishes == [marked])
    }
}

@Suite("CookPlanner: the example menu in five courses")
struct KitchenSampleMenuTests {

    @Test("The example menu has five courses from the examples, in every language", arguments: ["de", "en", "fr"])
    func fiveCourses(language: String) throws {
        let examples = KitchenSampleDishes.examples(languageCode: language)
        #expect(examples.count == KitchenSampleDishes.all.count + 1)
        let menu = try #require(examples.last)
        #expect(menu.id == KitchenSampleDishes.menuID && menu.source == .sample && menu.createdAt == nil)
        let recipe = try #require(menu.menu)
        #expect(recipe.courses.map(\.kind) == ["starter", "soup", "fish", "main", "dessert"])
        // Every course reopens with nothing missing, and plans.
        let reopened = KitchenMenuDraft.reopened(recipe) { id in examples.first { $0.id == id } }
        #expect(reopened.dropped == 0)
        let schedule = try KitchenScheduler.schedule(menu.tasks, kitchen: Kitchen(burners: 4, ovens: 1))
        #expect(schedule.placements.count == menu.tasks.count)
        // Four serving steps hold the gaps between the five courses.
        #expect(menu.tasks.filter { $0.id.hasSuffix("-serve") }.map(\.unattendedMinutes) == [15, 15, 20, 25])
        // The dessert ends the menu.
        let last = try #require(schedule.placements.max { $0.end < $1.end })
        #expect(last.task.id.hasPrefix("c4-"))
    }

    @Test("The menu speaks the language of its dishes")
    func words() throws {
        let german = try #require(KitchenSampleDishes.examples(languageCode: "de").last)
        let english = try #require(KitchenSampleDishes.examples(languageCode: "en").last)
        #expect(german.name == "Festliches Menü in fünf Gängen")
        #expect(english.name == "Festive five-course menu")
        #expect(german.tasks.contains { $0.name == "Vorspeise servieren" })
        #expect(english.tasks.contains { $0.name == "Serve Starter" })
        #expect(english.components.contains("Fish course – Salmon"))
        #expect(german.tasks.map(\.id) == english.tasks.map(\.id))
    }

    @Test("A copy taken as a template is the cook's own menu and opens in the composer")
    func template() throws {
        let menu = try #require(KitchenSampleDishes.examples(languageCode: "de").last)
        let copy = menu.duplicate()
        #expect(copy.source == .menu && copy.menu == menu.menu && copy.id != menu.id)
    }
}
