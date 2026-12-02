//
//  CosmeticRecipeShare.swift
//  BakePlannerCore
//
//  One CremePlanner recipe as a file to send (.cremeplanner, "kind" =
//  "recipe"): the recipe, the intermediates it uses, every raw material
//  they name with its densities, INCI names and notes, and the photo. The
//  person receiving it keeps what they have: a raw material they already
//  have — by id, or by name and synonym however it is spelled — is used,
//  so is an intermediate with the same formula; only what is new is added.
//  Backups (CosmeticBackup) are a file of their own kind.
//

import Foundation

public struct CosmeticRecipeShare: Equatable, Sendable, Codable {

    public static let currentFormat = 1
    public static let kindName = "recipe"

    public var format: Int
    public var app: String
    public var kind: String
    public var recipe: CosmeticRecipe
    public var intermediates: [CosmeticRecipe]
    public var materials: [CosmeticMaterial]
    public var photos: [String: Data]?

    public enum ReadError: Error, Equatable {
        case notARecipe
        case newerFormat(found: Int, supported: Int)
    }

    /// The file for `recipe`, taking along the intermediates and raw
    /// materials it needs and the photos (recipe and intermediates).
    public static func make(_ recipe: CosmeticRecipe, recipes: [String: CosmeticRecipe], materials: [String: CosmeticMaterial],
                            photo: (String) -> Data? = { _ in nil }) -> CosmeticRecipeShare {
        // Every intermediate the recipe needs, also those inside its
        // intermediates (a cream → fat phase → base), each once.
        var intermediates: [CosmeticRecipe] = []
        var queue = [recipe]
        while !queue.isEmpty {
            let next = queue.removeFirst()
            for position in next.allPositions {
                if case .intermediate(let id) = position.content, let intermediate = recipes[id], intermediate.id != recipe.id,
                   !intermediates.contains(where: { $0.id == id }) {
                    intermediates.append(intermediate)
                    queue.append(intermediate)
                }
            }
        }
        var materialIDs: [String] = []
        for position in ([recipe] + intermediates).flatMap(\.allPositions) {
            if case .material(let id) = position.content, !materialIDs.contains(id) { materialIDs.append(id) }
        }
        var photos: [String: Data] = [:]
        for id in ([recipe] + intermediates).compactMap(\.photoID) {
            if let data = photo(id) { photos[id] = data }
        }
        return CosmeticRecipeShare(format: currentFormat, app: CosmeticBackup.appName, kind: kindName, recipe: recipe,
                                   intermediates: intermediates, materials: materialIDs.compactMap { materials[$0] },
                                   photos: photos.isEmpty ? nil : photos)
    }

    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        return try encoder.encode(self)
    }

    public static func decode(_ data: Data) throws -> CosmeticRecipeShare {
        struct Head: Decodable { var format: Int?; var app: String?; var kind: String? }
        guard let head = try? JSONDecoder().decode(Head.self, from: data), head.app == CosmeticBackup.appName,
              head.kind == kindName, let format = head.format else { throw ReadError.notARecipe }
        guard format <= currentFormat else { throw ReadError.newerFormat(found: format, supported: currentFormat) }
        do {
            return try JSONDecoder().decode(CosmeticRecipeShare.self, from: data)
        } catch {
            throw ReadError.notARecipe
        }
    }

    /// Whether the data is a shared recipe rather than a backup, to open it right.
    public static func isRecipe(_ data: Data) -> Bool {
        struct Head: Decodable { var app: String?; var kind: String? }
        let head = try? JSONDecoder().decode(Head.self, from: data)
        return head?.app == CosmeticBackup.appName && head?.kind == kindName
    }

    /// "Handcreme.cremeplanner", without characters a file name cannot hold.
    public static func fileName(for recipe: CosmeticRecipe) -> String {
        let cleaned = recipe.name.components(separatedBy: CharacterSet(charactersIn: "/\\:?*\"<>|")).joined(separator: "-")
            .trimmingCharacters(in: .whitespaces)
        return (cleaned.isEmpty ? "Rezept" : cleaned) + "." + CosmeticBackup.fileExtension
    }
}

/// What keeping a shared recipe adds and reuses.
public struct CosmeticShareImport: Sendable {
    /// Raw materials to add (none of the person's matched them).
    public var newMaterials: [CosmeticMaterial]
    /// Recipes to keep: new intermediates first, then the recipe; empty
    /// when the recipe was there already.
    public var recipes: [CosmeticRecipe]
    /// The person's intermediates used instead of the shared ones.
    public var reusedIntermediates: [CosmeticRecipe]
    /// Photos to write, by file name.
    public var photos: [String: Data]
    /// The recipe was there already (same id); nothing is changed.
    public var alreadyThere: Bool

