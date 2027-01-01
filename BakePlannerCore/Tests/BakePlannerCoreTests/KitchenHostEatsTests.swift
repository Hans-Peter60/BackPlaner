//
//  KitchenHostEatsTests.swift
//  BakePlannerCoreTests
//
//  A menu whose cook eats along: the work is done ahead as far as it keeps,
//  the hands stay off the meals except for what belongs right before
//  serving, and the evening gets no longer for it.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Menus: the cook eats along")
struct KitchenHostEatsTests {

    private func sampleMenu(hostEats: Bool) throws -> KitchenDish {
        var menu = try #require(KitchenSampleDishes.examples(languageCode: nil).first { $0.id == KitchenSampleDishes.menuID })
        menu.menu?.hostEats = hostEats
        return menu
    }

    /// The hands' minutes of `schedule` inside the meals `table`, also
    /// for a plan made without them.
    private func handsAtTable(_ schedule: KitchenSchedule, table: Set<String>) -> Int {
        let meals = schedule.placements.filter { table.contains($0.task.id) }
        return schedule.placements.filter { $0.task.handsMinutes > 0 }.reduce(0) { sum, placement in
            sum + meals.reduce(0) { $0 + max(0, min(placement.handsEnd, $1.end) - max(placement.start, $1.start)) }
        }
    }

    private func evening(_ schedule: KitchenSchedule, table: Set<String>) -> Int {
        schedule.makespan - (schedule.placements.filter { table.contains($0.task.id) }.map(\.start).min() ?? 0)
    }

    @Test("Only a menu the cook eats along has meals, its serving steps")
    func tableSteps() throws {
        #expect(KitchenMenu.tableSteps(of: try sampleMenu(hostEats: false)).isEmpty)
        let table = KitchenMenu.tableSteps(of: try sampleMenu(hostEats: true))
        #expect(table == ["c0-serve", "c1-serve", "c2-serve", "c3-serve"])
        var dish = KitchenSampleDishes.all[0]
        dish.menu = KitchenMenuRecipe(courses: [], hostEats: true)
        #expect(KitchenMenu.tableSteps(of: dish).isEmpty)
    }

    @Test("The five-course example: far less work at the table, the evening no longer, every moment kept")
    func sampleMenuAtTable() throws {
        let menu = try sampleMenu(hostEats: true)
        let table = KitchenMenu.tableSteps(of: menu)
        let kitchen = Kitchen(burners: 4, ovens: 1)
        let usual = try KitchenScheduler.schedule(menu.tasks, kitchen: kitchen)
        let hosted = try KitchenScheduler.schedule(menu.tasks, kitchen: kitchen, table: table)
        #expect(usual.table.isEmpty && usual.tableWindows.isEmpty)
        #expect(hosted.table == table)
        #expect(hosted.tableHandsMinutes == handsAtTable(hosted, table: table))
        #expect(hosted.tableHandsMinutes * 2 < handsAtTable(usual, table: table),
                "at the table \(hosted.tableHandsMinutes) min, usually \(handsAtTable(usual, table: table))")
        #expect(evening(hosted, table: table) <= evening(usual, table: table) + 5)
        #expect(hosted.lateFollowUps.isEmpty)
        // What is left at the table is only what belongs right before serving.
        let fresh = KitchenScheduler.freshSteps(menu.tasks, table: table)
        let windows = hosted.tableWindows
        #expect(windows.map(\.meal) == ["c0-serve", "c1-serve", "c2-serve", "c3-serve"])
        for window in windows {
            for work in window.during { #expect(fresh.contains(work.task), "\(work.task) at the table") }
            // Getting up to plate the next course comes after the meal.
            #expect(window.after.allSatisfy { hosted.placement(of: $0.task).map { $0.start >= window.end } ?? false })
        }
        #expect(windows.reduce(0) { $0 + $1.duringMinutes } == hosted.tableHandsMinutes)
    }

