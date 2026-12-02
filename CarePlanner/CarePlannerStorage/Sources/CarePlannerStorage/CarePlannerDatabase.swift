//
//  CarePlannerDatabase.swift
//  CarePlannerStorage
//
//  The one SQLite file the CarePlanner app keeps its raw materials,
//  recipes and batches in, with its schema. SQLite keeps one schema version
//  per file (PRAGMA user_version); steps are only ever added at the end of
//  the list, and a database on a device runs the ones it has not run yet.
//
//  Each entry is a row with the columns lists sort and filter by, and the
//  entry itself as a JSON document in `body`, with the document's format
//  in `format` (docs/careplanner/Datenmodell.md: a recipe is always read
//  whole, and its parts change more often than a table schema should).
//

import Foundation
import SkipSQLPlus

/// Why the database cannot be opened.
public enum CarePlannerDatabaseError: Error, Equatable, LocalizedError {
    /// The file was written by a newer app: its schema version is beyond
    /// what this build knows.
    case newerSchema(found: Int, supported: Int)

    public var errorDescription: String? {
        switch self {
        case .newerSchema(let found, let supported):
            return "The CarePlanner database was written by a newer version of the app (schema \(found), this app knows \(supported))."
        }
    }
}

public final class CarePlannerDatabase {

    let context: SQLContext

    /// The schema version this build writes.
    public static var schemaVersion: Int { migrations.count }

    /// The database file at `path`, created when missing and brought to the
    /// current schema; in memory only for `nil`. A file of a newer schema
    /// is refused rather than opened half-understood.
    public init(path: String?) throws {
        if let path {
            context = try SQLContext(path: path, flags: [.create, .readWrite], configuration: .plus)
        } else {
            context = SQLContext(configuration: .plus)
        }
        let found = Int(context.userVersion)
        if found > Self.migrations.count {
            try? context.close()
            throw CarePlannerDatabaseError.newerSchema(found: found, supported: Self.migrations.count)
        }
        try context.exec(sql: "PRAGMA foreign_keys = ON")
        try context.migrate(migrations: Self.migrations)
    }

    /// Runs `work` as one transaction: all of it is kept, or — when it
    /// throws — none of it.
    public func atomically<T>(_ work: () throws -> T) throws -> T {
        try context.savepoint(work)
    }

    /// Closes the file. No store on it can be used afterwards.
    public func close() throws {
        try context.close()
    }

    private static let migrations: [(SQLContext) throws -> Void] = [
        // 1: materials, recipes and batches. Ids are the app's text ids
        // (UUIDs). Dates as seconds since 2001. A batch keeps its recipe's
        // id without a foreign key: batches outlive a removed recipe.
        { database in
            try database.exec(sql: """
                CREATE TABLE material (
                    id TEXT PRIMARY KEY,
                    name TEXT NOT NULL,
                    category TEXT NOT NULL,
                    format INTEGER NOT NULL,
                    body TEXT NOT NULL
                )
                """)
            try database.exec(sql: """
                CREATE TABLE recipe (
                    id TEXT PRIMARY KEY,
                    name TEXT NOT NULL,
                    product_type TEXT NOT NULL,
                    is_intermediate INTEGER NOT NULL,
                    format INTEGER NOT NULL,
                    body TEXT NOT NULL
                )
                """)
            try database.exec(sql: """
                CREATE TABLE batch (
                    id TEXT PRIMARY KEY,
                    recipe_id TEXT NOT NULL,
                    made_at REAL NOT NULL,
                    best_before REAL NOT NULL,
                    format INTEGER NOT NULL,
                    body TEXT NOT NULL
                )
                """)
            try database.exec(sql: "CREATE INDEX batch_recipe ON batch(recipe_id, made_at)")
        },
        // 2: the raw materials on the shelf, one row per bottle or bag. The
        // material id has no foreign key: a removed material's items stay
        // until they are removed themselves.
        { database in
            try database.exec(sql: """
                CREATE TABLE stock (
                    id TEXT PRIMARY KEY,
                    material_id TEXT NOT NULL,
                    best_before REAL,
                    format INTEGER NOT NULL,
                    body TEXT NOT NULL
                )
                """)
            try database.exec(sql: "CREATE INDEX stock_material ON stock(material_id)")
        },
        // 3: stirring days planned and not yet made.
        { database in
            try database.exec(sql: """
                CREATE TABLE stirday (
                    id TEXT PRIMARY KEY,
                    created_at REAL NOT NULL,
                    format INTEGER NOT NULL,
                    body TEXT NOT NULL
                )
                """)
        },
    ]
}

extension SQLContext {

    /// A transaction that may run inside another: SQLite refuses a BEGIN
    /// within a transaction, but nests savepoints, and a savepoint outside
    /// any transaction starts one.
    func savepoint<T>(_ work: () throws -> T) throws -> T {
        try exec(sql: "SAVEPOINT careplanner")
        do {
            let result = try work()
            try exec(sql: "RELEASE SAVEPOINT careplanner")
            return result
        } catch {
            try? exec(sql: "ROLLBACK TO SAVEPOINT careplanner")
            try? exec(sql: "RELEASE SAVEPOINT careplanner")
            throw error
        }
    }
}
