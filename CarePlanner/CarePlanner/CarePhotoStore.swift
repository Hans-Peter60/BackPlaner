//
//  CarePhotoStore.swift
//  CarePlanner
//
//  The photos of recipes and batches, one JPEG file each in Application
//  Support/CarePlanner/photos, named by the photoID the entry keeps. A new
//  photo is shrunk to 1600 px on its longer side and to 200 KB at most
//  (PictureLimit), so batches fill neither the phone, the backup nor iCloud.
//

import BakePlannerCore
import Foundation
import UIKit

enum CarePhotoStore {

    static let folder = URL.applicationSupportDirectory.appendingPathComponent("CarePlanner/photos", isDirectory: true)

    /// The file of a photo id. Ids come from files and iCloud too, so only
    /// the last path component counts: "../careplanner.sqlite" must not
    /// reach the database when a photo is deleted.
    static func url(_ id: String) -> URL {
        let name = (id as NSString).lastPathComponent
        let safe = name.isEmpty || name == "." || name == ".." ? "invalid-photo-id" : name
        return folder.appendingPathComponent(safe)
    }

    static func exists(_ id: String) -> Bool { FileManager.default.fileExists(atPath: url(id).path) }

    static func data(_ id: String) -> Data? { try? Data(contentsOf: url(id)) }

    static func image(_ id: String?) -> UIImage? {
        guard let id else { return nil }
        return UIImage(contentsOfFile: url(id).path)
    }

    /// Small versions for the lists, made once per photo: decoding the full
    /// picture for a 40-point row on every search keystroke is wasted work.
    @MainActor private static var thumbnails = NSCache<NSString, UIImage>()

    @MainActor
    static func thumbnail(_ id: String?, pixels: Int = 160) -> UIImage? {
        guard let id else { return nil }
        let key = "\(id)#\(pixels)" as NSString
        if let cached = thumbnails.object(forKey: key) { return cached }
        guard let data = data(id), let image = PhotoTextReader.downsampled(data, maxPixels: pixels) else { return nil }
        thumbnails.setObject(image, forKey: key)
        return image
    }

    /// A photo from a file or a backup, at most the size the app itself
    /// keeps (1600 px): a shared recipe must not bring a 20-MB picture.
    static func incoming(_ data: Data) -> Data {
        PictureLimit.fitted(data, longestEdge: 1600, quality: 0.75) ?? data
    }

    /// Keeps a picture (camera or library) and returns its new id; nil
    /// when it cannot be read.
    static func add(_ data: Data) -> String? {
        guard let jpeg = PictureLimit.fitted(data, longestEdge: 1600, quality: 0.75, keepsSmall: false) else { return nil }
        let id = UUID().uuidString + ".jpg"
        return write(jpeg, as: id) ? id : nil
    }

    /// Brings the photos kept before the 200 KB limit within it, once, away
    /// from the main thread (the flag in the defaults). A photo is only
    /// made smaller on this device; iCloud keeps its copy until the entry
    /// changes, and every device fits what it receives.
    static func fitStoredPhotosOnce() async {
        let key = "photos.fittedToLimit"
        guard !UserDefaults.standard.bool(forKey: key) else { return }
        let folder = folder
        await Task.detached(priority: .utility) {
            let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
            for file in files {
                guard let data = try? Data(contentsOf: file), !PictureLimit.isWithinLimit(data),
                      let small = PictureLimit.fitted(data, longestEdge: 1600, quality: 0.75),
                      small.count < data.count else { continue }
                try? small.write(to: file, options: .atomic)
            }
        }.value
        UserDefaults.standard.set(true, forKey: key)
    }

    /// Writes a photo under a given id (from iCloud or a backup).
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
        Task { @MainActor in thumbnails.removeAllObjects() }
        try? FileManager.default.removeItem(at: url(id))
    }
}
