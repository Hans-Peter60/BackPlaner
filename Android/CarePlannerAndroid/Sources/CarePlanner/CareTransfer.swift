import BakePlannerCore
import BakePlannerMedia
import Foundation
import SkipKit
import SwiftUI

/// CremePlanner files on Android, the iPhone's (CareRecipeTransfer.swift
/// and CareLibrary's backup there): a backup of everything, written for
/// Android's "save as", restored by merging (what is here stays, only new
/// entries are added), and one recipe with its intermediates and raw
/// materials handed to the share sheet. The file picker reads both kinds.
extension CareLibrary {

    /// The largest file the app reads: 200 MB.
    static let largestFile = 200_000_000

    /// Everything as a backup file in the cache, named by the date; nil
    /// (with `lastError`) when it could not be written. The records are
    /// read here; the photos, the encoding and the file are worked on away
    /// from the main thread (a backup with many photos held the screen).
    func backupFile() async -> URL? {
        do {
            let list = shoppingList.map { CosmeticBackup.ShoppingEntry(materialID: $0.materialID, grams: $0.grams) }
            let records = CareSendable(try CosmeticRestore.backup(of: store, shoppingList: list))
            return try await Task.detached { () -> URL in
                var backup = records.value
                var photos: [String: Data] = [:]
                for id in backup.recipes.compactMap(\.photoID) + backup.batches.compactMap(\.photoID) {
                    if let data = CarePhotoStore.data(id) { photos[id] = data }
                }
                backup.photos = photos.isEmpty ? nil : photos
                let data = try backup.encoded()
                let folder = URL.cachesDirectory.appendingPathComponent("exports", isDirectory: true)
                try? FileManager.default.removeItem(at: folder)
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let url = folder.appendingPathComponent(CosmeticBackup.fileName(for: Date()))
                try data.write(to: url)
                return url
            }.value
        } catch {
            lastError = error.localizedDescription
            return nil
        }
    }

    /// Hands one recipe as a .cremeplanner file to the share sheet;
    /// false when the file could not be made.
    func shareRecipe(_ recipe: CosmeticRecipe) -> Bool {
        let share = CosmeticRecipeShare.make(recipe, recipes: recipesByID, materials: materialsByID, photo: { CarePhotoStore.data($0) })
        guard let data = try? share.encoded() else { return false }
        let path = ContentFile.sharedFilePath(named: CosmeticRecipeShare.fileName(for: recipe))
        guard (try? data.write(to: URL(fileURLWithPath: path))) != nil else { return false }
        return ContentFile.share(filePath: path, mimeType: "application/octet-stream")
    }

    /// Reads a file another app opened with CremePlanner: a content://
    /// address is read through the ContentResolver into a temporary file,
    /// a file:// address as it is.
    func openFile(atURLString urlString: String) async -> String? {
        if let url = URL(string: urlString), url.isFileURL { return await openFile(at: url) }
        // Read away from the main thread: any download can be opened with
        // CremePlanner, and a big one would freeze the app.
        guard let data = await Task.detached(operation: { ContentFile.data(atURLString: urlString) }).value else {
            lastError = String(localized: "Die Datei ließ sich nicht lesen.", bundle: .module)
            return nil
        }
        guard data.count <= Self.largestFile else {
            lastError = String(localized: "Die Datei ist zu groß für eine CremePlanner-Datei.", bundle: .module)
            return nil
        }
        let temporary = URL.temporaryDirectory.appendingPathComponent("opened-\(UUID().uuidString).cremeplanner")
        defer { try? FileManager.default.removeItem(at: temporary) }
        do {
            try data.write(to: temporary)
        } catch {
            lastError = error.localizedDescription
            return nil
        }
        return await openFile(at: temporary)
    }

