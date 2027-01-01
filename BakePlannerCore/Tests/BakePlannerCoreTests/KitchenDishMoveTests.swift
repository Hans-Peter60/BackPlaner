//
//  KitchenDishMoveTests.swift
//  BakePlannerCoreTests
//
//  Reordering steps and ingredients in CookPlanner's dish editor, as a
//  list's drag reports it (offsets and a destination before which they go).
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner dish editor: reorder steps and ingredients")
struct KitchenDishMoveTests {

    private let dish = KitchenDish(id: "d", name: "Pasta", tasks: [
        KitchenTask(id: "a", name: "Wasser", component: "", hands: 1),
        KitchenTask(id: "b", name: "Sauce", component: "", hands: 5),
        KitchenTask(id: "c", name: "Nudeln", component: "", hands: 1, after: ["a"]),
        KitchenTask(id: "d", name: "Anrichten", component: "", hands: 2, after: ["b", "c"]),
    ], ingredients: [
        KitchenIngredient(id: "n", name: "Nudeln", amount: 400, unit: "g", component: ""),
        KitchenIngredient(id: "t", name: "Tomaten", amount: 800, unit: "g", component: ""),
        KitchenIngredient(id: "s", name: "Salz", amount: nil, unit: "", component: ""),
    ])

    @Test("A step moves down and up, the others keep their order", arguments: [
        ([0], 2, ["b", "a", "c", "d"]),
        ([0], 4, ["b", "c", "d", "a"]),
        ([3], 0, ["d", "a", "b", "c"]),
        ([2], 1, ["a", "c", "b", "d"]),
        ([1], 1, ["a", "b", "c", "d"]),
        ([1], 2, ["a", "b", "c", "d"]),
    ])
    func moveStep(offsets: [Int], destination: Int, expected: [String]) {
        let moved = dish.movingTasks(fromOffsets: IndexSet(offsets), toOffset: destination)
        #expect(moved.tasks.map(\.id) == expected)
    }

    @Test("Several steps move together, in their order")
    func moveSeveral() {
        let moved = dish.movingTasks(fromOffsets: IndexSet([0, 2]), toOffset: 4)
        #expect(moved.tasks.map(\.id) == ["b", "d", "a", "c"])
    }

    @Test("Moving keeps what each step waits for and leaves the ingredients alone")
    func keepsWaiting() {
        let moved = dish.movingTasks(fromOffsets: IndexSet([3]), toOffset: 0)
        #expect(moved.tasks.first { $0.id == "d" }?.after == ["b", "c"])
        #expect(moved.tasks.first { $0.id == "c" }?.after == ["a"])
        #expect(moved.ingredients == dish.ingredients)
        #expect(moved.name == dish.name)
    }

    @Test("Ingredients move like steps", arguments: [
        ([2], 0, ["s", "n", "t"]),
        ([0], 3, ["t", "s", "n"]),
        ([1], 3, ["n", "s", "t"]),
    ])
    func moveIngredient(offsets: [Int], destination: Int, expected: [String]) {
        let moved = dish.movingIngredients(fromOffsets: IndexSet(offsets), toOffset: destination)
        #expect(moved.ingredients.map(\.id) == expected)
        #expect(moved.tasks == dish.tasks)
    }

    @Test("Offsets past the end and destinations out of range do no harm")
    func outOfRange() {
        #expect(dish.movingTasks(fromOffsets: IndexSet([9]), toOffset: 0).tasks == dish.tasks)
        #expect(dish.movingTasks(fromOffsets: IndexSet(), toOffset: 1).tasks == dish.tasks)
        #expect(dish.movingTasks(fromOffsets: IndexSet([0]), toOffset: 99).tasks.map(\.id) == ["b", "c", "d", "a"])
        #expect(dish.movingTasks(fromOffsets: IndexSet([3]), toOffset: -4).tasks.map(\.id) == ["d", "a", "b", "c"])
    }

    @Test("Moving the only element of a list changes nothing")
    func single() {
        let one = KitchenDish(id: "x", name: "Ei", tasks: [KitchenTask(id: "e", name: "Kochen", component: "", hands: 1)])
        #expect(one.movingTasks(fromOffsets: IndexSet([0]), toOffset: 1).tasks == one.tasks)
        #expect(one.movingTasks(fromOffsets: IndexSet([0]), toOffset: 0).tasks == one.tasks)
    }
}
