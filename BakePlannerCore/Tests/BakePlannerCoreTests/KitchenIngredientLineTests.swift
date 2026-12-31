//
//  KitchenIngredientLineTests.swift
//  BakePlannerCoreTests
//
//  A step's ingredients on one line: an amount never parts from its unit
//  and its ingredient, a break falls only after a "·".
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: a step's ingredients on one line")
struct KitchenIngredientLineTests {

    private let german = Locale(identifier: "de_DE")
    private let space = "\u{00A0}"

    @Test("Amount, unit and name hold together; the name's own words and the note may wrap")
    func unbrokenLine() {
        let oil = KitchenIngredient(name: "Olivenöl", amount: 3, unit: "EL")
        #expect(oil.unbrokenLine(locale: german) == "3\(space)EL\(space)Olivenöl")
        let tomatoes = KitchenIngredient(name: "Stückige Tomaten", amount: 400, unit: "g", note: "aus der Dose")
        #expect(tomatoes.unbrokenLine(locale: german) == "400\(space)g\(space)Stückige Tomaten (aus der Dose)")
        let onion = KitchenIngredient(name: "Zwiebel", amount: 1.5)
        #expect(onion.unbrokenLine(locale: german) == "1,5\(space)Zwiebel")
        #expect(KitchenIngredient(name: "Salz").unbrokenLine(locale: german) == "Salz")
        // Without the breaks it reads as the plain line.
        #expect(tomatoes.unbrokenLine(locale: german).replacingOccurrences(of: space, with: " ") == tomatoes.line(locale: german))
    }

    @Test("Several ingredients: a break only after a dot")
    func stepLine() {
        let ingredients = [
            KitchenIngredient(name: "Senf", amount: 1, unit: "TL"),
            KitchenIngredient(name: "Olivenöl", amount: 3, unit: "EL"),
            KitchenIngredient(name: "Salz"),
        ]
        #expect(ingredients.stepLine(locale: german) == "1\(space)TL\(space)Senf\(space)· 3\(space)EL\(space)Olivenöl\(space)· Salz")
        #expect([KitchenIngredient]().stepLine(locale: german).isEmpty)
    }
}
