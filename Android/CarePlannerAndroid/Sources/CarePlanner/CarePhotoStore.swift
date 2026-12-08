import Foundation
import SkipKit
import SwiftUI

/// The photos of recipes and batches, files named by their id in
/// Application Support/CarePlanner/photos – the iPhone's folder and names,
/// so a backup carries them both ways. A photo is taken or picked on the
/// page of a recipe or a batch (PhotoSection), made small first.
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

    /// Keeps a picture (camera or gallery, already made small) and returns
    /// its new id; nil when it could not be written.
    static func add(_ data: Data) -> String? {
        let id = UUID().uuidString + ".jpg"
        return write(data, as: id) ? id : nil
    }

    /// Small versions for lists and pages, made once per photo and size;
    /// the oldest go first when there are too many, instead of all at once
    /// (which made a long list decode everything again).
    @MainActor private static var cache: [String: UIImage] = [:]
    @MainActor private static var cacheOrder: [String] = []

    /// The small version when it is made already; nil otherwise.
    @MainActor
    static func cachedImage(_ id: String?, edge: Double) -> UIImage? {
        guard let id else { return nil }
        return cache["\(id)#\(Int(edge))"]
    }

    /// The small version, read and shrunk away from the main thread the
    /// first time: decoding photos while a list was drawn made it stall.
    @MainActor
    static func image(_ id: String?, edge: Double) async -> UIImage? {
        guard let id else { return nil }
        let key = "\(id)#\(Int(edge))"
        if let cached = cache[key] { return cached }
        let small = await Task.detached { () -> Data? in
            guard let data = data(id) else { return nil }
            return PhotoShrinker.thumbnail(data, edge: edge)
        }.value
        guard let small, let image = UIImage(data: small) else { return nil }
        if cache[key] == nil {
            cacheOrder.append(key)
            if cacheOrder.count > 300 {
                cache[cacheOrder.removeFirst()] = nil
            }
        }
        cache[key] = image
        return image
    }

    /// Forgets the small versions of a photo that changed or went.
    @MainActor
    static func forget(_ id: String?) {
        guard let id else { return }
        let keys = cacheOrder.filter { $0.hasPrefix(id + "#") }
        for key in keys { cache[key] = nil }
        cacheOrder.removeAll { keys.contains($0) }
    }

    /// Brings every photo file down to `PhotoShrinker.maximumBytes`, away
    /// from the main thread: once for the photos kept before the limit,
    /// and after a restore (a backup brings them as they were made).
    static func fitAll() async -> Int {
        await Task.detached { () -> Int in
            let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
            var changed = 0
            for file in files {
                guard let data = try? Data(contentsOf: file), data.count > PhotoShrinker.maximumBytes else { continue }
                let small = PhotoShrinker.shrunk(data)
                if small.count < data.count, (try? small.write(to: file, options: .atomic)) != nil {
                    changed += 1
                }
            }
            return changed
        }.value
    }
}

/// A photo as a rounded square in a list row; nothing without one. Loaded
/// in the background as the row appears.
struct PhotoThumbnail: View {
    let photoID: String?
    let size: Double
    @State var loaded: UIImage?

    var body: some View {
        if photoID != nil {
            square
        }
    }

    // With a photo always a square of its size: an empty view is not
    // drawn on Android, and its task (the loading) would never run.
    private var square: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.gray.opacity(0.15))
            if let image = loaded ?? CarePhotoStore.cachedImage(photoID, edge: 240) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .task(id: photoID) {
            loaded = await CarePhotoStore.image(photoID, edge: 240)
        }
    }
}

/// "Foto aufnehmen", "Foto auswählen", "Foto entfernen" with the photo
/// above them: on the page of a recipe and of a batch. A gallery photo
/// comes through the document picker (SkipKit's media picker hands on a
/// content:// address Swift cannot read; CookPlanner's finding).
struct PhotoSection: View {
    let photoID: String?
    let onChange: (String?) -> Void
    @State var takesPhoto = false
    @State var picksPhoto = false
    @State var pickedURL: URL?
    @State var pickedName: String?
    @State var pickedType: String?
    @State var loaded: UIImage?

    var body: some View {
        Section(String(localized: "Foto", bundle: .module)) {
            if let image = loaded ?? CarePhotoStore.cachedImage(photoID, edge: 1200) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            Button(String(localized: "Foto aufnehmen", bundle: .module)) { takesPhoto = true }
            Button(String(localized: "Foto auswählen", bundle: .module)) { picksPhoto = true }
            if photoID != nil {
                Button(String(localized: "Foto entfernen", bundle: .module)) { onChange(nil) }
            }
        }
        .task(id: photoID) {
            loaded = await CarePhotoStore.image(photoID, edge: 1200)
        }
        .cameraPicker(isPresented: $takesPhoto) { data in
            if let id = CarePhotoStore.add(data) { onChange(id) }
        }
        .withDocumentPicker(isPresented: $picksPhoto, allowedContentTypes: [.image],
                            selectedDocumentURL: $pickedURL, selectedFilename: $pickedName,
                            selectedFileMimeType: $pickedType)
        .onChange(of: pickedURL) { _, url in
            guard let url else { return }
            pickedURL = nil
            // Read and made small away from the main thread: a camera
            // photo takes a moment to decode.
            Task {
                let data = await Task.detached { () -> Data? in
                    guard let raw = try? Data(contentsOf: url) else { return nil }
                    return PhotoShrinker.pickedPhoto(raw)
                }.value
                if let data, let id = CarePhotoStore.add(data) {
                    onChange(id)
                }
            }
        }
    }
}
