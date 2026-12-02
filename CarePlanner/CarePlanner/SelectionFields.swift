//
//  SelectionFields.swift
//  CarePlanner
//
//  The choices a recipe offers – scent, optional parts, alternatives,
//  preservation – as form rows on a selection: on the recipe page and for
//  each recipe of a stirring day.
//

import BakePlannerCore
import SwiftUI

struct SelectionFields: View {

    let recipe: CosmeticRecipe
    @Binding var selection: CosmeticSelection

    @Environment(CareLibrary.self) private var library


    static func hasChoices(_ recipe: CosmeticRecipe) -> Bool {
        recipe.blocks.contains { $0.kind != .fixed }
            || recipe.blocks.flatMap(\.positions).contains { $0.optional || !$0.alternatives.isEmpty }
            || !recipe.preservations.isEmpty
    }

    var body: some View {
        let materials = library.materialsByID
        let recipes = library.recipesByID
        ForEach(choiceGroups(recipe), id: \.self) { group in
            let blocks = recipe.blocks.filter { $0.kind == .choice(group: group) }
            Picker(group, selection: Binding(get: { selection.choices[group] ?? blocks.first?.id ?? "" },
                                             set: { selection.choices[group] = $0 })) {
                ForEach(blocks) { Text($0.name).tag($0.id) }
            }
        }
        ForEach(recipe.blocks.filter { $0.kind == .optional }) { block in
            Toggle(isOn: included(block.id)) {
                labelWithCondition(block.name, block.condition)
            }
        }
        ForEach(recipe.blocks.filter(isActive).flatMap(\.positions)) { position in
            if position.optional {
                Toggle(isOn: included(position.id)) {
                    labelWithCondition(CareFormat.name(of: position.content, materials: materials, recipes: recipes), position.condition)
                }
            }
            if !position.alternatives.isEmpty {
                Picker(CareFormat.name(of: position.content, materials: materials, recipes: recipes),
                       selection: Binding(get: { selection.alternatives[position.id] ?? 0 },
                                          set: { selection.alternatives[position.id] = $0 })) {
                    Text(CareFormat.name(of: position.content, materials: materials, recipes: recipes)).tag(0)
                    ForEach(Array(position.alternatives.enumerated()), id: \.offset) { index, group in
                        Text(group.map { CareFormat.name(of: $0.content, materials: materials, recipes: recipes) }
                            .formatted(.list(type: .and))).tag(index + 1)
                    }
                }
            }
        }
        if !recipe.preservations.isEmpty {
            Picker("Konservierung", selection: $selection.preservationID) {
                Text("keine").tag(String?.none)
                ForEach(recipe.preservations) { Text($0.name).tag(Optional($0.id)) }
            }
        }
    }

    private func labelWithCondition(_ name: String, _ condition: String) -> some View {
        VStack(alignment: .leading) {
            Text(name)
            if !condition.isEmpty {
                Text(condition).font(.footnote).foregroundStyle(Theme.subtitle)
            }
        }
    }

    private func choiceGroups(_ recipe: CosmeticRecipe) -> [String] {
        var groups: [String] = []
        for block in recipe.blocks {
            if case .choice(let group) = block.kind, !groups.contains(group) { groups.append(group) }
        }
        return groups
    }

    private func included(_ id: String) -> Binding<Bool> {
        Binding(get: { selection.included.contains(id) },
                set: { if $0 { selection.included.insert(id) } else { selection.included.remove(id) } })
    }


    private func isActive(_ block: CosmeticBlock) -> Bool {
        switch block.kind {
        case .fixed: return true
        case .optional: return selection.included.contains(block.id)
        case .choice(let group):
            let first = recipe.blocks.first { $0.kind == block.kind }?.id
            return (selection.choices[group] ?? first) == block.id
        }
    }
}
