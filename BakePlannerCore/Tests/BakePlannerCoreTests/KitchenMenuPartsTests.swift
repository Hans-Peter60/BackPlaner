//
//  KitchenMenuPartsTests.swift
//  BakePlannerCoreTests
//
//  Menus whose courses are put together from components of several
//  dishes: the parts of one course on one plate, taken from their dishes
//  with what they need, each cooked once, and the whole menu still planned.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: menus from components of several dishes")
struct KitchenMenuPartsTests {

    private let samples = Dictionary(uniqueKeysWithValues: KitchenSampleDishes.all.map { ($0.id, $0) })
    private var spaghetti: KitchenDish { KitchenSampleDishes.spaghetti }
    private var haehnchen: KitchenDish { KitchenSampleDishes.haehnchen }
    private var lachs: KitchenDish { KitchenSampleDishes.lachs }

    private func ref(_ dish: KitchenDish, _ component: String) -> KitchenComponentRef {
        KitchenComponentRef(dishID: dish.id, component: component)
    }

    private func label(_ index: Int) -> String { ["Vorspeise", "Hauptgang", "Dessert"][min(index, 2)] }

    @Test("A plate of salmon, rosemary potatoes and oven vegetables plans, with one plating step")
    func plate() throws {
        var draft = KitchenMenuDraft(courses: [KitchenMenuDraft.Course(), KitchenMenuDraft.Course()])
        let starter = draft.courses[0].id, main = draft.courses[1].id
        draft.updateCourse(starter) { $0.dishID = spaghetti.id }
        draft.addPart(ref(lachs, "Lachs"), to: main)
        draft.addPart(ref(lachs, "Rosmarinkartoffeln"), to: main)
        draft.addPart(ref(haehnchen, "Ofengemüse"), to: main)
        draft.addPart(ref(haehnchen, "Ofengemüse"), to: main)
        #expect(draft.course(main)?.parts.count == 3)

        let courses = try #require(draft.menuCourses(label: label, dish: { samples[$0] }, plateTitle: { "\($0) anrichten" }))
        let plate = courses[1].dish
        #expect(Set(plate.components) == ["Lachs", "Rosmarinkartoffeln", "Ofengemüse"])
        #expect(plate.tasks.filter { $0.id == KitchenMenu.platingStepID }.map(\.name) == ["Hauptgang anrichten"])
        #expect(!plate.ingredients.contains { $0.component == "Brokkoli" || $0.component == "Hähnchenbrust" })

        let menu = KitchenMenu.combined(name: "Menü", courses: courses) { "\($0) servieren" }
        let schedule = try KitchenScheduler.schedule(menu.tasks, kitchen: Kitchen())
        #expect(schedule.makespan > 0)
    }

    @Test("Two components of one dish share what both need: the pasta is cooked once")
    func sharedRequirements() throws {
        let slice = try #require(KitchenComponents.slice(["Tomatensauce", "Spaghetti"], of: spaghetti))
        #expect(slice.tasks.filter { $0.component == "Spaghetti" }.count == 3)
        #expect(!slice.components.contains("Anrichten"))

        var draft = KitchenMenuDraft()
        let main = draft.courses[1].id
        draft.updateCourse(draft.courses[0].id) { $0.dishID = lachs.id }
        draft.addPart(ref(spaghetti, "Tomatensauce"), to: main)
        draft.addPart(ref(spaghetti, "Spaghetti"), to: main)
        draft.addPart(ref(haehnchen, "Dip"), to: main)
        let courses = try #require(draft.menuCourses(label: label, dish: { samples[$0] }))
        #expect(courses[1].dish.tasks.filter { $0.component == "Spaghetti" }.count == 3)
    }

    @Test("A whole dish with an extra component from another dish")
    func wholeDishPlusPart() throws {
        var draft = KitchenMenuDraft()
        let starter = draft.courses[0].id, main = draft.courses[1].id
        draft.updateCourse(starter) { $0.dishID = spaghetti.id }
        draft.updateCourse(main) { $0.dishID = haehnchen.id }
        draft.addPart(ref(lachs, "Zitronenbutter"), to: main)
        // A component of the dish already on the plate adds nothing.
        draft.addPart(ref(haehnchen, "Dip"), to: main)
        let courses = try #require(draft.menuCourses(label: label, dish: { samples[$0] }))
        let plate = courses[1].dish
        #expect(plate.components.contains("Zitronenbutter"))
        #expect(plate.tasks.filter { $0.component == "Dip" }.count == haehnchen.tasks.filter { $0.component == "Dip" }.count)
        _ = try KitchenScheduler.schedule(KitchenMenu.combined(name: "M", courses: courses) { $0 }.tasks)
    }

    @Test("Components of the same name get their dish's name")
    func sameName() {
        let a = KitchenDish(id: "a", name: "Rinderbraten",
                            tasks: [KitchenTask(id: "s", name: "Sauce kochen", component: "Sauce", hands: 5)],
                            ingredients: [KitchenIngredient(id: "i", name: "Rotwein", component: "Sauce")])
        let b = KitchenDish(id: "b", name: "Schnitzel",
                            tasks: [KitchenTask(id: "s", name: "Sauce rühren", component: "Sauce", hands: 3)])
        let plate = KitchenMenu.course(name: "Hauptgang", parts: [a, b], plateTitle: "Anrichten")
        #expect(Set(plate.components) == ["Sauce (Rinderbraten)", "Sauce (Schnitzel)"])
        #expect(plate.ingredients.map(\.component) == ["Sauce (Rinderbraten)"])
        #expect(plate.tasks.first { $0.id == KitchenMenu.platingStepID }?.after.sorted() == ["p0-s", "p1-s"])
    }

    @Test("A course with a vanished component or dish is not ready; removing a part works")
    func missing() {
        var draft = KitchenMenuDraft()
        let main = draft.courses[1].id
        draft.updateCourse(draft.courses[0].id) { $0.dishID = lachs.id }
        draft.addPart(ref(spaghetti, "Gibt es nicht"), to: main)
        #expect(draft.menuCourses(label: label, dish: { samples[$0] }) == nil)
        draft.removePart(ref(spaghetti, "Gibt es nicht"), from: main)
        #expect(draft.course(main)?.isEmpty == true)
        draft.addPart(ref(KitchenDish(id: "gone", name: "x", tasks: []), "Sauce"), to: main)
        #expect(draft.menuCourses(label: label, dish: { samples[$0] }) == nil)
    }

    @Test("The plan key follows the components, the old key stays for whole dishes")
    func planKey() {
        var draft = KitchenMenuDraft()
        draft.updateCourse(draft.courses[0].id) { $0.dishID = "a" }
        draft.updateCourse(draft.courses[1].id) { $0.dishID = "b" }
        #expect(draft.planKey == "a,b|20,0")
        let before = draft.planKey
        draft.addPart(KitchenComponentRef(dishID: "c", component: "Sauce"), to: draft.courses[1].id)
        #expect(draft.planKey != before)
    }
}