    @Test("Right before serving: the last steps of a course, what they need straight away, and what is marked")
    func freshSteps() {
        let tasks = [
            KitchenTask(id: "a1", name: "Salat waschen", hands: 4),
            KitchenTask(id: "a2", name: "Salat anmachen", hands: 1, after: ["a1"]),
            KitchenTask(id: "meal", name: "Vorspeise servieren", hands: 0, unattended: 15, after: ["a2"]),
            KitchenTask(id: "b1", name: "Fisch würzen", hands: 2),
            KitchenTask(id: "b2", name: "Fisch braten", hands: 1, unattended: 4, station: .burner, after: ["b1"], maxWait: 0),
            KitchenTask(id: "b3", name: "Gemüse schneiden", hands: 5, fresh: true),
            KitchenTask(id: "b4", name: "Anrichten", hands: 2, after: ["b2", "b3", "meal"]),
            KitchenTask(id: "c1", name: "Dessert anrichten", hands: 2, after: ["b4"], fresh: false),
        ]
        let fresh = KitchenScheduler.freshSteps(tasks, table: ["meal"])
        #expect(fresh == ["a2", "b2", "b3", "b4"])
        // Without a meal only the marks count.
        #expect(KitchenScheduler.freshSteps(tasks, table: []) == ["b3"])
    }

    @Test("Work that keeps is done before the meal; frying that must be fresh may fall into it")
    func smallMenu() throws {
        let tasks = [
            KitchenTask(id: "s1", name: "Suppe kochen", hands: 2, unattended: 10, station: .burner),
            KitchenTask(id: "s2", name: "Suppe anrichten", hands: 1, after: ["s1"]),
            KitchenTask(id: "meal", name: "Suppe servieren", hands: 0, unattended: 20, after: ["s2"]),
            KitchenTask(id: "m1", name: "Kartoffeln schälen", hands: 8),
            KitchenTask(id: "m2", name: "Kartoffeln kochen", hands: 1, unattended: 20, station: .burner, after: ["m1"]),
            KitchenTask(id: "m3", name: "Steak braten", hands: 6, station: .burner, maxWait: 0),
            KitchenTask(id: "m4", name: "Anrichten", hands: 2, after: ["m2", "m3", "meal"]),
        ]
        let usual = try KitchenScheduler.schedule(tasks)
        let hosted = try KitchenScheduler.schedule(tasks, table: ["meal"])
        let meal = try #require(hosted.placement(of: "meal"))
        let peeling = try #require(hosted.placement(of: "m1"))
        #expect(peeling.handsEnd <= meal.start || peeling.start >= meal.end)
        #expect(handsAtTable(usual, table: ["meal"]) > hosted.tableHandsMinutes)
        #expect(hosted.tableWindows.first?.during.allSatisfy { $0.task == "m3" } ?? true)
        #expect(hosted.lateFollowUps.isEmpty)
    }

    @Test("A dish without meals plans as before; a step with hands is no meal")
    func noMeals() throws {
        let dish = KitchenSampleDishes.all[2]
        let usual = try KitchenScheduler.schedule(dish.tasks)
        #expect(try KitchenScheduler.schedule(dish.tasks, table: []) == usual)
        let handsStep = try #require(dish.tasks.first { $0.handsMinutes > 0 })
        let ignored = try KitchenScheduler.schedule(dish.tasks, table: [handsStep.id, "nothing"])
        #expect(ignored.placements == usual.placements && ignored.table.isEmpty)
    }

    @Test("Replanning while cooking keeps the cook at the table")
    func replan() throws {
        let menu = try sampleMenu(hostEats: true)
        let table = KitchenMenu.tableSteps(of: menu)
        let plan = try KitchenScheduler.schedule(menu.tasks, table: table)
        let first = try #require(plan.placements.min { ($0.start, $0.task.id) < ($1.start, $1.task.id) })
        let live = try KitchenScheduler.replan(menu.tasks, kitchen: plan.kitchen, previous: plan,
                                               progress: KitchenProgress(now: first.handsEnd + 2,
                                                                         finished: [first.task.id: first.handsEnd + 2]))
        #expect(live.table == table)
        let fresh = KitchenScheduler.freshSteps(menu.tasks, table: table)
        for window in live.tableWindows {
            for work in window.during { #expect(fresh.contains(work.task)) }
        }
    }

    @Test("Fitting a menu into its budget keeps the meals")
    func fit() throws {
        let menu = try sampleMenu(hostEats: true)
        let table = KitchenMenu.tableSteps(of: menu)
        let fit = try KitchenScheduler.fit(menu.tasks, budget: 60, table: table)
        #expect(fit.schedule.table == table)
    }
}
