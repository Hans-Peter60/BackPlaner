import BakePlannerCore
import Foundation
import Observation
import SkipFuse

/// How the cook mode's clock runs (the iPhone's CookClockMode): Challenge
/// counts the budget down, Training runs a stopwatch, Relaxed shows no
/// clock at all.
enum CookClockMode: String, CaseIterable {
    case challenge, training, relaxed

    static let settingsKey = "settings.clockMode"

    static var stored: CookClockMode {
        SettingsFile.text(settingsKey).flatMap(CookClockMode.init(rawValue:)) ?? .challenge
    }

    var title: String {
        switch self {
        case .challenge: String(localized: "Challenge", bundle: .module)
        case .training: String(localized: "Training", bundle: .module)
        case .relaxed: String(localized: "Entspannt", bundle: .module)
        }
    }

    var explanation: String {
        switch self {
        case .challenge: String(localized: "Die Uhr zählt das Zeitbudget rückwärts, wie in der Sendung.", bundle: .module)
        case .training: String(localized: "Die Uhr läuft ab 0:00 – so lernst Du, wie lange das Gericht wirklich dauert.", bundle: .module)
        case .relaxed: String(localized: "Keine Uhr, kein Überfällig: Die Schritte kommen der Reihe nach, nur Topf und Ofen behalten ihre Zeit.", bundle: .module)
        }
    }

    var showsClock: Bool { self != .relaxed }
}

/// The run under way, kept in `cook-run.json` at every change (the
/// iPhone's CookRunState, which lives in UserDefaults there), so a run
/// survives the app being ended.
struct CookRunState: Codable, Equatable {
    struct Tick: Codable, Equatable {
        enum Kind: String, Codable { case done, hands }
        var id: String
        var kind: Kind
    }

    var dishID: String
    var startedAt: Date
    var pausedAt: Date?
    var pausedSeconds: Double
    var finished: [String: Int]
    var handsDone: [String: Int]
    var ticks: [Tick]
    var doneSeconds: [String: Int]
    var handsDoneSeconds: [String: Int]
    var startSeconds: [String: Int]
    var clockMode: String?

    /// A run older than this is not taken up again: the meal is long over.
    static let resumeWithin: Double = 6 * 60 * 60

    private static var url: URL {
        URL.applicationSupportDirectory.appendingPathComponent("cook-run.json")
    }

    static func load() -> CookRunState? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(CookRunState.self, from: data)
    }

    func save() {
        do {
            try FileManager.default.createDirectory(at: URL.applicationSupportDirectory, withIntermediateDirectories: true)
            try JSONEncoder().encode(self).write(to: Self.url, options: .atomic)
        } catch {
            logger.error("could not keep the run: \(error)")
        }
    }

    static func clear() {
        try? FileManager.default.removeItem(at: url)
    }

    var isResumable: Bool {
        Date().timeIntervalSince(startedAt) < Self.resumeWithin
    }
}

/// The stopwatch records of every cook, in `cook-runs.json` — the iPhone's
/// file format (KitchenCookRunFile), so a backup carries them both ways.
@Observable
@MainActor
final class CookRunLog {
    static let shared = CookRunLog()

    private(set) var runs: [KitchenCookRun] = []

    private var url: URL {
        URL.applicationSupportDirectory.appendingPathComponent("cook-runs.json")
    }

    /// The photos of the records, by file name, as on the iPhone ("Photos").
    var photoFolder: URL {
        URL.applicationSupportDirectory.appendingPathComponent("Photos", isDirectory: true)
    }

    func run(id: String) -> KitchenCookRun? {
        runs.first { $0.id == id }
    }

    /// The record's photo, or nil.
    /// Brings the photos kept before the 200 KB limit within it, away
    /// from the main thread; once (the flag in the settings file).
    func fitStoredPhotos() async {
        let key = "photos.fittedToLimit"
        guard !SettingsFile.flag(key, default: false) else { return }
        let folder = photoFolder
        await Task.detached {
            let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
            for file in files {
                guard let data = try? Data(contentsOf: file), data.count > PhotoShrinker.maximumBytes else { continue }
                let small = PhotoShrinker.shrunk(data)
                if small.count < data.count {
                    try? small.write(to: file, options: .atomic)
                }
            }
        }.value
        SettingsFile.set(true, forKey: key)
    }

    func photoData(of run: KitchenCookRun) -> Data? {
        guard let name = run.photoFileName else { return nil }
        return try? Data(contentsOf: photoFolder.appendingPathComponent(name))
    }

