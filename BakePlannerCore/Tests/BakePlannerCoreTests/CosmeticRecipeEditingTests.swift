//
//  CosmeticRecipeEditingTests.swift
//  BakePlannerCoreTests
//
//  Every add, change, move and remove in CremePlanner's recipe editor:
//  blocks, ways to preserve, positions, alternatives and their parts,
//  steps — by id, with ids that are gone changing nothing, and with the
//  references to removed positions and steps cleared.
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CremePlanner recipe editor: add, change, remove")
struct CosmeticRecipeEditingTests {

    private static func gram(_ amount: Double) -> CosmeticQuantity { CosmeticQuantity(amount, .gram) }

    /// Water and oil in two blocks, a preservation replacing some water,
    /// an alternative of two parts on the oil, three steps in a chain.
    private func sample() -> CosmeticRecipe {
        let water = CosmeticPosition.material("water", Self.gram(60), position: "p-water")
        let oil = CosmeticPosition.material("oil", Self.gram(20), position: "p-oil", alternatives: [
            [.material("butter", Self.gram(10), position: "a-butter"), .material("wax", Self.gram(10), position: "a-wax")],
        ])
        let euxyl = CosmeticPosition.material("euxyl", CosmeticQuantity(1, .drop), position: "p-euxyl",
                                              replaces: .init(positionID: "p-water", quantity: Self.gram(1)))
        return CosmeticRecipe(
            id: "r", name: "Creme", productType: .emulsion,
            blocks: [
                CosmeticBlock(id: "b-water", name: "Wasserphase", positions: [water]),
                CosmeticBlock(id: "b-oil", name: "Fettphase", positions: [oil]),
            ],
            preservations: [CosmeticPreservation(id: "v-euxyl", name: "Euxyl", positions: [euxyl], shelfLifeDays: 90)],
            steps: [
                CosmeticStep(id: "s1", text: "Wasser erwärmen", positionIDs: ["p-water"]),
                CosmeticStep(id: "s2", text: "Fett schmelzen", positionIDs: ["p-oil", "a-butter", "a-wax"]),
                CosmeticStep(id: "s3", text: "Rühren", positionIDs: ["p-euxyl"], after: ["s1", "s2"]),
            ])
    }

    // MARK: Blocks

    @Test("A new block comes last, empty, under its name")
    func addBlock() throws {
        var recipe = sample()
        let id = recipe.addBlock(name: "Wirkstoffe")
        #expect(recipe.blocks.map(\.id) == ["b-water", "b-oil", id])
        let block = try #require(recipe.block(id: id))
        #expect(block.name == "Wirkstoffe")
        #expect(block.positions.isEmpty)
    }

    @Test("A block's name, kind and condition change by id")
    func updateBlock() {
        var recipe = sample()
        recipe.updateBlock(id: "b-oil") {
            $0.name = "Öle"
            $0.kind = .optional
            $0.condition = "bei trockener Haut"
        }
        #expect(recipe.block(id: "b-oil")?.name == "Öle")
        #expect(recipe.block(id: "b-oil")?.kind == .optional)
        #expect(recipe.block(id: "b-oil")?.condition == "bei trockener Haut")
        #expect(recipe.block(id: "b-water")?.name == "Wasserphase")
    }

    @Test("Removing a block takes its positions and what pointed at them",
          arguments: ["b-water", "b-oil"])
    func removeBlock(id: String) {
        var recipe = sample()
        recipe.removeBlock(id: id)
        #expect(recipe.block(id: id) == nil)
        #expect(recipe.blocks.count == 1)
        let gone = id == "b-water" ? ["p-water"] : ["p-oil", "a-butter", "a-wax"]
        for positionID in gone {
            #expect(recipe.position(id: positionID) == nil)
            #expect(!recipe.steps.contains { $0.positionIDs.contains(positionID) })
        }
        // The preservative replaced water: with the water gone, it replaces nothing.
        #expect((recipe.position(id: "p-euxyl")?.replaces == nil) == (id == "b-water"))
    }

