//
//  SQLiteScheduledStepStore.swift
//  BakePlannerStorage
//
//  The scheduled steps of all plans kept in SQLite — the Android side of
//  ScheduledStepStore. Table scheduled_step (schema in BakePlannerDatabase),
//  in the same file as the recipes. Like the Core Data store, it answers
//  without throwing: a step that cannot be read or written is left out, as
//  planning has nobody to show such an error to.
//

import BakePlannerCore
import Foundation
import SkipSQLPlus

public final class SQLiteScheduledStepStore: ScheduledStepStore {

    private let file: BakePlannerDatabase
    private var database: SQLContext { file.context }

    /// The store in an open database file — the one the recipes are kept in
    /// (`SQLiteRecipeStore.file`).
    public init(file: BakePlannerDatabase) {
        self.file = file
    }

    // MARK: ScheduledStepStore

    public func steps(excludingRecipe recipeName: String) -> [ScheduledStepData] {
        select(where: "recipe_name <> ?", [.text(recipeName)]).map(\.data)
    }

    public func hasSteps(recipeName: String) -> Bool {
        exists(where: "recipe_name = ?", [.text(recipeName)])
    }

    public func hasSteps(recipeName: String, onOrAfter date: Date) -> Bool {
        exists(where: "recipe_name = ? AND date >= ?", [.text(recipeName), .real(date.timeIntervalSinceReferenceDate)])
    }

    public func add(_ steps: [ScheduledStepData]) {
        _ = try? database.savepoint {
            for step in steps {
                try database.exec(sql: """
                    INSERT INTO scheduled_step (step_id, plan_id, recipe_name, instruction, step, start_time, duration,
                        date, is_automatic_recurrence, serving_scale, oven_profile_id, uses_convection, recipe_id)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """, parameters: [
                        step.id.map { SQLValue.text($0.uuidString) } ?? SQLValue.null,
                        step.planID.map { SQLValue.text($0.uuidString) } ?? SQLValue.null,
                        .text(step.recipeName),
                        .text(step.instruction),
                        .real(step.step),
                        .long(Int64(step.startTime)),
                        .long(Int64(step.duration)),
                        // Seconds since 2001, the way Date keeps them, so a
                        // date comes back exactly as it went in.
                        .real(step.date.timeIntervalSinceReferenceDate),
                        .long(step.isAutomaticRecurrence ? 1 : 0),
                        .real(step.servingScale),
                        step.ovenProfileID.map { SQLValue.text($0.uuidString) } ?? SQLValue.null,
                        .long(step.usesConvection ? 1 : 0),
                        step.recipeID.flatMap { Int64($0) }.map { SQLValue.long($0) } ?? SQLValue.null,
                    ])
            }
        }
    }

    public func removeSteps(recipeName: String) {
        _ = try? database.exec(sql: "DELETE FROM scheduled_step WHERE recipe_name = ?", parameters: [.text(recipeName)])
    }

    public func allSteps() -> [StoredScheduledStep] {
        select(where: nil, [])
    }

    public func setDates(_ dates: [String: Date]) {
        _ = try? database.savepoint {
            for (key, date) in dates {
                guard let rowID = Int64(key) else { continue }
                try database.exec(sql: "UPDATE scheduled_step SET date = ? WHERE id = ?",
                                  parameters: [.real(date.timeIntervalSinceReferenceDate), .long(rowID)])
            }
        }
    }

    public func removeStep(key: String) {
        guard let rowID = Int64(key) else { return }
        _ = try? database.exec(sql: "DELETE FROM scheduled_step WHERE id = ?", parameters: [.long(rowID)])
    }

    // MARK: Steps of one own recipe

    /// Which steps belong to an own recipe: those carrying its id, and those
    /// going by name — no recipe id, or the id of a recipe no longer there —
    /// whose name is the recipe's. Steps of another recipe with the same
    /// name carry that recipe's id and stay out.
    private static let ofRecipe = """
        (recipe_id = ? OR ((recipe_id IS NULL OR recipe_id NOT IN (SELECT id FROM recipe)) AND recipe_name = ?))
        """