    /// Keeps `data` (a JPEG) as the record's photo, replacing an old one;
    /// nil takes the photo away.
    func setPhoto(_ data: Data?, of runID: String) {
        guard var run = run(id: runID) else { return }
        if let old = run.photoFileName {
            try? FileManager.default.removeItem(at: photoFolder.appendingPathComponent(old))
        }
        if let data {
            let name = runID + "-" + String(Int(Date().timeIntervalSince1970)) + ".jpg"
            do {
                try FileManager.default.createDirectory(at: photoFolder, withIntermediateDirectories: true)
                try data.write(to: photoFolder.appendingPathComponent(name), options: .atomic)
                run.photoFileName = name
            } catch {
                logger.error("could not keep the photo: \(error)")
                run.photoFileName = nil
            }
        } else {
            run.photoFileName = nil
        }
        update(run)
    }

    /// The records' photo files for a backup, by file name; read by
    /// `readPhotos` away from the main thread.
    func backupPhotoFiles() -> [(name: String, url: URL)] {
        var seen = Set<String>()
        return runs.compactMap { run in
            guard let name = run.photoFileName, seen.insert(name).inserted else { return nil }
            return (name, photoFolder.appendingPathComponent(name))
        }
    }

    nonisolated static func readPhotos(_ files: [(name: String, url: URL)]) -> [String: Data] {
        var photos = [String: Data]()
        for file in files {
            if let data = try? Data(contentsOf: file.url) { photos[file.name] = data }
        }
        return photos
    }

    /// Records from a backup: those not here yet, with their photos.
    func importRuns(_ incoming: [KitchenCookRun], photos: [String: Data]) async -> (added: Int, alreadyThere: Int) {
        var added = 0
        var known = 0
        var newRuns: [KitchenCookRun] = []
        for run in incoming {
            if self.run(id: run.id) != nil {
                known += 1
                continue
            }
            newRuns.append(run)
            added += 1
        }
        // The photos written away from the main thread, each brought
        // within the 200 KB limit (an older backup brings them larger).
        let folder = photoFolder
        let wanted = newRuns.compactMap { run in run.photoFileName.flatMap { name in photos[name].map { (name, $0) } } }
        await Task.detached {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for (name, data) in wanted {
                let target = folder.appendingPathComponent(name)
                guard !FileManager.default.fileExists(atPath: target.path) else { continue }
                try? PhotoShrinker.shrunk(data).write(to: target, options: .atomic)
            }
        }.value
        runs.append(contentsOf: newRuns)
        guard added > 0 else { return (0, known) }
        runs.sort { $0.startedAt > $1.startedAt }
        save()
        return (added, known)
    }

    init() {
        guard let data = try? Data(contentsOf: url) else { return }
        do {
            runs = try KitchenCookRunFile.decode(data).sorted { $0.startedAt > $1.startedAt }
        } catch {
            // A file from a newer version or a damaged one: kept beside the
            // fresh file, so the next record does not overwrite a year of
            // cooking.
            logger.error("could not read the cooking history: \(error)")
            let aside = url.deletingPathExtension().appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.moveItem(at: url, to: aside)
        }
    }

    func runs(of dishID: String) -> [KitchenCookRun] {
        runs.filter { $0.dishID == dishID }
    }

    func add(_ run: KitchenCookRun) {
        runs.insert(run, at: 0)
        save()
    }

    func update(_ run: KitchenCookRun) {
        guard let index = runs.firstIndex(where: { $0.id == run.id }) else { return }
        runs[index] = run
        save()
    }

    func delete(id: String) {
        if let name = run(id: id)?.photoFileName {
            try? FileManager.default.removeItem(at: photoFolder.appendingPathComponent(name))
        }
        runs.removeAll { $0.id == id }
        save()
    }

    /// Writes the records away from the main thread, one write after the
    /// other in the order they were asked for: encoding some hundred runs
    /// on every star tap held the screen.
    private func save() {
        let snapshot = runs
        let target = url
        let previous = lastWrite
        lastWrite = Task.detached {
            await previous?.value
            do {
                try FileManager.default.createDirectory(at: URL.applicationSupportDirectory, withIntermediateDirectories: true)
                try KitchenCookRunFile(runs: snapshot).encoded().write(to: target, options: .atomic)
            } catch {
                logger.error("could not keep the cooking records: \(error)")
            }
        }
    }
    @ObservationIgnored private var lastWrite: Task<Void, Never>?
}
