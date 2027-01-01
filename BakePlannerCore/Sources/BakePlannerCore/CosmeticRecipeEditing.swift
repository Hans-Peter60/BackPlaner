//
//  CosmeticRecipeEditing.swift
//  BakePlannerCore
//
//  Adding, changing and removing the parts of a cosmetic recipe in an
//  editor: blocks, ways to preserve, positions, alternatives and steps.
//  Everything is reached by id, never by index, and an id that is gone
//  (a row removed while the list redraws it once more) changes nothing —
//  CremePlanner's Android editor relies on that (Compose draws a removed
//  row once more after it is gone). Removing a position also drops what
//  pointed at it: a step adding it, a preservative replacing it.
//

import Foundation

extension CosmeticRecipe {

    // MARK: Blocks

    public func block(id: String) -> CosmeticBlock? {
        blocks.first { $0.id == id }
    }

    /// A new, empty block at the end; its id.
    @discardableResult
    public mutating func addBlock(name: String) -> String {
        let block = CosmeticBlock(name: name, positions: [])
        blocks.append(block)
        return block.id
    }

    public mutating func updateBlock(id: String, _ change: (inout CosmeticBlock) -> Void) {
        guard let index = blocks.firstIndex(where: { $0.id == id }) else { return }
        change(&blocks[index])
    }

    /// Removes the block with its positions and what pointed at them.
    public mutating func removeBlock(id: String) {
        guard let block = block(id: id) else { return }
        blocks.removeAll { $0.id == id }
        dropReferences(to: Set(block.positions.flatMap(Self.ids(in:))))
    }

    // MARK: Ways to preserve

    public func preservation(id: String) -> CosmeticPreservation? {
        preservations.first { $0.id == id }
    }

    /// A new way to preserve without preservatives; its id.
    @discardableResult
    public mutating func addPreservation(name: String, shelfLifeDays: Int = 90) -> String {
        let preservation = CosmeticPreservation(name: name, shelfLifeDays: shelfLifeDays)
        preservations.append(preservation)
        return preservation.id
    }

    public mutating func updatePreservation(id: String, _ change: (inout CosmeticPreservation) -> Void) {
        guard let index = preservations.firstIndex(where: { $0.id == id }) else { return }
        change(&preservations[index])
    }

    public mutating func removePreservation(id: String) {
        guard let preservation = preservation(id: id) else { return }
        preservations.removeAll { $0.id == id }
        dropReferences(to: Set(preservation.positions.flatMap(Self.ids(in:))))
    }

    // MARK: Positions

    /// The position with `id` in a block or a way to preserve.
    public func position(id: String) -> CosmeticPosition? {
        for block in blocks { if let found = block.positions.first(where: { $0.id == id }) { return found } }
        for preservation in preservations { if let found = preservation.positions.first(where: { $0.id == id }) { return found } }
        return nil
    }

    /// Adds `position` at the end of the block with `id`; false when that block is gone.
    @discardableResult
    public mutating func addPosition(_ position: CosmeticPosition, toBlock id: String) -> Bool {
        guard let index = blocks.firstIndex(where: { $0.id == id }) else { return false }
        blocks[index].positions.append(position)
        return true
    }

    /// Adds `position` at the end of the way to preserve with `id`; false when it is gone.
    @discardableResult
    public mutating func addPosition(_ position: CosmeticPosition, toPreservation id: String) -> Bool {
        guard let index = preservations.firstIndex(where: { $0.id == id }) else { return false }
        preservations[index].positions.append(position)
        return true
    }

    /// Changes the position with `id` wherever it is.
    public mutating func updatePosition(id: String, _ change: (inout CosmeticPosition) -> Void) {
        for b in blocks.indices {
            if let p = blocks[b].positions.firstIndex(where: { $0.id == id }) { change(&blocks[b].positions[p]); return }
        }
        for v in preservations.indices {
            if let p = preservations[v].positions.firstIndex(where: { $0.id == id }) { change(&preservations[v].positions[p]); return }
        }
    }

    /// Removes the position with `id`, its alternatives and what pointed at them.
    public mutating func removePosition(id: String) {
        guard let position = position(id: id) else { return }
        for b in blocks.indices { blocks[b].positions.removeAll { $0.id == id } }
        for v in preservations.indices { preservations[v].positions.removeAll { $0.id == id } }
        dropReferences(to: Set(Self.ids(in: position)))
    }

    // MARK: Alternatives

    /// A new alternative for the position with `id`: one part, a copy of
    /// the position's content and amount. Its first part's id.
    @discardableResult
    public mutating func addAlternative(toPosition id: String) -> String? {
        var added: String?
        updatePosition(id: id) { position in
            let part = CosmeticPosition(position.content, position.quantity)
            position.alternatives.append([part])
            added = part.id
        }
        return added
    }

