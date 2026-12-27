//
//  KitchenComponentTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: components taken out of their dishes")
struct KitchenComponentTests {

    private let samples = KitchenSampleDishes.all

    @Test("Every sample component but the plating is offered")
    func parts() {
        let names = KitchenComponents.parts(of: [KitchenSampleDishes.lachs]).map(\.name)
        #expect(names == ["Rosmarinkartoffeln", "Lachs", "Brokkoli", "Zitronenbutter"])
        #expect(KitchenComponents.platingComponents(of: KitchenSampleDishes.spaghetti) == ["Anrichten"])
    }

    @Test("A component brings along what its steps wait for")
    func requires() throws {
        let sauce = try #require(KitchenComponents.part(
            KitchenComponentRef(dishID: KitchenSampleDishes.spaghetti.id, component: "Tomatensauce"),
            in: KitchenSampleDishes.spaghetti))
        #expect(sauce.requires == ["Spaghetti"])
        #expect(Set(sauce.tasks.map(\.component)) == ["Spaghetti", "Tomatensauce"])
        #expect(!sauce.ingredients.contains { $0.component == "Salat" })
    }

    @Test("A part keeps only references inside it and plans on its own")
    func consistent() throws {
        for part in KitchenComponents.parts(of: samples) {
            let taskIDs = Set(part.tasks.map(\.id)), ingredientIDs = Set(part.ingredients.map(\.id))
            #expect(part.tasks.allSatisfy { $0.after.allSatisfy(taskIDs.contains) }, "\(part.id)")
            #expect(part.tasks.allSatisfy { $0.ingredientIDs.allSatisfy(ingredientIDs.contains) }, "\(part.id)")
            _ = try KitchenScheduler.schedule(part.dish().tasks, kitchen: Kitchen())
        }
    }

    @Test("Diet and season per component")
    func dietAndSeason() throws {
        let parts = KitchenComponents.parts(of: [KitchenSampleDishes.haehnchen])
        let byName = Dictionary(uniqueKeysWithValues: parts.map { ($0.name, $0) })
        #expect(byName["Ofengemüse"]?.diet == .vegan)
        #expect(byName["Dip"]?.diet == .vegetarian)
        #expect(byName["Hähnchenbrust"]?.diet == .omnivore)
        #expect(byName["Ofengemüse"]?.isSeasonal(month: 8) == true)
        #expect(byName["Ofengemüse"]?.isSeasonal(month: 1) == false)
    }

    @Test("Menus and unknown components are not offered")
    func excluded() {
        var menu = KitchenSampleDishes.spaghetti
        menu.id = "menu"
        menu.source = .menu
        #expect(KitchenComponents.parts(of: [menu]).isEmpty)
        #expect(KitchenComponents.part(KitchenComponentRef(dishID: KitchenSampleDishes.lachs.id, component: "Gibt es nicht"),
                                       in: KitchenSampleDishes.lachs) == nil)
        #expect(KitchenComponents.part(KitchenComponentRef(dishID: "other", component: "Lachs"),
                                       in: KitchenSampleDishes.lachs) == nil)
    }
}
