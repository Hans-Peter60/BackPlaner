//
//  CloudCosmeticImport.swift
//  BakePlannerCore
//
//  What the cloud AI answers when it reads a home-made cosmetics recipe
//  for CarePlanner (Cloud Function analyzeCosmeticRecipe), and the recipes
//  built from it: an intermediate made on stock becomes a recipe of its
//  own, raw materials are matched by name and synonym to those the person
//  has, unknown ones are added with the category the model suggests, and
//  every index is checked, so a confused answer drops a link rather than
//  pointing at the wrong ingredient. Every field may be missing.
//

import Foundation

public struct CloudCosmeticAnalysis: Decodable, Sendable {
    public let recipe: CloudCosmeticRecipe
    public let model: String?
    public let freeImports: CloudRecipeAnalysis.FreeImports?
}

public struct CloudCosmeticAmount: Decodable, Sendable {
    public var name: String?
    public var category: String?
    public var amount: Double?
    public var amountMax: Double?
    public var unit: String?
    public var approximate: Bool?
}

public struct CloudCosmeticAlternative: Decodable, Sendable {
    public var parts: [CloudCosmeticAmount]?
}

public struct CloudCosmeticIngredient: Decodable, Sendable {
    public var name: String?
    public var category: String?
    public var amount: Double?
    public var amountMax: Double?
    public var unit: String?
    public var approximate: Bool?
    public var blockIndex: Int?
    public var intermediateIndex: Int?
    public var optional: Bool?
    public var condition: String?
    public var alternatives: [CloudCosmeticAlternative]?
}

public struct CloudCosmeticStep: Decodable, Sendable {
    public var text: String?
    public var temperatureCelsius: Double?
    public var temperatureDirection: String?
    public var waitMinMinutes: Double?
    public var waitMaxMinutes: Double?
    public var restMinHours: Double?
    public var restMaxHours: Double?
    public var ingredientIndices: [Int]?
    public var dependsOn: [Int]?
    public var tips: [String]?
}

public struct CloudCosmeticBlock: Decodable, Sendable {
    public var name: String?
    public var kind: String?
    public var choiceGroup: String?
    public var condition: String?
    public var role: String?
}

public struct CloudCosmeticIntermediate: Decodable, Sendable {
    public var title: String?
    public var ingredients: [CloudCosmeticIngredient]?
    public var steps: [CloudCosmeticStep]?
    public var shelfLifeDays: Int?
}

public struct CloudCosmeticPreservation: Decodable, Sendable {
    public var name: String?
    public var materialName: String?
    public var category: String?
    public var amount: Double?
    public var amountMax: Double?
    public var unit: String?
    public var approximate: Bool?
    public var shelfLifeDays: Int?
    public var storage: String?
    public var replacesIngredientIndex: Int?
    public var replacesAmount: Double?
    public var replacesUnit: String?
}

public struct CloudCosmeticRecipe: Decodable, Sendable {
    public var title: String?
    public var sourceLanguage: String?
    public var productType: String?
    public var yieldAmount: Double?
    public var yieldUnit: String?
    public var blocks: [CloudCosmeticBlock]?
    public var ingredients: [CloudCosmeticIngredient]?
    public var intermediates: [CloudCosmeticIntermediate]?
    public var preservations: [CloudCosmeticPreservation]?
    public var steps: [CloudCosmeticStep]?
    public var shelfLifeDays: Int?
    public var targetPHMin: Double?
    public var targetPHMax: Double?
    public var notes: String?
    public var warnings: [String]?
}

/// The recipes an import makes: the intermediates first, the product last,
/// and the raw materials that were not there yet.
public struct CosmeticImportResult: Sendable {
    public var recipes: [CosmeticRecipe]
    public var newMaterials: [CosmeticMaterial]
    /// The model's own remarks, in the recipe's language.
    public var warnings: [String]
    /// Ingredients the recipe gives no amount for ("einige Tropfen").
    public var missingAmounts: [String]
    /// Intermediates already there with the same formula, used instead of
    /// adding a second one.
    public var reusedIntermediates: [CosmeticRecipe] = []

    /// The product, for the editor to open.
    public var product: CosmeticRecipe? { recipes.last }
}

public enum CosmeticImport {

    /// Names for what the answer leaves unnamed, in the app's language.
    public struct Names: Sendable {
        public var recipe: String
        public var block: String
        public var preservation: String
        /// "Halbfertigprodukt 1" for the first intermediate without a title.
        public var intermediate: @Sendable (Int) -> String
        /// "Fettphase für Handcreme": an intermediate named after its
        /// product, so the many fat phases can be told apart.
        public var intermediateFor: @Sendable (_ intermediate: String, _ product: String) -> String

