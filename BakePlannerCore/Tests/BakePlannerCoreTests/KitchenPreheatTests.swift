//
//  KitchenPreheatTests.swift
//  BakePlannerCoreTests
//
//  The plan heats the oven before a step goes into it: one step per
//  temperature, switched on in time but not long before.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: preheating the oven")
struct KitchenPreheatTests {

    private func title(_ temperature: Int?) -> String {
        temperature.map { "Backofen auf \($0) °C vorheizen" } ?? "Backofen vorheizen"
    }

    private func dish(_ tasks: [KitchenTask]) -> KitchenDish {
        KitchenDish(id: "d", name: "Test", tasks: tasks)
    }

    @Test("An oven step gets a preheating step it waits for, in its component")
    func oneTemperature() throws {
        let dish = KitchenPreheat.adding(to: KitchenSampleDishes.haehnchen, title: title)
        let preheat = try #require(dish.tasks.first { $0.id == "preheat-220" })
        #expect(preheat.name == "Backofen auf 220 °C vorheizen")
        #expect(preheat.component == "Ofengemüse")
        #expect(preheat.station == .oven)
        #expect(preheat.ovenTemperature == 220)
        #expect(preheat.minutes == AppSettings.defaultPreheatTime)
        #expect(preheat.handsMinutes == 1)
        #expect(dish.tasks.first { $0.id == "o2" }?.after == ["o1", "preheat-220"])
        #expect(dish.tasks.count == KitchenSampleDishes.haehnchen.tasks.count + 1)
    }

    @Test("Each temperature gets its own step; steps without one share a plain step")
    func temperatures() {
        let two = KitchenPreheat.adding(to: dish([
            KitchenTask(id: "a", name: "Kartoffeln backen", hands: 1, unattended: 30, station: .oven, ovenTemperature: 200),
            KitchenTask(id: "b", name: "Baiser trocknen", hands: 1, unattended: 30, station: .oven, ovenTemperature: 120),
            KitchenTask(id: "c", name: "Gratin überbacken", hands: 1, unattended: 10, station: .oven, ovenTemperature: 200)
        ]), title: title)
        #expect(two.tasks.map(\.id) == ["preheat-200", "preheat-120", "a", "b", "c"])
        #expect(two.tasks.first { $0.id == "c" }?.after == ["preheat-200"])
        #expect(two.tasks.first { $0.id == "b" }?.after == ["preheat-120"])

        let plain = KitchenPreheat.adding(to: dish([
            KitchenTask(id: "a", name: "Brot aufbacken", hands: 1, unattended: 5, station: .oven)
        ]), title: title)
        #expect(plain.tasks.first?.id == "preheat-oven")
        #expect(plain.tasks.first?.name == "Backofen vorheizen")
        #expect(plain.tasks.last?.after == ["preheat-oven"])

        // With a temperature elsewhere, a step without one goes in as it is.
        let mixed = KitchenPreheat.adding(to: dish([
            KitchenTask(id: "a", name: "Brot aufbacken", hands: 1, unattended: 5, station: .oven),
            KitchenTask(id: "b", name: "Kartoffeln backen", hands: 1, unattended: 30, station: .oven, ovenTemperature: 200)
        ]), title: title)
        #expect(mixed.tasks.map(\.id) == ["preheat-200", "a", "b"])
        #expect(mixed.tasks.first { $0.id == "a" }?.after == [])
    }