    /// The alternative of the position `positionID` that holds the part `partID`.
    public func alternative(holding partID: String, ofPosition positionID: String) -> [CosmeticPosition]? {
        position(id: positionID)?.alternatives.first { $0.contains { $0.id == partID } }
    }

    /// Removes the whole alternative that holds the part `partID`.
    public mutating func removeAlternative(holding partID: String, ofPosition positionID: String) {
        var removed: [String] = []
        updatePosition(id: positionID) { position in
            guard let group = position.alternatives.firstIndex(where: { $0.contains { $0.id == partID } }) else { return }
            removed = position.alternatives[group].map(\.id)
            position.alternatives.remove(at: group)
        }
        dropReferences(to: Set(removed))
    }

    /// Adds `part` to the alternative that holds `partID` (e.g. cocoa butter
    /// and beeswax in place of one wax); false when that alternative is gone.
    @discardableResult
    public mutating func addPart(_ part: CosmeticPosition, toAlternativeHolding partID: String,
                                 ofPosition positionID: String) -> Bool {
        var added = false
        updatePosition(id: positionID) { position in
            guard let group = position.alternatives.firstIndex(where: { $0.contains { $0.id == partID } }) else { return }
            position.alternatives[group].append(part)
            added = true
        }
        return added
    }

    public mutating func updatePart(id partID: String, ofPosition positionID: String,
                                    _ change: (inout CosmeticPosition) -> Void) {
        updatePosition(id: positionID) { position in
            for group in position.alternatives.indices {
                if let index = position.alternatives[group].firstIndex(where: { $0.id == partID }) {
                    change(&position.alternatives[group][index])
                    return
                }
            }
        }
    }

    /// Removes one part of an alternative; the last part takes the whole
    /// alternative with it, so no empty alternative is left behind.
    public mutating func removePart(id partID: String, ofPosition positionID: String) {
        var removed = false
        updatePosition(id: positionID) { position in
            guard let group = position.alternatives.firstIndex(where: { $0.contains { $0.id == partID } }) else { return }
            position.alternatives[group].removeAll { $0.id == partID }
            if position.alternatives[group].isEmpty { position.alternatives.remove(at: group) }
            removed = true
        }
        if removed { dropReferences(to: [partID]) }
    }

    // MARK: Steps

    public func step(id: String) -> CosmeticStep? {
        steps.first { $0.id == id }
    }

    /// A new, empty step at the end; its id.
    @discardableResult
    public mutating func addStep(text: String = "") -> String {
        let step = CosmeticStep(text: text)
        steps.append(step)
        return step.id
    }

    public mutating func updateStep(id: String, _ change: (inout CosmeticStep) -> Void) {
        guard let index = steps.firstIndex(where: { $0.id == id }) else { return }
        change(&steps[index])
    }

    /// Moves the step one place up (`by: -1`) or down (`by: 1`); nothing at either end.
    public mutating func moveStep(id: String, by offset: Int) {
        guard let index = steps.firstIndex(where: { $0.id == id }) else { return }
        let target = index + offset
        guard offset != 0, steps.indices.contains(target) else { return }
        let step = steps.remove(at: index)
        steps.insert(step, at: target)
        // A step only waits for earlier ones (the editor offers no others):
        // what the move put behind a step drops out of its list.
        var earlier = Set<String>()
        for index in steps.indices {
            steps[index].after.removeAll { !earlier.contains($0) }
            earlier.insert(steps[index].id)
        }
    }

    /// Removes the step; the steps that waited for it no longer do.
    public mutating func removeStep(id: String) {
        guard steps.contains(where: { $0.id == id }) else { return }
        steps.removeAll { $0.id == id }
        for index in steps.indices { steps[index].after.removeAll { $0 == id } }
    }

    // MARK: References

    /// The ids of a position and of all parts of its alternatives.
    static func ids(in position: CosmeticPosition) -> [String] {
        [position.id] + position.alternatives.flatMap { $0.map(\.id) }
    }

    /// Steps no longer add removed positions, and a preservative no longer
    /// replaces an amount of one.
    mutating func dropReferences(to ids: Set<String>) {
        guard !ids.isEmpty else { return }
        for index in steps.indices { steps[index].positionIDs.removeAll { ids.contains($0) } }
        func clear(_ position: inout CosmeticPosition) {
            if let replaced = position.replaces?.positionID, ids.contains(replaced) { position.replaces = nil }
        }
        for b in blocks.indices {
            for p in blocks[b].positions.indices { clear(&blocks[b].positions[p]) }
        }
        for v in preservations.indices {
            for p in preservations[v].positions.indices { clear(&preservations[v].positions[p]) }
        }
    }
}