    /// How a shared recipe fits into what the person has.
    public static func plan(_ share: CosmeticRecipeShare, materials: [CosmeticMaterial],
                            recipes: [CosmeticRecipe]) -> CosmeticShareImport {
        if recipes.contains(where: { $0.id == share.recipe.id && $0.isIntermediate == share.recipe.isIntermediate }) {
            return CosmeticShareImport(newMaterials: [], recipes: [], reusedIntermediates: [], photos: [:], alreadyThere: true)
        }
        // Raw materials: by id, else by name and synonym, else new.
        var byKey: [String: String] = [:]
        for material in materials {
            for name in [material.name] + material.synonyms {
                let key = CosmeticNameKey.key(name)
                if !key.isEmpty, byKey[key] == nil { byKey[key] = material.id }
            }
        }
        let known = Set(materials.map(\.id))
        var materialMap: [String: String] = [:]
        var newMaterials: [CosmeticMaterial] = []
        for material in share.materials {
            if known.contains(material.id) {
                materialMap[material.id] = material.id
            } else if let match = ([material.name] + material.synonyms).lazy.compactMap({ byKey[CosmeticNameKey.key($0)] }).first {
                materialMap[material.id] = match
            } else {
                newMaterials.append(material)
                materialMap[material.id] = material.id
            }
        }
        func remapMaterials(_ recipe: CosmeticRecipe) -> CosmeticRecipe {
            materialMap.reduce(recipe) { result, pair in pair.key == pair.value ? result : result.replacingMaterial(pair.key, with: pair.value) }
        }
        // Intermediates: by id, else the same formula, else new.
        let allMaterials = Dictionary((materials + newMaterials).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let existingIntermediates = recipes.filter(\.isIntermediate)
        // An id the person already uses for something else must not be
        // overwritten: the shared entry then gets a fresh one.
        let takenIDs = Set(recipes.map(\.id))
        var intermediateMap: [String: String] = [:]
        var reused: [CosmeticRecipe] = []
        var toKeep: [CosmeticRecipe] = []
        for intermediate in share.intermediates.map(remapMaterials) {
            if let same = existingIntermediates.first(where: { $0.id == intermediate.id })
                ?? existingIntermediates.first(where: { CosmeticImport.sameFormula(intermediate, $0, materials: allMaterials) }) {
                intermediateMap[intermediate.id] = same.id
                if !reused.contains(same) { reused.append(same) }
            } else if takenIDs.contains(intermediate.id) {
                let fresh = CosmeticRecipe(copying: intermediate, id: UUID().uuidString)
                intermediateMap[intermediate.id] = fresh.id
                toKeep.append(fresh)
            } else {
                intermediateMap[intermediate.id] = intermediate.id
                toKeep.append(intermediate)
            }
        }
        var recipe = remapMaterials(share.recipe)
        if takenIDs.contains(recipe.id) { recipe = CosmeticRecipe(copying: recipe, id: UUID().uuidString) }
        // The new ids hold inside the intermediates too, not only in the product.
        func remapIntermediates(_ recipe: CosmeticRecipe) -> CosmeticRecipe {
            intermediateMap.reduce(recipe) { result, pair in
                pair.key == pair.value ? result : result.replacingIntermediate(pair.key, with: pair.value)
            }
        }
        toKeep = toKeep.map(remapIntermediates)
        toKeep.append(remapIntermediates(recipe))
        let photoIDs = Set(toKeep.compactMap(\.photoID))
        return CosmeticShareImport(newMaterials: newMaterials, recipes: toKeep, reusedIntermediates: reused,
                                   photos: (share.photos ?? [:]).filter { photoIDs.contains($0.key) }, alreadyThere: false)
    }
}

extension CosmeticRecipe {

    /// The recipe with every position of intermediate `oldID` naming `newID`.
    public func replacingIntermediate(_ oldID: String, with newID: String) -> CosmeticRecipe {
        var recipe = self
        func replace(_ position: inout CosmeticPosition) {
            if position.content == .intermediate(recipeID: oldID) { position.content = .intermediate(recipeID: newID) }
            for group in position.alternatives.indices {
                for part in position.alternatives[group].indices { replace(&position.alternatives[group][part]) }
            }
        }
        for block in recipe.blocks.indices {
            for index in recipe.blocks[block].positions.indices { replace(&recipe.blocks[block].positions[index]) }
        }
        for option in recipe.preservations.indices {
            for index in recipe.preservations[option].positions.indices { replace(&recipe.preservations[option].positions[index]) }
        }
        return recipe
    }
}
