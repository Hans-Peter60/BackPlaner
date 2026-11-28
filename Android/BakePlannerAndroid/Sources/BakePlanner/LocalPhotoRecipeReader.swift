import BakePlannerCore
import BakePlannerMedia
import Foundation

/// "Aus Fotos" without the cloud: the pages are read on the device with
/// ML Kit (TextReader) and turned into a recipe by the package's rules
/// (GeneralRecipeParser) — what the iPhone does with Vision when the cloud
/// is not chosen or not reachable. Nothing leaves the phone.
@MainActor
enum LocalPhotoRecipeReader {

    struct Outcome {
        let recipe: RecipeFB
        let warnings: [String]
    }

    enum Failure: LocalizedError {
        /// The reader did not answer within the time given.
        case timeout
        /// ML Kit could not read the picture.
        case failed

        var errorDescription: String? {
            switch self {
            case .timeout:
                return String(localized: "Die Texterkennung hat zu lange gedauert. Bitte noch einmal versuchen.", bundle: .module)
            case .failed:
                return String(localized: "Die Texterkennung ist fehlgeschlagen. Bitte ein anderes Foto versuchen.", bundle: .module)
            }
        }
    }

    /// Reads `pages` (pictures as the app keeps them) and parses the
    /// recipe. `progress` is told which page is being read.
    static func read(pages: [Data], progress: (Int, Int) -> Void = { _, _ in }) async throws -> Outcome {
        var lines: [RecognizedRecipeLine] = []
        for (index, data) in pages.enumerated() {
            progress(index + 1, pages.count)
            lines += try await readLines(of: data, page: index)
        }
        let ordered = RecognizedRecipeLine.inReadingOrder(lines)
        guard !ordered.isEmpty else { throw RecipeImageAnalysisError.noTextRecognized }
        let parsed = try GeneralRecipeParser(lines: ordered).parse()
        let recipe = parsed.recipe
        if recipe.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            recipe.name = String(ordered[0].text.prefix(80))
        }
        guard RecipeImportCheck.hasRecipeData(recipe) else {
            throw RecipeImageAnalysisError.insufficientRecipeData
        }
        RecipeImportStepText.applyDefaultDuration(to: recipe.instructions)
        logger.info("photo import: read \(ordered.count) lines on the device, \(recipe.components.count) components, \(recipe.instructions.count) steps")
        return Outcome(recipe: recipe, warnings: parsed.warnings)
    }

    /// The lines of one page with their boxes, as the parsers expect them.
    /// The picture is shrunk for the reader (PhotoShrinker), which also
    /// turns it upright, and written to a file ML Kit can open.
    private static func readLines(of data: Data, page: Int) async throws -> [RecognizedRecipeLine] {
        guard let photo = PhotoShrinker.analysisPhoto(data) else { throw RecipeImageAnalysisError.invalidImage }
        let file = URL.temporaryDirectory.appendingPathComponent("import-\(UUID().uuidString).jpg")
        try photo.write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        let reader = TextReader()
        reader.read(path: file.path)
        // The reader answers by its state; a page takes a second or two,
        // a dense book page a little longer.
        for _ in 0..<240 {
            try await Task.sleep(nanoseconds: 250_000_000)
            if reader.state != "reading" { break }
        }
        switch reader.state {
        case "done":
            break
        case "reading":
            throw Failure.timeout
        default:
            throw Failure.failed
        }
        var lines: [RecognizedRecipeLine] = []
        let boxes = reader.lineBoxes
        for (index, text) in reader.lineTexts.enumerated() where boxes.count >= (index + 1) * 4 {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty,
                  let line = RecognizedRecipeLine(page: page, text: trimmed,
                                                  pixelLeft: boxes[index * 4], pixelTop: boxes[index * 4 + 1],
                                                  pixelRight: boxes[index * 4 + 2], pixelBottom: boxes[index * 4 + 3],
                                                  imageWidth: reader.imageWidth, imageHeight: reader.imageHeight)
            else { continue }
            lines.append(line)
        }
        return lines
    }
}
