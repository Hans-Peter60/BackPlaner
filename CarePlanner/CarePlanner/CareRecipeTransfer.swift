//
//  CareRecipeTransfer.swift
//  CarePlanner
//
//  CremePlanner files (extension .cremeplanner; .careplanner from before
//  the rename still opens): one recipe shared from its page
//  (CosmeticRecipeShare), or a backup from the settings and the list
//  (CosmeticBackup). Tapping such a file in Mail, Messages or Files opens
//  the app; the file picker of the list reads both kinds too. A shared
//  recipe uses the raw materials and intermediates already here.
//

import BakePlannerCore
import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

extension UTType {
    /// Declared in Info.plist as an exported type, conforming to JSON.
    static let carePlannerFile = UTType(exportedAs: "de.hpm64625.CarePlanner.recipes")
}

/// One recipe for the share sheet, written when it asks.
struct CareRecipeFileExport: Transferable {
    let share: CosmeticRecipeShare

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .carePlannerFile) { export in
            SentTransferredFile(try export.writeFile())
        }
    }

    func writeFile() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("Export-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(CosmeticRecipeShare.fileName(for: share.recipe))
        try share.encoded().write(to: url, options: .atomic)
        return url
    }
}

extension CareLibrary {

    /// The largest file the app reads: 200 MB.
    static let largestFile = 200_000_000

    /// The file for one recipe, with its intermediates, raw materials and photos.
    func shareExport(of recipe: CosmeticRecipe) -> CareRecipeFileExport {
        CareRecipeFileExport(share: CosmeticRecipeShare.make(recipe, recipes: recipesByID, materials: materialsByID,
                                                             photo: CarePhotoStore.data))
    }

    /// Reads a CarePlanner file — a shared recipe or a backup — and keeps
    /// what is new; answers with the sentence the alert shows, nil when
    /// the file was refused (the reason is in `lastError`).
    func openFile(at url: URL) -> String? {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        // A backup of a large library with photos stays far below this;
        // anything bigger is not a CremePlanner file and would only fill the memory.
        let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
        guard size <= Self.largestFile else {
            lastError = String(localized: "Die Datei ist zu groß für eine CremePlanner-Datei.")
            return nil
        }
        guard let data = try? Data(contentsOf: url) else {
            lastError = String(localized: "Die Datei ließ sich nicht lesen.")
            return nil
        }
        if CosmeticRecipeShare.isRecipe(data) { return receiveRecipe(data) }
        guard let restored = restore(data) else { return nil }
        return restored.isEmpty ? String(localized: "Alles aus der Sicherung war schon da.")
            : String(localized: "Hinzugefügt – Rezepte: \(restored.recipes), Rohstoffe: \(restored.materials), Chargen: \(restored.batches), Vorrat: \(restored.stock).")
    }

    private func receiveRecipe(_ data: Data) -> String? {
        let share: CosmeticRecipeShare
        do {
            share = try CosmeticRecipeShare.decode(data)
        } catch CosmeticRecipeShare.ReadError.newerFormat {
            lastError = String(localized: "Das Rezept stammt von einer neueren Version von CremePlanner. Bitte die App aktualisieren.")
            return nil
        } catch {
            lastError = String(localized: "Diese Datei ist kein Rezept von CremePlanner.")
            return nil
        }
        let plan = CosmeticShareImport.plan(share, materials: materials, recipes: recipes)
        if plan.alreadyThere {
            return String(localized: "„\(share.recipe.name)“ ist schon in deinen Rezepten.")
        }
        // Photos first, so the synced records find them.
        for (id, photo) in plan.photos where !CarePhotoStore.exists(id) {
            CarePhotoStore.write(CarePhotoStore.incoming(photo), as: id)
        }
        for material in plan.newMaterials where !save(material) { return nil }
        for recipe in plan.recipes where !save(recipe) { return nil }
        var sentence = String(localized: "„\(share.recipe.name)“ ist jetzt in deinen Rezepten.")
        if !plan.newMaterials.isEmpty {
            sentence += " " + String(localized: "Neue Rohstoffe: \(plan.newMaterials.map(\.name).joined(separator: ", ")).")
        }
        for intermediate in plan.reusedIntermediates {
            sentence += " " + String(localized: "Es verwendet dein Halbfertigprodukt „\(intermediate.name)“.")
        }
        return sentence
    }
}