    private static func ofRecipeParameters(_ recipeID: String, _ name: String) -> [SQLValue] {
        [Int64(recipeID).map { SQLValue.long($0) } ?? SQLValue.null, .text(name)]
    }

    /// Whether the own recipe with `recipeID`, named `name`, has a plan.
    public func hasSteps(recipeID: String, name: String) -> Bool {
        exists(where: Self.ofRecipe, Self.ofRecipeParameters(recipeID, name))
    }

    /// The scheduled steps of the own recipe with `recipeID`, named `name`.
    public func steps(recipeID: String, name: String) -> [StoredScheduledStep] {
        select(where: Self.ofRecipe, Self.ofRecipeParameters(recipeID, name))
    }

    /// Deletes the plans of the own recipe with `recipeID`, named `name`.
    public func removeSteps(recipeID: String, name: String) {
        _ = try? database.exec(sql: "DELETE FROM scheduled_step WHERE \(Self.ofRecipe)",
                               parameters: Self.ofRecipeParameters(recipeID, name))
    }

    /// The own recipe was renamed from `oldName` to `newName`: its plans
    /// and their pantry reservations take the new name, and steps that
    /// went by the old name now carry the recipe's id.
    public func renameSteps(recipeID: String, from oldName: String, to newName: String) {
        guard oldName != newName, let rowID = Int64(recipeID) else { return }
        _ = try? database.savepoint {
            let parameters = Self.ofRecipeParameters(recipeID, oldName)
            try database.exec(sql: """
                UPDATE pantry_reservation SET recipe_name = ?
                WHERE plan_id IN (SELECT plan_id FROM scheduled_step WHERE plan_id IS NOT NULL AND \(Self.ofRecipe))
                """, parameters: [.text(newName)] + parameters)
            try database.exec(sql: "UPDATE scheduled_step SET recipe_name = ?, recipe_id = ? WHERE \(Self.ofRecipe)",
                              parameters: [.text(newName), .long(rowID)] + parameters)
        }
    }

    // MARK: Helpers

    private func select(where condition: String?, _ parameters: [SQLValue]) -> [StoredScheduledStep] {
        let filter = condition.map { " WHERE \($0)" } ?? ""
        let rows = (try? database.selectAll(sql: """
            SELECT id, step_id, plan_id, recipe_name, instruction, step, start_time, duration, date,
                is_automatic_recurrence, serving_scale, oven_profile_id, uses_convection, recipe_id
            FROM scheduled_step\(filter) ORDER BY date, step, id
            """, parameters: parameters)) ?? []
        return rows.map { row in
            StoredScheduledStep(
                key: String(row[0].longValue ?? 0),
                data: ScheduledStepData(id: row[1].textValue.flatMap(UUID.init(uuidString:)),
                                        planID: row[2].textValue.flatMap(UUID.init(uuidString:)),
                                        recipeName: row[3].textValue ?? "",
                                        instruction: row[4].textValue ?? "",
                                        step: row[5].realValue ?? 0,
                                        startTime: Int(row[6].longValue ?? 0),
                                        duration: Int(row[7].longValue ?? 0),
                                        date: Date(timeIntervalSinceReferenceDate: row[8].realValue ?? 0),
                                        isAutomaticRecurrence: (row[9].longValue ?? 0) != 0,
                                        servingScale: row[10].realValue ?? 0,
                                        ovenProfileID: row[11].textValue.flatMap(UUID.init(uuidString:)),
                                        usesConvection: (row[12].longValue ?? 0) != 0,
                                        recipeID: row[13].longValue.map { String($0) }))
        }
    }

    private func exists(where condition: String, _ parameters: [SQLValue]) -> Bool {
        let rows = try? database.selectAll(sql: "SELECT 1 FROM scheduled_step WHERE \(condition) LIMIT 1",
                                           parameters: parameters)
        return !(rows ?? []).isEmpty
    }
}