    @Test("Removing every block leaves an empty list, steps keep their text")
    func removeAllBlocks() {
        var recipe = sample()
        for id in recipe.blocks.map(\.id) { recipe.removeBlock(id: id) }
        #expect(recipe.blocks.isEmpty)
        #expect(recipe.steps.map(\.text) == ["Wasser erwärmen", "Fett schmelzen", "Rühren"])
        #expect(recipe.steps[0].positionIDs.isEmpty)
        #expect(recipe.steps[1].positionIDs.isEmpty)
    }

    @Test("A block that is gone changes nothing")
    func staleBlock() {
        var recipe = sample()
        recipe.removeBlock(id: "b-oil")
        let before = recipe
        recipe.updateBlock(id: "b-oil") { $0.name = "x" }
        recipe.removeBlock(id: "b-oil")
        let added = recipe.addPosition(.material("x", Self.gram(1)), toBlock: "b-oil")
        #expect(!added)
        #expect(recipe == before)
    }

    // MARK: Ways to preserve

    @Test("A new way to preserve comes last with its shelf life and no preservatives")
    func addPreservation() throws {
        var recipe = sample()
        let id = recipe.addPreservation(name: "Alkohol", shelfLifeDays: 42)
        let added = try #require(recipe.preservation(id: id))
        #expect(recipe.preservations.last?.id == id)
        #expect(added.shelfLifeDays == 42)
        #expect(added.positions.isEmpty)
    }

    @Test("Name, shelf life and storage change by id")
    func updatePreservation() {
        var recipe = sample()
        recipe.updatePreservation(id: "v-euxyl") {
            $0.name = "Euxyl K 900"
            $0.shelfLifeDays = 120
            $0.storage = .room
        }
        let changed = recipe.preservation(id: "v-euxyl")
        #expect(changed?.name == "Euxyl K 900")
        #expect(changed?.shelfLifeDays == 120)
        #expect(changed?.storage == .room)
    }

    @Test("Removing a way to preserve takes its preservative out of the steps")
    func removePreservation() {
        var recipe = sample()
        recipe.removePreservation(id: "v-euxyl")
        #expect(recipe.preservations.isEmpty)
        #expect(recipe.position(id: "p-euxyl") == nil)
        #expect(recipe.step(id: "s3")?.positionIDs == [])
        recipe.removePreservation(id: "v-euxyl")
        #expect(recipe.preservations.isEmpty)
    }

    // MARK: Positions

    @Test("A position is added to a block or a way to preserve and found by id")
    func addPosition() {
        var recipe = sample()
        let toBlock = recipe.addPosition(.material("glycerin", Self.gram(3), position: "p-gly"), toBlock: "b-water")
        let toPreservation = recipe.addPosition(.material("alcohol", Self.gram(5), position: "p-alc"), toPreservation: "v-euxyl")
        #expect(toBlock)
        #expect(toPreservation)
        #expect(recipe.block(id: "b-water")?.positions.map(\.id) == ["p-water", "p-gly"])
        #expect(recipe.preservation(id: "v-euxyl")?.positions.map(\.id) == ["p-euxyl", "p-alc"])
        #expect(recipe.position(id: "p-gly")?.quantity == Self.gram(3))
        #expect(recipe.position(id: "p-alc") != nil)
    }

    @Test("Content, amount, optional, condition and dosing rule change by id, in a block or a preservation")
    func updatePosition() {
        var recipe = sample()
        recipe.updatePosition(id: "p-oil") {
            $0.content = .material(id: "jojoba")
            $0.quantity = Self.gram(25)
            $0.optional = true
            $0.condition = "im Winter"
        }
        recipe.updatePosition(id: "p-euxyl") { $0.followsDosingRule = true }
        let oil = recipe.position(id: "p-oil")
        #expect(oil?.content == .material(id: "jojoba"))
        #expect(oil?.quantity == Self.gram(25))
        #expect(oil?.optional == true)
        #expect(oil?.condition == "im Winter")
        #expect(recipe.position(id: "p-euxyl")?.followsDosingRule == true)
        // Its alternatives stay.
        #expect(oil?.alternatives.count == 1)
    }

