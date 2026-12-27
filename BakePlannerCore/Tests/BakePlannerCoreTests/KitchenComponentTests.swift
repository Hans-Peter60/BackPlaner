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

@Suite("CookPlanner: the component picker's search and filters")
struct KitchenComponentFilterTests {

    private let parts = KitchenComponents.parts(of: KitchenSampleDishes.all)

    @Test("Vegan in August: the oven vegetables, the salad and the broccoli, grouped by dish")
    func veganInAugust() {
        let groups = KitchenComponentFilter(diet: .vegan, seasonalOnly: true).groups(of: parts, month: 8)
        let names = groups.flatMap { $0.parts.map(\.name) }
        #expect(names.contains("Ofengemüse") && names.contains("Brokkoli"))
        #expect(!names.contains("Dip") && !names.contains("Lachs"))
        #expect(groups.map(\.dishID) == groups.map(\.dishID).reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } })
    }

    @Test("Vegetarian finds vegan parts too; the search looks at dish and ingredient names")
    func vegetarianAndSearch() {
        let vegetarian = KitchenComponentFilter(diet: .vegetarian).groups(of: parts, month: 1).flatMap(\.parts).map(\.name)
        #expect(vegetarian.contains("Dip") && vegetarian.contains("Ofengemüse") && !vegetarian.contains("Hähnchenbrust"))
        let joghurt = KitchenComponentFilter(searchText: "griechisch").groups(of: parts, month: 1).flatMap(\.parts).map(\.name)
        #expect(joghurt == ["Dip"])
        let byDish = KitchenComponentFilter(searchText: "lachs").groups(of: parts, month: 1)
        #expect(byDish.count == 1 && byDish[0].parts.count == 4)
    }

    @Test("The new chips narrow by diet and season")
    func chips() {
        #expect(KitchenDishCollection.vegetarian.filter == KitchenDishFilter(diet: .vegetarian))
        #expect(KitchenDishCollection.vegan.filter == KitchenDishFilter(diet: .vegan))
        #expect(KitchenDishCollection.seasonal.filter == KitchenDishFilter(seasonalOnly: true))
    }
}
