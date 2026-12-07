import BakePlannerCore
import SwiftUI

/// The choices a recipe offers – scent, optional parts, alternatives,
/// preservation – as form rows on a selection, as on the iPhone.
struct SelectionFields: View {
    let library: CareLibrary
    let recipe: CosmeticRecipe
    @Binding var selection: CosmeticSelection
    @Environment(\.colorScheme) var colorScheme

    static func hasChoices(_ recipe: CosmeticRecipe) -> Bool {
        recipe.blocks.contains { $0.kind != .fixed }
            || recipe.blocks.flatMap { $0.positions }.contains { $0.optional || !$0.alternatives.isEmpty }
            || !recipe.preservations.isEmpty
    }

    var body: some View {
        let materials = library.materialsByID
        let recipes = library.recipesByID
        ForEach(choiceGroups, id: \.self) { group in
            let blocks = recipe.blocks.filter { $0.kind == .choice(group: group) }
            Picker(group, selection: Binding(get: { selection.choices[group] ?? blocks.first?.id ?? "" },
                                             set: { selection.choices[group] = $0 })) {
                ForEach(blocks, id: \.id) { block in
                    Text(block.name).tag(block.id)
                }
            }
        }
        ForEach(recipe.blocks.filter { $0.kind == .optional }, id: \.id) { block in
            Toggle(isOn: included(block.id)) {
                labelWithCondition(block.name, block.condition)
            }
        }
        ForEach(recipe.blocks.filter(isActive).flatMap { $0.positions }, id: \.id) { position in
            let name = CareFormat.name(of: position.content, materials: materials, recipes: recipes)
            if position.optional {
                Toggle(isOn: included(position.id)) {
                    labelWithCondition(name, position.condition)
                }
            }
            if !position.alternatives.isEmpty {
                Picker(name, selection: Binding(get: { selection.alternatives[position.id] ?? 0 },
                                                set: { selection.alternatives[position.id] = $0 })) {
                    Text(name).tag(0)
                    ForEach(alternativeChoices(position, materials: materials, recipes: recipes), id: \.number) { choice in
                        Text(choice.name).tag(choice.number)
                    }
                }
            }
        }
        if !recipe.preservations.isEmpty {
            // "" stands for none: Skip's pickers take no optional tags.
            Picker(String(localized: "Konservierung", bundle: .module),
                   selection: Binding(get: { selection.preservationID ?? "" },
                                      set: { selection.preservationID = $0.isEmpty ? nil : $0 })) {
                Text(String(localized: "keine", bundle: .module)).tag("")
                ForEach(recipe.preservations, id: \.id) { preservation in
                    Text(preservation.name).tag(preservation.id)
                }
            }
        }
    }

    struct AlternativeChoice {
        var number: Int
        var name: String
    }

    /// The alternatives of a position, numbered from 1 (0 is the position itself).
    func alternativeChoices(_ position: CosmeticPosition, materials: [String: CosmeticMaterial],
                            recipes: [String: CosmeticRecipe]) -> [AlternativeChoice] {
        var choices: [AlternativeChoice] = []
        for (index, group) in position.alternatives.enumerated() {
            let names = group.map { CareFormat.name(of: $0.content, materials: materials, recipes: recipes) }
            choices.append(AlternativeChoice(number: index + 1, name: names.joined(separator: " + ")))
        }
        return choices
    }

    func labelWithCondition(_ name: String, _ condition: String) -> some View {
        VStack(alignment: .leading) {
            Text(name)
            if !condition.isEmpty {
                Text(condition)
                    .font(.footnote)
                    .foregroundStyle(Palette.subtitle(colorScheme))
            }
        }
    }

    var choiceGroups: [String] {
        var groups: [String] = []
        for block in recipe.blocks {
            if case .choice(let group) = block.kind, !groups.contains(group) { groups.append(group) }
        }
        return groups
    }

    func included(_ id: String) -> Binding<Bool> {
        Binding(get: { selection.included.contains(id) },
                set: { if $0 { selection.included.insert(id) } else { selection.included.remove(id) } })
    }

    func isActive(_ block: CosmeticBlock) -> Bool {
        CosmeticRecipeChoices.isActive(block, in: recipe, selection: selection)
    }
}

/// Which blocks a selection takes, shared by the recipe page and the fields.
enum CosmeticRecipeChoices {
    static func isActive(_ block: CosmeticBlock, in recipe: CosmeticRecipe, selection: CosmeticSelection) -> Bool {
        switch block.kind {
        case .fixed: return true
        case .optional: return selection.included.contains(block.id)
        case .choice(let group):
            let first = recipe.blocks.first { $0.kind == block.kind }?.id
            return (selection.choices[group] ?? first) == block.id
        }
    }
}