    /// Reads a CremePlanner file — a shared recipe or a backup — and keeps
    /// what is new; answers with the sentence the alert shows, nil when
    /// the file was refused (the reason is in `lastError`).
    func openFile(at url: URL) async -> String? {
        let size = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int) ?? 0
        guard size <= Self.largestFile else {
            lastError = String(localized: "Die Datei ist zu groß für eine CremePlanner-Datei.", bundle: .module)
            return nil
        }
        guard let data = await Task.detached(operation: { try? Data(contentsOf: url) }).value else {
            lastError = String(localized: "Die Datei ließ sich nicht lesen.", bundle: .module)
            return nil
        }
        // Telling a recipe from a backup parses the whole file: not on the
        // main thread, a backup can be tens of megabytes.
        if await Task.detached(operation: { CosmeticRecipeShare.isRecipe(data) }).value { return receiveRecipe(data) }
        guard let restored = await restore(data) else { return nil }
        if restored.isEmpty { return String(localized: "Alles aus der Sicherung war schon da.", bundle: .module) }
        let recipes = restored.recipes, materials = restored.materials, batches = restored.batches, stock = restored.stock
        return String(localized: "Hinzugefügt – Rezepte: \(recipes), Rohstoffe: \(materials), Chargen: \(batches), Vorrat: \(stock).", bundle: .module)
    }

    /// Merges a backup in; what was added, nil when the file was refused.
    func restore(_ data: Data) async -> CosmeticRestoreResult? {
        do {
            // Decoded and its photos written away from the main thread,
            // each photo brought within the size limit.
            let decoded = try await Task.detached { () -> CareSendable<CosmeticBackup> in
                var backup = try CosmeticBackup.decode(data)
                for (id, photo) in backup.photos ?? [:] where !CarePhotoStore.exists(id) {
                    CarePhotoStore.write(PhotoShrinker.shrunk(photo), as: id)
                }
                backup.photos = nil
                return CareSendable(backup)
            }.value
            let backup = decoded.value
            var merged = CosmeticRestoreResult()
            if let transactional = store as? CosmeticTransactionalStore {
                try transactional.atomically { merged = try CosmeticRestore.merge(backup, into: store) }
            } else {
                merged = try CosmeticRestore.merge(backup, into: store)
            }
            let result = merged
            reload()
            // Photos from the backup were fitted as they were written.
            let missing = backup.shoppingList.filter { entry in !shoppingList.contains { $0.materialID == entry.materialID } }
            if !missing.isEmpty {
                addToShoppingList(entries: missing.map { CareShoppingEntry(materialID: $0.materialID, grams: $0.grams) })
            }
            return result
        } catch CosmeticBackup.ReadError.newerFormat {
            lastError = String(localized: "Die Sicherung stammt von einer neueren Version von CremePlanner. Bitte die App aktualisieren.", bundle: .module)
        } catch CosmeticBackup.ReadError.notABackup {
            lastError = String(localized: "Diese Datei ist keine Sicherung von CremePlanner.", bundle: .module)
        } catch {
            lastError = error.localizedDescription
        }
        return nil
    }

    func receiveRecipe(_ data: Data) -> String? {
        let share: CosmeticRecipeShare
        do {
            share = try CosmeticRecipeShare.decode(data)
        } catch CosmeticRecipeShare.ReadError.newerFormat {
            lastError = String(localized: "Das Rezept stammt von einer neueren Version von CremePlanner. Bitte die App aktualisieren.", bundle: .module)
            return nil
        } catch {
            lastError = String(localized: "Diese Datei ist kein Rezept von CremePlanner.", bundle: .module)
            return nil
        }
        let name = share.recipe.name
        let plan = CosmeticShareImport.plan(share, materials: materials, recipes: recipes)
        if plan.alreadyThere {
            return String(localized: "„\(name /*%@*/)“ ist schon in deinen Rezepten.", bundle: .module)
        }
        for (id, photo) in plan.photos where !CarePhotoStore.exists(id) {
            // A file from an older version or another app may carry a big photo.
            CarePhotoStore.write(PhotoShrinker.shrunk(photo), as: id)
        }
        for material in plan.newMaterials where !save(material) { return nil }
        for recipe in plan.recipes where !save(recipe) { return nil }
        var sentence = String(localized: "„\(name /*%@*/)“ ist jetzt in deinen Rezepten.", bundle: .module)
        if !plan.newMaterials.isEmpty {
            let names = plan.newMaterials.map { $0.name }.joined(separator: ", ")
            sentence += " " + String(localized: "Neue Rohstoffe: \(names /*%@*/).", bundle: .module)
        }
        for intermediate in plan.reusedIntermediates {
            let used = intermediate.name
            sentence += " " + String(localized: "Es verwendet dein Halbfertigprodukt „\(used /*%@*/)“.", bundle: .module)
        }
        return sentence
    }
}


extension View {
    /// "Sichern" (Android's "save as" for a backup) and "Wiederherstellen"
    /// (the file picker, for a backup or a shared recipe) with the report
    /// afterwards; the buttons that start them only set the two flags.
    func careFileActions(library: CareLibrary, exports: Binding<Bool>, imports: Binding<Bool>) -> some View {
        modifier(CareFileActions(library: library, exports: exports, imports: imports))
    }
}

struct CareFileActions: ViewModifier {
    let library: CareLibrary
    @Binding var exports: Bool
    @Binding var imports: Bool
    @State var exportURL: URL?
    @State var showsExporter = false
    @State var pickedURL: URL?
    @State var pickedName: String?
    @State var pickedType: String?
    /// The sentence after reading a file, kept apart from the alert's
    /// visibility (Android closes an alert before its button runs).
    @State var report = ""
    @State var showsReport = false

    func body(content: Content) -> some View {
        content
            // A file another app opened with CremePlanner, also one that
            // started the app (it waits until this view is here).
            .task {
                OpenedFile.shared.setHandler { urlString in
                    Task {
                        if let sentence = await library.openFile(atURLString: urlString) {
                            report = sentence
                            showsReport = true
                        }
                    }
                }
            }
            .onChange(of: exports) { _, wanted in
                guard wanted else { return }
                exports = false
                Task {
                    exportURL = await library.backupFile()
                    if exportURL != nil { showsExporter = true }
                }
            }
            // No completion: handing SkipKit's Result back from Kotlin to
            // Swift crashed (CookPlanner's finding); Android's dialog
            // confirms itself. With .data the name keeps .cremeplanner.
            .withDocumentExporter(isPresented: $showsExporter, contentType: .data, documentURL: exportURL)
            .withDocumentPicker(isPresented: $imports, allowedContentTypes: [.json, .data],
                                selectedDocumentURL: $pickedURL, selectedFilename: $pickedName, selectedFileMimeType: $pickedType)
            .onChange(of: pickedURL) { _, url in
                guard let url else { return }
                pickedURL = nil
                Task {
                    if let sentence = await library.openFile(at: url) {
                        report = sentence
                        showsReport = true
                    }
                }
            }
            .alert(String(localized: "CremePlanner-Datei", bundle: .module), isPresented: $showsReport) {
                Button {
                } label: {
                    Text(verbatim: "OK")
                }
            } message: {
                Text(report)
            }
    }
}

/// A value handed to a background task and back; the backup's plain
/// values are not marked Sendable.
struct CareSendable<Value>: @unchecked Sendable {
    let value: Value
    init(_ value: Value) { self.value = value }
}