    @Test("A preservative's replacement is set, changed and cleared")
    func replacement() {
        var recipe = sample()
        recipe.updatePosition(id: "p-euxyl") { $0.replaces = .init(positionID: "p-oil", quantity: Self.gram(2)) }
        #expect(recipe.position(id: "p-euxyl")?.replaces?.positionID == "p-oil")
        recipe.updatePosition(id: "p-euxyl") { $0.replaces?.quantity = Self.gram(3) }
        #expect(recipe.position(id: "p-euxyl")?.replaces?.quantity == Self.gram(3))
        recipe.updatePosition(id: "p-euxyl") { $0.replaces = nil }
        #expect(recipe.position(id: "p-euxyl")?.replaces == nil)
    }

    @Test("Removing a position drops it from its block, from the steps and as a replaced amount",
          arguments: ["p-water", "p-oil", "p-euxyl"])
    func removePosition(id: String) {
        var recipe = sample()
        recipe.removePosition(id: id)
        #expect(recipe.position(id: id) == nil)
        #expect(!recipe.steps.contains { $0.positionIDs.contains(id) })
        if id == "p-water" { #expect(recipe.position(id: "p-euxyl")?.replaces == nil) }
        if id == "p-oil" {
            // Its alternatives' parts go too.
            #expect(recipe.step(id: "s2")?.positionIDs == [])
        }
        // The others stay.
        #expect(recipe.allPositions.count == sample().allPositions.count - (id == "p-oil" ? 3 : 1))
    }

    @Test("Removing the first, the last and the only position of a block")
    func removeEachPlace() {
        var recipe = sample()
        recipe.addPosition(.material("a", Self.gram(1), position: "p-a"), toBlock: "b-water")
        recipe.addPosition(.material("b", Self.gram(1), position: "p-b"), toBlock: "b-water")
        recipe.removePosition(id: "p-water")
        #expect(recipe.block(id: "b-water")?.positions.map(\.id) == ["p-a", "p-b"])
        recipe.removePosition(id: "p-b")
        #expect(recipe.block(id: "b-water")?.positions.map(\.id) == ["p-a"])
        recipe.removePosition(id: "p-a")
        #expect(recipe.block(id: "b-water")?.positions.isEmpty == true)
        // The block itself stays.
        #expect(recipe.blocks.count == 2)
    }

    @Test("A position that is gone changes nothing")
    func stalePosition() {
        var recipe = sample()
        recipe.removePosition(id: "p-water")
        let before = recipe
        recipe.updatePosition(id: "p-water") { $0.quantity = Self.gram(99) }
        recipe.removePosition(id: "p-water")
        let alternative = recipe.addAlternative(toPosition: "p-water")
        #expect(alternative == nil)
        #expect(recipe == before)
    }

    // MARK: Alternatives

    @Test("A new alternative copies the position's content and amount")
    func addAlternative() throws {
        var recipe = sample()
        let added = recipe.addAlternative(toPosition: "p-water")
        let part = try #require(added)
        let water = try #require(recipe.position(id: "p-water"))
        #expect(water.alternatives.count == 1)
        #expect(water.alternatives[0].map(\.id) == [part])
        #expect(water.alternatives[0][0].content == water.content)
        #expect(water.alternatives[0][0].quantity == water.quantity)
        #expect(part != "p-water")
    }

    @Test("A part is added to the alternative it belongs to")
    func addPart() {
        var recipe = sample()
        let added = recipe.addPart(.material("lanolin", Self.gram(2), position: "a-lan"), toAlternativeHolding: "a-wax", ofPosition: "p-oil")
        #expect(added)
        #expect(recipe.alternative(holding: "a-butter", ofPosition: "p-oil")?.map(\.id) == ["a-butter", "a-wax", "a-lan"])
        let notAdded = recipe.addPart(.material("x", Self.gram(1)), toAlternativeHolding: "gone", ofPosition: "p-oil")
        #expect(!notAdded)
    }

    @Test("A part's content and amount change by id")
    func updatePart() {
        var recipe = sample()
        recipe.updatePart(id: "a-wax", ofPosition: "p-oil") {
            $0.content = .material(id: "candelilla")
            $0.quantity = Self.gram(6)
        }
        let wax = recipe.alternative(holding: "a-wax", ofPosition: "p-oil")?.first { $0.id == "a-wax" }
        #expect(wax?.content == .material(id: "candelilla"))
        #expect(wax?.quantity == Self.gram(6))
        #expect(recipe.alternative(holding: "a-butter", ofPosition: "p-oil")?.first?.quantity == Self.gram(10))
    }

    @Test("Removing a part keeps the alternative; the last part takes it with it")
    func removePart() {
        var recipe = sample()
        recipe.removePart(id: "a-butter", ofPosition: "p-oil")
        #expect(recipe.position(id: "p-oil")?.alternatives.map { $0.map(\.id) } == [["a-wax"]])
        #expect(recipe.step(id: "s2")?.positionIDs == ["p-oil", "a-wax"])
        recipe.removePart(id: "a-wax", ofPosition: "p-oil")
        #expect(recipe.position(id: "p-oil")?.alternatives.isEmpty == true)
        #expect(recipe.step(id: "s2")?.positionIDs == ["p-oil"])
        // Once more: nothing left to remove.
        recipe.removePart(id: "a-wax", ofPosition: "p-oil")
        #expect(recipe.position(id: "p-oil")?.alternatives.isEmpty == true)
    }

    @Test("Removing an alternative takes all its parts and their step entries")
    func removeAlternative() {
        var recipe = sample()
        recipe.addAlternative(toPosition: "p-oil")
        recipe.removeAlternative(holding: "a-wax", ofPosition: "p-oil")
        let alternatives = recipe.position(id: "p-oil")?.alternatives ?? []
        #expect(alternatives.count == 1)
        #expect(!alternatives.joined().contains { $0.id == "a-butter" || $0.id == "a-wax" })
        #expect(recipe.step(id: "s2")?.positionIDs == ["p-oil"])
        recipe.removeAlternative(holding: "a-wax", ofPosition: "p-oil")
        #expect(recipe.position(id: "p-oil")?.alternatives.count == 1)
    }

    // MARK: Steps

    @Test("A new step comes last, with its text")
    func addStep() {
        var recipe = sample()
        let id = recipe.addStep()
        #expect(recipe.steps.last?.id == id)
        #expect(recipe.step(id: id)?.text == "")
        let second = recipe.addStep(text: "Abfüllen")
        #expect(recipe.steps.map(\.id).suffix(2) == [id, second])
    }

    @Test("Text, temperature, times, positions, waiting and tips change by id")
    func updateStep() {
        var recipe = sample()
        recipe.updateStep(id: "s2") {
            $0.text = "Fettphase schmelzen"
            $0.temperature = .init(70, .heatTo)
            $0.waitMinutes = 2...3
            $0.restHours = 12...24
            $0.positionIDs.append("p-water")
            $0.troubleshooting = ["zu dick: Wasser"]
        }
        recipe.updateStep(id: "s3") { $0.after.removeAll { $0 == "s1" } }
        let step = recipe.step(id: "s2")
        #expect(step?.text == "Fettphase schmelzen")
        #expect(step?.temperature == .init(70, .heatTo))
        #expect(step?.waitMinutes == 2...3)
        #expect(step?.restHours == 12...24)
        #expect(step?.positionIDs.contains("p-water") == true)
        #expect(step?.troubleshooting == ["zu dick: Wasser"])
        #expect(recipe.step(id: "s3")?.after == ["s2"])
    }

    @Test("Moving a step up and down; nothing at the ends")
    func moveStep() {
        var recipe = sample()
        recipe.moveStep(id: "s1", by: -1)
        recipe.moveStep(id: "s3", by: 1)
        #expect(recipe.steps.map(\.id) == ["s1", "s2", "s3"])
        recipe.moveStep(id: "s2", by: -1)
        #expect(recipe.steps.map(\.id) == ["s2", "s1", "s3"])
        recipe.moveStep(id: "s2", by: 1)
        #expect(recipe.steps.map(\.id) == ["s1", "s2", "s3"])
        recipe.moveStep(id: "gone", by: 1)
        #expect(recipe.steps.map(\.id) == ["s1", "s2", "s3"])
    }

    @Test("A step moved before one it waited for no longer waits for it")
    func moveClearsWaiting() {
        var recipe = sample()
        recipe.moveStep(id: "s3", by: -1)
        #expect(recipe.steps.map(\.id) == ["s1", "s3", "s2"])
        #expect(recipe.step(id: "s3")?.after == ["s1"])
        recipe.moveStep(id: "s3", by: -1)
        #expect(recipe.step(id: "s3")?.after == [])
    }

    @Test("Removing a step: the steps that waited for it no longer do",
          arguments: ["s1", "s2", "s3"])
    func removeStep(id: String) {
        var recipe = sample()
        recipe.removeStep(id: id)
        #expect(recipe.step(id: id) == nil)
        #expect(recipe.steps.count == 2)
        #expect(!recipe.steps.contains { $0.after.contains(id) })
    }

    @Test("Removing every step, and a step that is gone")
    func removeAllSteps() {
        var recipe = sample()
        for id in recipe.steps.map(\.id) { recipe.removeStep(id: id) }
        #expect(recipe.steps.isEmpty)
        recipe.removeStep(id: "s1")
        recipe.updateStep(id: "s1") { $0.text = "x" }
        #expect(recipe.steps.isEmpty)
        // Positions are untouched by removing steps.
        #expect(recipe.allPositions.count == sample().allPositions.count)
    }

    // MARK: A whole session

    @Test("A session of adds, changes and removals keeps the recipe consistent")
    func session() throws {
        var recipe = sample()
        let block = recipe.addBlock(name: "Duft")
        let scent = CosmeticPosition.material("lavender", CosmeticQuantity(5, .drop))
        recipe.addPosition(scent, toBlock: block)
        let step = recipe.addStep(text: "Duft dazu")
        recipe.updateStep(id: step) { $0.positionIDs = [scent.id]; $0.after = ["s3"] }
        let added = recipe.addAlternative(toPosition: scent.id)
        let part = try #require(added)
        recipe.updatePart(id: part, ofPosition: scent.id) { $0.content = .material(id: "rose") }
        recipe.removeBlock(id: "b-water")
        recipe.moveStep(id: step, by: -1)
        recipe.removeStep(id: "s3")
        recipe.removePart(id: part, ofPosition: scent.id)

        #expect(recipe.blocks.map(\.name) == ["Fettphase", "Duft"])
        #expect(recipe.steps.map(\.id) == ["s1", "s2", step])
        #expect(recipe.step(id: step)?.positionIDs == [scent.id])
        #expect(recipe.step(id: step)?.after == [])
        #expect(recipe.position(id: scent.id)?.alternatives.isEmpty == true)
        #expect(recipe.position(id: "p-euxyl")?.replaces == nil)
        // Every id a step names still exists.
        let ids = Set(recipe.allPositions.map(\.id))
        #expect(recipe.steps.allSatisfy { $0.positionIDs.allSatisfy(ids.contains) })
        let stepIDs = recipe.steps.map(\.id)
        for (index, step) in recipe.steps.enumerated() {
            #expect(step.after.allSatisfy { stepIDs.prefix(index).contains($0) })
        }
    }
}