        public init(recipe: String, block: String, preservation: String, intermediate: @escaping @Sendable (Int) -> String,
                    intermediateFor: @escaping @Sendable (String, String) -> String = { "\($0) für \($1)" }) {
            self.recipe = recipe
            self.block = block
            self.preservation = preservation
            self.intermediate = intermediate
            self.intermediateFor = intermediateFor
        }

        public static let german = Names(recipe: "Neues Rezept", block: "Zutaten", preservation: "Konservierung",
                                         intermediate: { "Halbfertigprodukt \($0)" })
    }

    /// Builds CarePlanner recipes from the answer. `materials` are the ones
    /// the person has; the result names those it adds. An intermediate with
    /// the same formula as one in `existingRecipes` (same raw materials in
    /// the same proportions, whatever the batch size) is used instead of
    /// being added again.
    public static func convert(_ cloud: CloudCosmeticRecipe, materials: [CosmeticMaterial], existingRecipes: [CosmeticRecipe] = [],
                               source: String = "", names: Names = .german,
                               makeID: @escaping () -> String = { UUID().uuidString }) -> CosmeticImportResult {
        var matcher = MaterialMatcher(materials: materials, makeID: makeID)
        let productType = CosmeticProductType(rawValue: cloud.productType ?? "") ?? .emulsion

        // Intermediates first: the product's positions point at them.
        let productName = clean(cloud.title) ?? names.recipe
        var intermediateIDs: [String] = []
        var recipes: [CosmeticRecipe] = []
        var reused: [CosmeticRecipe] = []
        var intermediateMissing: [String] = []
        let existingIntermediates = existingRecipes.filter(\.isIntermediate)
        for (index, intermediate) in (cloud.intermediates ?? []).enumerated() {
            let id = makeID()
            let base = clean(intermediate.title) ?? names.intermediate(index + 1)
            // "Fettphase" alone says nothing among many fat phases.
            let title = base.localizedCaseInsensitiveContains(productName) ? base : names.intermediateFor(base, productName)
            let built = positions(of: intermediate.ingredients ?? [], blockCount: 1, intermediateIDs: [], matcher: &matcher, makeID: makeID)
            let block = CosmeticBlock(id: makeID(), name: base, role: .fatPhase, positions: built.byBlock[0] ?? [])
            let candidate = CosmeticRecipe(id: id, name: title, productType: productType, isIntermediate: true, blocks: [block],
                                           steps: steps(intermediate.steps ?? [], positionIDs: built.ids, makeID: makeID),
                                           storageLifeDays: positive(intermediate.shelfLifeDays), source: source)
            let known = Dictionary((materials + matcher.added).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            if let same = existingIntermediates.first(where: { sameFormula(candidate, $0, materials: known) }) {
                intermediateIDs.append(same.id)
                if !reused.contains(same) { reused.append(same) }
            } else {
                intermediateIDs.append(id)
                intermediateMissing += built.missing
                recipes.append(candidate)
            }
        }

        // The product's blocks, at least one.
        let cloudBlocks = cloud.blocks ?? []
        let blockCount = max(1, cloudBlocks.count)
        let built = positions(of: cloud.ingredients ?? [], blockCount: blockCount, intermediateIDs: intermediateIDs,
                              matcher: &matcher, makeID: makeID)
        var blocks: [CosmeticBlock] = []
        for index in 0..<blockCount {
            let cloudBlock = index < cloudBlocks.count ? cloudBlocks[index] : CloudCosmeticBlock()
            let name = clean(cloudBlock.name) ?? names.block
            let kind: CosmeticBlock.Kind
            switch cloudBlock.kind {
            case "optional": kind = .optional
            case "choice": kind = .choice(group: clean(cloudBlock.choiceGroup) ?? name)
            default: kind = .fixed
            }
            blocks.append(CosmeticBlock(id: makeID(), name: name, role: CosmeticBlock.Role(rawValue: cloudBlock.role ?? "") ?? .base,
                                        kind: kind, condition: clean(cloudBlock.condition) ?? "",
                                        positions: built.byBlock[index] ?? []))
        }

        // Preservation options, each with its preservative and what it replaces.
        var preservations: [CosmeticPreservation] = []
        var preservativesWithoutAmount: [String] = []
        for option in cloud.preservations ?? [] {
            var positionList: [CosmeticPosition] = []
            if let name = clean(option.materialName) {
                let materialID = matcher.id(for: name, category: option.category ?? "preservative")
                var replacement: CosmeticPosition.Replacement?
                if let index = option.replacesIngredientIndex, built.ids.indices.contains(index),
                   let taken = quantity(option.replacesAmount, nil, option.replacesUnit, false), taken.amount > 0 {
                    replacement = .init(positionID: built.ids[index], quantity: taken)
                }
                let dose = quantity(option.amount, option.amountMax, option.unit, option.approximate)
                if let dose, dose.amount > 0 {
                    positionList.append(.material(materialID, dose, position: makeID(), replaces: replacement))
                } else if let rule = (materials + matcher.added).first(where: { $0.id == materialID })?.dosingRule {
                    // "mit Euxyl konservieren" without an amount: the material's
                    // dosing rule sets it for every batch size.
                    positionList.append(.material(materialID, rule.amount, position: makeID(), followsDosingRule: true,
                                                  replaces: replacement))
                } else {
                    positionList.append(.material(materialID, dose ?? CosmeticQuantity(0, .drop), position: makeID(),
                                                  replaces: replacement))
                    preservativesWithoutAmount.append(name)
                }
            }
            let days = positive(option.shelfLifeDays) ?? productType.defaultShelfLifeDays
            let storage = CosmeticPreservation.Storage(rawValue: option.storage ?? "") ?? .room
            let candidate = CosmeticPreservation(id: makeID(), name: clean(option.name) ?? clean(option.materialName)
                                                 ?? names.preservation,
                                                 positions: positionList, shelfLifeDays: days, storage: storage)
            // The same way to preserve named twice ("ohne" from two
            // sentences of the recipe) is kept once.
            if preservations.contains(where: { sameWay($0, candidate) }) { continue }
            preservations.append(candidate)
        }

        var yield: CosmeticQuantity?
        if let amount = cloud.yieldAmount, amount > 0, let unit = unit(cloud.yieldUnit ?? "") { yield = CosmeticQuantity(amount, unit) }
        var targetPH: ClosedRange<Double>?
        if let low = cloud.targetPHMin, let high = cloud.targetPHMax, low > 0, high >= low, high <= 14 { targetPH = low...high }

        let product = CosmeticRecipe(id: makeID(),
                                     name: productName,
                                     productType: productType, yield: yield, blocks: blocks, preservations: preservations,
                                     steps: steps(cloud.steps ?? [], positionIDs: built.ids, makeID: makeID), targetPH: targetPH,
                                     storageLifeDays: positive(cloud.shelfLifeDays), source: source, notes: clean(cloud.notes) ?? "")
        recipes.append(product)
        // Materials only a reused intermediate named are not added after all.
        let usedIDs = Set(recipes.flatMap { $0.allPositions.compactMap { position -> String? in
            if case .material(let id) = position.content { return id }
            return nil
        } })
        return CosmeticImportResult(recipes: recipes, newMaterials: matcher.added.filter { usedIDs.contains($0.id) },
                                    warnings: (cloud.warnings ?? []).compactMap(clean),
                                    missingAmounts: built.missing + intermediateMissing + preservativesWithoutAmount,
                                    reusedIntermediates: reused)
    }

    /// Whether two ways to preserve add the same things for the same shelf
    /// life and storage; their names and ids do not count.
    private static func sameWay(_ a: CosmeticPreservation, _ b: CosmeticPreservation) -> Bool {
        guard a.shelfLifeDays == b.shelfLifeDays, a.storage == b.storage, a.positions.count == b.positions.count else { return false }
        return zip(a.positions, b.positions).allSatisfy { x, y in
            x.content == y.content && x.quantity == y.quantity && x.followsDosingRule == y.followsDosingRule && x.replaces == y.replaces
        }
    }

    /// Whether two intermediates are the same formula: the same raw
    /// materials, each within two percentage points of the same share, so
    /// a fat phase written for 80 g matches the same one written for 160 g
    /// and rounding of ml to g does not count.
    public static func sameFormula(_ a: CosmeticRecipe, _ b: CosmeticRecipe, materials: [String: CosmeticMaterial],
                                   tolerance: Double = 0.02) -> Bool {
        let first = CosmeticComposer.compose(a, materials: materials)
        let second = CosmeticComposer.compose(b, materials: materials)
        guard first.totalGrams > 0, second.totalGrams > 0, first.unresolved.isEmpty, second.unresolved.isEmpty,
              Set(first.materialIDs) == Set(second.materialIDs) else { return false }
        // Up to `tolerance` for the big shares (oils of a fat phase), but
        // relative for the small ones: 0,5 % vitamin E is not 2,4 %.
        return first.materialIDs.allSatisfy { id in
            let (x, y) = (first.share(of: id), second.share(of: id))
            let allowed = min(tolerance, max(0.005, 0.25 * max(x, y)))
            return abs(x - y) <= allowed
        }
    }

    // MARK: Parts

    private static func positions(of ingredients: [CloudCosmeticIngredient], blockCount: Int, intermediateIDs: [String],
                                  matcher: inout MaterialMatcher, makeID: () -> String)
        -> (byBlock: [Int: [CosmeticPosition]], ids: [String], missing: [String]) {
        var byBlock: [Int: [CosmeticPosition]] = [:]
        var ids: [String] = []
        var missing: [String] = []
        for ingredient in ingredients {
            let id = makeID()
            ids.append(id)
            guard let name = clean(ingredient.name) else { continue }
            let amount = quantity(ingredient.amount, ingredient.amountMax, ingredient.unit, ingredient.approximate)
                ?? CosmeticQuantity(0, .gram)
            if (ingredient.amount ?? 0) <= 0 { missing.append(name) }
            let content: CosmeticPosition.Content
            if let index = ingredient.intermediateIndex, intermediateIDs.indices.contains(index) {
                content = .intermediate(recipeID: intermediateIDs[index])
            } else {
                content = .material(id: matcher.id(for: name, category: ingredient.category ?? ""))
            }
            let alternatives: [[CosmeticPosition]] = (ingredient.alternatives ?? []).compactMap { alternative in
                let parts: [CosmeticPosition] = (alternative.parts ?? []).compactMap { part in
                    guard let partName = clean(part.name) else { return nil }
                    let partAmount = quantity(part.amount, part.amountMax, part.unit, part.approximate) ?? amount
                    return .material(matcher.id(for: partName, category: part.category ?? ""), partAmount, position: makeID())
                }
                // An "alternative" that is the ingredient itself adds nothing.
                if parts.count == 1, parts[0].content == content { return nil }
                return parts.isEmpty ? nil : parts
            }
            let block = min(max(ingredient.blockIndex ?? 0, 0), blockCount - 1)
            let condition = clean(ingredient.condition) ?? ""
            byBlock[block, default: []].append(CosmeticPosition(id: id, content, amount, alternatives: alternatives,
                                                                optional: ingredient.optional ?? !condition.isEmpty,
                                                                condition: condition))
        }
        return (byBlock, ids, missing)
    }

    private static func steps(_ cloud: [CloudCosmeticStep], positionIDs: [String], makeID: () -> String) -> [CosmeticStep] {
        var ids: [String] = []
        var result: [CosmeticStep] = []
        for (index, step) in cloud.enumerated() {
            let id = makeID()
            ids.append(id)
            guard let text = clean(step.text) else { continue }
            var temperature: CosmeticStep.Temperature?
            if let celsius = step.temperatureCelsius, celsius > 0, celsius <= 100 {
                switch step.temperatureDirection {
                case "heatTo": temperature = .init(celsius, .heatTo)
                case "coolTo": temperature = .init(celsius, .coolTo)
                default: break
                }
            }
            result.append(CosmeticStep(id: id, text: text,
                                       positionIDs: (step.ingredientIndices ?? []).filter(positionIDs.indices.contains).map { positionIDs[$0] },
                                       temperature: temperature,
                                       waitMinutes: range(step.waitMinMinutes, step.waitMaxMinutes, limit: 240),
                                       restHours: range(step.restMinHours, step.restMaxHours, limit: 72),
                                       // Only earlier steps, never itself.
                                       after: (step.dependsOn ?? []).filter { $0 >= 0 && $0 < index }.map { ids[$0] },
                                       troubleshooting: (step.tips ?? []).compactMap(clean)))
        }
        // A step that names another that was dropped (empty text) would wait forever.
        let kept = Set(result.map(\.id))
        return result.map { step in
            var step = step
            step.after = step.after.filter(kept.contains)
            return step
        }
    }

    // MARK: Values

    static func unit(_ text: String) -> CosmeticQuantity.Unit? {
        switch text.trimmingCharacters(in: .whitespaces) {
        case "g": return .gram
        case "ml": return .milliliter
        case "ML": return .measuringSpoon
        case "TL": return .teaspoon
        case "EL": return .tablespoon
        case "Tr", "Tr.": return .drop
        case "Stück": return .piece
        default: return nil
        }
    }

    private static func quantity(_ amount: Double?, _ amountMax: Double?, _ unitText: String?, _ approximate: Bool?) -> CosmeticQuantity? {
        guard let amount, amount.isFinite, amount >= 0, amount < 100_000 else { return nil }
        let max = amountMax.flatMap { $0 > amount && $0 < 100_000 ? $0 : nil }
        return CosmeticQuantity(amount, unit(unitText ?? "") ?? .gram, upTo: max, approximate: approximate ?? false)
    }

    private static func range(_ low: Double?, _ high: Double?, limit: Double) -> ClosedRange<Double>? {
        let lower = max(0, low ?? 0), upper = max(lower, high ?? 0)
        guard upper > 0, upper <= limit else { return nil }
        return (lower > 0 ? lower : upper)...upper
    }

    private static func positive(_ days: Int?) -> Int? {
        guard let days, days > 0, days <= 3_650 else { return nil }
        return days
    }

    private static func clean(_ text: String?) -> String? {
        let trimmed = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

/// Finds a raw material by name or synonym, or adds one. Names match when
/// they agree after `CosmeticNameKey.key`: "abgekochtes Wasser" is "Wasser
/// (abgekocht)", "D-Panthenol 75%" is "D-Panthenol", "Vitamin E Acetat" is
/// "Vitamin-E-Acetat". Starter materials also answer to the synonyms the
/// current build gives them, even when they were seeded before.
private struct MaterialMatcher {
    private var byKey: [String: String] = [:]
    private(set) var added: [CosmeticMaterial] = []
    private let makeID: () -> String

    init(materials: [CosmeticMaterial], makeID: @escaping () -> String) {
        self.makeID = makeID
        let starterSynonyms = Dictionary(CosmeticStarterMaterials.all.map { ($0.id, $0.synonyms) }, uniquingKeysWith: { first, _ in first })
        for material in materials {
            for name in [material.name] + material.synonyms + (starterSynonyms[material.id] ?? []) {
                let key = CosmeticNameKey.key(name)
                if !key.isEmpty, byKey[key] == nil { byKey[key] = material.id }
            }
        }
    }

    mutating func id(for name: String, category: String) -> String {
        let key = CosmeticNameKey.key(name)
        if let id = byKey[key] { return id }
        // A name the catalog knows brings its INCI line, allergens and density along.
        let known = CosmeticInciCatalog.suggestion(for: name)
        let material = CosmeticMaterial(id: makeID(), name: name,
                                        category: CosmeticMaterial.Category(rawValue: category) ?? known?.category ?? .other,
                                        inci: (known?.inci ?? []).map { CosmeticMaterial.InciPart($0) },
                                        density: known?.density, allergens: known?.allergens)
        added.append(material)
        if !key.isEmpty { byKey[key] = material.id }
        return material.id
    }
}

/// How CarePlanner compares raw material names.
public enum CosmeticNameKey {

    /// Words that describe a material's state rather than which material it is.
    static let descriptors: Set<String> = ["abgekocht", "destilliert", "demineralisiert", "roh", "unraffiniert", "raffiniert",
                                           "bio", "kaltgepresst", "nativ", "rein", "naturrein", "flussig", "fein"]

    /// Folded (case, accents, umlauts), percentages dropped ("75%" is a
    /// concentration, not another material), split at spaces, hyphens and
    /// punctuation, German endings cut, descriptors dropped, sorted. Other
    /// numbers stay: "Vitamin B3" is not "Vitamin B5", "Polyglyceryl-3" not
    /// "Polyglyceryl-10".
    public static func key(_ name: String) -> String {
        let folded = name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
        let withoutShares = folded.replacingOccurrences(of: #"\d+([.,]\d+)?\s*%"#, with: " ", options: .regularExpression)
        let tokens = withoutShares.split { !$0.isLetter && !$0.isNumber }
            .map(String.init)
            .map { $0.contains(where: \.isNumber) ? $0 : stem($0) }
            .filter { !$0.isEmpty && !descriptors.contains($0) }
        return Set(tokens).sorted().joined(separator: " ")
    }

    /// "abgekochtes" → "abgekocht", "kaltgepresstes" → "kaltgepresst";
    /// short words stay ("e" in "Vitamin E").
    private static func stem(_ word: String) -> String {
        guard word.count > 5 else { return word }
        for ending in ["es", "er", "en", "em", "e"] where word.hasSuffix(ending) {
            return String(word.dropLast(ending.count))
        }
        return word
    }
}
