import Foundation

/// The photos of recipes and batches, files named by their id in
/// Application Support/CarePlanner/photos – the iPhone's folder and names,
/// so a backup carries them both ways. Taking and showing photos comes in
/// a later step; until then the photos of a backup or a shared recipe are
/// kept here and go out again with the next backup.
enum CarePhotoStore {

    static var folder: URL {
        URL.applicationSupportDirectory.appendingPathComponent("CarePlanner/photos", isDirectory: true)
    }

    /// The file of a photo id. Ids come from files too, so only the last
    /// path component counts: "../careplanner.sqlite" must not reach the
    /// database.
    static func url(_ id: String) -> URL {
        let name = id.components(separatedBy: "/").last ?? ""
        let safe = name.isEmpty || name == "." || name == ".." ? "invalid-photo-id" : name
        return folder.appendingPathComponent(safe)
    }

    static func exists(_ id: String) -> Bool { FileManager.default.fileExists(atPath: url(id).path) }

    static func data(_ id: String) -> Data? { try? Data(contentsOf: url(id)) }

    @discardableResult
    static func write(_ data: Data, as id: String) -> Bool {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url(id), options: .atomic)
            return true
        } catch {
            return false
        }
    }

    static func delete(_ id: String?) {
        guard let id else { return }
        try? FileManager.default.removeItem(at: url(id))
    }
}
