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

    /// Small versions for lists and pages, made once per photo and size.
    @MainActor private static var cache: [String: UIImage] = [:]

    @MainActor
    static func image(_ id: String?, edge: Double) -> UIImage? {
        guard let id else { return nil }
        let key = "\(id)#\(Int(edge))"
        if let cached = cache[key] { return cached }
        guard let data = data(id), let small = PhotoShrinker.thumbnail(data, edge: edge),
              let image = UIImage(data: small) else { return nil }
        // Bounded: a long list must not keep every picture forever.
        if cache.count >= 200 { cache.removeAll() }
        cache[key] = image
        return image
    }
}

/// A photo as a rounded square in a list row; nothing without one.
struct PhotoThumbnail: View {
    let photoID: String?
    let size: Double

    var body: some View {
        if let image = CarePhotoStore.image(photoID, edge: 240) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 10))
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

    var body: some View {
        Section(String(localized: "Foto", bundle: .module)) {
            if let image = CarePhotoStore.image(photoID, edge: 1200) {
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
        .cameraPicker(isPresented: $takesPhoto) { data in
            if let id = CarePhotoStore.add(data) { onChange(id) }
        }
        .withDocumentPicker(isPresented: $picksPhoto, allowedContentTypes: [.image],
                            selectedDocumentURL: $pickedURL, selectedFilename: $pickedName,
                            selectedFileMimeType: $pickedType)
        .onChange(of: pickedURL) { _, url in
            guard let url else { return }
            pickedURL = nil
            if let raw = try? Data(contentsOf: url), let data = PhotoShrinker.pickedPhoto(raw), let id = CarePhotoStore.add(data) {
                onChange(id)
            }
        }
    }
}
