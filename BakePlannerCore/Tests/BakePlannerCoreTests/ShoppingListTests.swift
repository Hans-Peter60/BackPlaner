//
//  ShoppingListTests.swift
//  BakePlannerCoreTests
//
//  Amounts on the shopping list at the chosen serving scale, eggs counted
//  by the piece included (the unit table comes with the package).
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Shopping list: amounts at the chosen serving scale")
struct ShoppingListScalingTests {

    @Test("Eggs are counted by the piece in every language", arguments: ["Eier", "eggs", "œufs", "oeufs"])
    func eggsInAnyLanguage(name: String) {
        let amount = ShoppingListAmount.forShoppingList(name: name, unit: "g", weight: 120, num: 0, denom: 0)
        #expect(amount.unit == ShoppingListAmount.pieceUnit)
        #expect(amount.weight == 2)
    }

    @Test("Eggs by weight are doubled before they become pieces")
    func eggsScaleThenCount() {
        // 120 g of eggs is two; at ×2 the list has to ask for four.
        let scaled = ShoppingListAmount.scaled(weight: 120, num: 0, denom: 0, by: 2)
        let amount = ShoppingListAmount.forShoppingList(name: "Eier", unit: "g", weight: scaled.weight, num: 0, denom: 0)
        #expect(amount.unit == ShoppingListAmount.pieceUnit)
        #expect(amount.weight == 4)
    }

    @Test("A weight is multiplied by the factor")
    func weightScales() {
        let scaled = ShoppingListAmount.scaled(weight: 500, num: 0, denom: 0, by: 2)
        #expect(scaled.weight == 1000)
        #expect(scaled.num == 0)
        #expect(scaled.denom == 0)
    }

    @Test("Factor 1 leaves everything untouched")
    func factorOneIsIdentity() {
        let scaled = ShoppingListAmount.scaled(weight: 0, num: 1, denom: 2, by: 1)
        #expect(scaled.weight == 0)
        #expect(scaled.num == 1)
        #expect(scaled.denom == 2)
    }

    @Test("A fraction stays a fraction at a half step", arguments: [
        // 1/2 Würfel ×2 = 1 Würfel; ×1.5 = 3/4; ×0.5 = 1/4
        (1, 2, 2.0, 1, 1),
        (1, 2, 1.5, 3, 4),
        (1, 2, 0.5, 1, 4),
        (3, 4, 2.0, 3, 2)
    ])
    func fractionAtHalfStep(num: Int, denom: Int, scale: Double, expectedNum: Int, expectedDenom: Int) {
        let scaled = ShoppingListAmount.scaled(weight: 0, num: num, denom: denom, by: scale)
        #expect(scaled.weight == 0)
        #expect(scaled.num == expectedNum)
        #expect(scaled.denom == expectedDenom)
    }

    @Test("At a free scale a fraction becomes a decimal amount")
    func fractionAtFreeScale() {
        let scaled = ShoppingListAmount.scaled(weight: 0, num: 1, denom: 2, by: 1.37)
        #expect(abs(scaled.weight - 0.685) < 0.0001)
        #expect(scaled.num == 0)
        #expect(scaled.denom == 0)
    }

    @Test("Water, salt and starters stay off the list in any language", arguments: [
        "Wasser", "Schüttwasser", "Wasser (lauwarm)", "water", "Mixing water", "eau", "eau tiède",
        "Salz", "Meersalz", "salt", "sea salt", "sel", "Anstellgut", "Anstellgut TA 150", "Sauerteig",
        "Roggensauerteig", "Sourdough starter", "levain", "Lievito Madre", "Poolish", "ASG"
    ])
    func notBought(name: String) {
        #expect(!ShoppingListAmount.belongsOnList(name: name), "\(name)")
    }

    @Test("Everything else is bought — including what merely sounds like water or salt", arguments: [
        "Weizenmehl 550", "Rosenwasser", "Kokosmilch", "salted butter", "Sellerie", "Sauerteigpulver",
        "Sauerteigextrakt", "Hefe", "Eier", "Milch", "Bier"
    ])
    func bought(name: String) {
        #expect(ShoppingListAmount.belongsOnList(name: name), "\(name)")
    }

}

@Suite("Shopping list: rows that stand for another component")
struct ShoppingListComponentProductTests {

    @Test("A row taking over another component is not bought, the component's own ingredient is")
    func componentProduct() {
        let names = ["Brühstück", "Kartoffeln (gekocht)", "Hauptteig"]
        #expect(ShoppingListAmount.standsForAnotherComponent(name: "Gesamte Kartoffeln (gekocht)", weight: 0, num: 1, denom: 1,
                                                             componentIndex: 2, componentNames: names))
        #expect(!ShoppingListAmount.standsForAnotherComponent(name: "Kartoffeln", weight: 104, num: 0, denom: 0,
                                                              componentIndex: 1, componentNames: names))
        #expect(!ShoppingListAmount.standsForAnotherComponent(name: "Butter", weight: 12, num: 0, denom: 0,
                                                              componentIndex: 2, componentNames: names))
    }
}