    @Test("No oven, or a recipe that preheats itself: the dish stays as it is")
    func unchanged() {
        let stove = KitchenSampleDishes.spaghetti
        #expect(KitchenPreheat.adding(to: stove, title: title) == stove)
        let own = dish([
            KitchenTask(id: "p", name: "Backofen auf 200 °C vorheizen", hands: 1, unattended: 15),
            KitchenTask(id: "a", name: "Kartoffeln backen", hands: 1, unattended: 30, station: .oven, after: ["p"], ovenTemperature: 200)
        ])
        #expect(KitchenPreheat.adding(to: own, title: title) == own)
        #expect(KitchenPreheat.adding(to: dish([
            KitchenTask(id: "a", name: "Kartoffeln backen", hands: 1, unattended: 30, station: .oven, ovenTemperature: 200)
        ]), minutes: 0, title: title).tasks.count == 1)
    }

    @Test("The oven is hot right when the step goes in, not long before")
    func switchedOnInTime() throws {
        // Forty minutes of work before the oven is needed.
        let preheated = KitchenPreheat.adding(to: dish([
            KitchenTask(id: "a", name: "Teig kneten", hands: 10),
            KitchenTask(id: "b", name: "Teig gehen lassen", hands: 0, unattended: 30, after: ["a"]),
            KitchenTask(id: "c", name: "Brot backen", hands: 1, unattended: 30, station: .oven, after: ["b"], ovenTemperature: 230)
        ]), title: title)
        let schedule = try KitchenScheduler.schedule(preheated.tasks)
        let preheat = try #require(schedule.placement(of: "preheat-230"))
        let bake = try #require(schedule.placement(of: "c"))
        #expect(preheat.end == bake.start)
        #expect(bake.start == 40)
        #expect(schedule.makespan == 71)
        // Heated alongside the rising: no lead, nothing to leave out.
        #expect(schedule.lead == 0)
        #expect(schedule.cookingMinutes == 71)
        #expect(schedule.waits(atLeast: 1).allSatisfy { !KitchenPreheat.isPreheat($0.task) })
    }

    @Test("Long knife work does not keep the oven from being switched on")
    func beforeLongWork() throws {
        let preheated = KitchenPreheat.adding(to: dish([
            KitchenTask(id: "a", name: "Gemüse schneiden", hands: 30),
            KitchenTask(id: "b", name: "Gemüse rösten", hands: 1, unattended: 20, station: .oven, after: ["a"], ovenTemperature: 220)
        ]), title: title)
        let schedule = try KitchenScheduler.schedule(preheated.tasks)
        // Switched on first, a minute before the knife work, and hot long
        // before it is done: a quarter of an hour waiting for a hot oven
        // beats a quarter of an hour longer.
        #expect(schedule.placement(of: "preheat-220")?.start == 0)
        #expect(schedule.placement(of: "b")?.start == 31)
        #expect(schedule.makespan == 52)
        // The minute to switch it on comes before the knife work.
        #expect(schedule.lead == 1)
        #expect(schedule.cookingMinutes == 51)
    }

    @Test("An oven needed early is switched on ahead of the cooking, which stays as long as before")
    func aheadOfCooking() throws {
        let sample = KitchenSampleDishes.haehnchen
        let plain = try KitchenScheduler.schedule(sample.tasks, budget: KitchenSampleDishes.budget)
        let schedule = try KitchenScheduler.schedule(KitchenPreheat.adding(to: sample, title: title).tasks,
                                                     budget: KitchenSampleDishes.budget)
        let preheat = try #require(schedule.placement(of: "preheat-220"))
        let roast = try #require(schedule.placement(of: "o2"))
        #expect(preheat.start == 0)
        #expect(preheat.end == roast.start)
        #expect(schedule.lead > 0)
        #expect(schedule.lead < AppSettings.defaultPreheatTime)
        // The dish's own steps all begin at the lead or later.
        #expect(schedule.placements.filter { !KitchenPreheat.isPreheat($0.id) }.map(\.start).min() == schedule.lead)
        #expect(schedule.cookingMinutes == plain.makespan)
        #expect(schedule.fits == plain.fits)
        #expect(schedule.handsMinutes == plain.handsMinutes)
        #expect(schedule.criticalPathMinutes == plain.criticalPathMinutes)
    }

    @Test("The examples cook at most a minute longer with the preheating")
    func examples() throws {
        for sample in KitchenSampleDishes.examples(languageCode: nil) {
            let plain = try KitchenScheduler.schedule(sample.tasks, table: KitchenMenu.tableSteps(of: sample))
            let preheated = KitchenPreheat.adding(to: sample, title: title)
            let schedule = try KitchenScheduler.schedule(preheated.tasks, table: KitchenMenu.tableSteps(of: preheated))
            #expect(schedule.cookingMinutes <= plain.makespan + 1, "\(sample.name)")
            #expect(schedule.lead < AppSettings.defaultPreheatTime, "\(sample.name)")
            for placement in schedule.placements where KitchenPreheat.isPreheat(placement.id) {
                let first = schedule.placements.filter { $0.task.after.contains(placement.id) }.map(\.start).min()
                // The oven stands hot a few minutes at most.
                #expect((first ?? placement.end) - placement.end <= 5, "\(sample.name): \(placement.id)")
            }
        }
    }
}
