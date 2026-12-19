import BakePlannerCore
import BakePlannerMedia
import Foundation
import SkipKit
import SwiftUI
#if os(Android)
import SkipFirebaseCore
import SkipFirebaseAuth
@preconcurrency import SkipFirebaseFunctions
#endif

/// The call to the Cloud Function analyzeCosmeticRecipe, as on the iPhone
/// (CareImportClient.swift there): the recipe text goes up, the
/// structured recipe comes back. The function wants a signed-in user and
/// App Check (installed in Main.kt); the user is anonymous, signed in on
/// first use.
enum CareImportClient {

    enum ImportError: LocalizedError {
        case unavailable
        case invalidResponse
        case analysisFailed
        case hourlyLimit
        case notAllowed
        case offline
        case timedOut
        case other(String)

        var errorDescription: String? {
            switch self {
            case .unavailable:
                return String(localized: "Der Rezept-Import ist noch nicht eingerichtet.", bundle: .module)
            case .notAllowed:
                return String(localized: "Der Analyse-Dienst hat die Anfrage nicht zugelassen. Bitte die App aktualisieren oder später noch einmal versuchen.", bundle: .module)
            case .invalidResponse:
                return String(localized: "Die Antwort der Analyse war unvollständig.", bundle: .module)
            case .analysisFailed:
                return String(localized: "Das Rezept konnte gerade nicht analysiert werden. Bitte gleich noch einmal versuchen.", bundle: .module)
            case .hourlyLimit:
                return String(localized: "Das stündliche Analyse-Limit ist erreicht. Bitte später noch einmal.", bundle: .module)
            case .offline:
                return String(localized: "Keine Verbindung zum Analyse-Dienst. Bitte die Internetverbindung prüfen und noch einmal versuchen.", bundle: .module)
            case .timedOut:
                return String(localized: "Die Analyse hat zu lange gedauert. Bitte noch einmal versuchen.", bundle: .module)
            case .other(let message):
                return message
            }
        }
    }

    /// The number after "code=" in an error's text, if any.
    static func functionsCode(in message: String) -> Int? {
        guard let range = message.range(of: "code=") else { return nil }
        let digits = message[range.upperBound...].prefix { $0.isNumber }
        return Int(digits)
    }

    /// Starts Firebase; App Check follows in Main.kt.
    static func configure() {
        #if os(Android)
        FirebaseApp.configure()
        #endif
    }

    /// Reads a cosmetics recipe from its text; `sourceURL` for a web page.
    @MainActor
    static func analyze(_ text: String, sourceURL: URL?) async throws -> CloudCosmeticAnalysis {
        #if os(Android)
        do {
            if Auth.auth().currentUser == nil {
                _ = try await Auth.auth().signInAnonymously()
            }
            let callable = Functions.functions(region: "europe-west1").httpsCallable("analyzeCosmeticRecipe")
            callable.timeoutInterval = 250
            var payload: [String: Any] = ["text": text]
            if let sourceURL { payload["sourceURL"] = sourceURL.absoluteString }
            let result = try await callable.call(payload)
            guard let answer = result.data as? [String: Any], JSONSerialization.isValidJSONObject(answer) else {
                throw ImportError.invalidResponse
            }
            let data = try JSONSerialization.data(withJSONObject: answer)
            do {
                return try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: data)
            } catch {
                throw ImportError.invalidResponse
            }
        } catch let error as ImportError {
            throw error
        } catch {
            // skip-firebase hands the function's answer over as an NSError
            // in com.firebase.functions with the gRPC code (CookPlanner's finding).
            logger.error("cosmetic analysis failed: \(error)")
            let message = "\(error)".lowercased()
            // Across the bridge `error as NSError` lost the domain (it read
            // SwiftJNI.ThrowableError), so the function's gRPC code is read
            // from the text: "Error Domain=com.firebase.functions Code=16".
            if message.contains("com.firebase.functions"), let code = Self.functionsCode(in: message) {
                switch code {
                case 8: throw ImportError.hourlyLimit
                case 13: throw ImportError.analysisFailed
                case 4: throw ImportError.timedOut
                case 14: throw ImportError.offline
                case 7, 9, 16: throw ImportError.notAllowed
                default: break
                }
            }
            if message.contains("network") || message.contains("unknownhost") || message.contains("unable to resolve") {
                throw ImportError.offline
            }
            if message.contains("timeout") || message.contains("timed out") { throw ImportError.timedOut }
            throw ImportError.other(error.localizedDescription)
        }
        #else
        throw ImportError.unavailable
        #endif
    }
}

/// A recipe from pasted text, from a web page or from photos, read by the
/// cloud AI and kept for checking in the editor, as on the iPhone
/// (RecipeImportView.swift there). Photos are read on the phone
/// (TextReader in BakePlannerMedia, ML Kit); their text lands in the
/// field, where it is checked before the analysis. Only text leaves the
/// phone.
struct RecipeImportView: View {
    enum Source { case text, web, photo }

    let library: CareLibrary
    let source: Source
    /// Called with the kept product, for the editor to open.
    let onImported: (CosmeticRecipe) -> Void
    @State var text = ""
    @State var address = ""
    @State var isAnalyzing = false
    @State var failure: String?
    @State var result: CosmeticImportResult?
    @State var takesPhoto = false
    @State var picksPhoto = false
    @State var pickedURL: URL?
    @State var pickedName: String?
    @State var pickedType: String?
    @State var isReading = false
    @State var reader = TextReader()
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme

    static let minimumCharacters = 40

    var body: some View {
        NavigationStack {
            Form {
                if let result {
                    resultSections(result)
                } else {
                    inputSections
                }
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Abbrechen", bundle: .module)) { dismiss() }
                }
            }
        }
        .tint(Palette.accent(colorScheme))
        .cameraPicker(isPresented: $takesPhoto, forReading: true) { data in
            readText(on: data)
        }
        .withDocumentPicker(isPresented: $picksPhoto, allowedContentTypes: [.image],
                            selectedDocumentURL: $pickedURL, selectedFilename: $pickedName,
                            selectedFileMimeType: $pickedType)
        .onChange(of: pickedURL) { _, url in
            guard let url else { return }
            pickedURL = nil
            // Read away from the main thread, and sharp enough to read.
            Task {
                let data = await Task.detached { () -> Data? in
                    guard let raw = try? Data(contentsOf: url) else { return nil }
                    return PhotoShrinker.pagePhoto(raw)
                }.value
                if let data {
                    readText(on: data)
                }
            }
        }
    }

    var title: String {
        switch source {
        case .text: return String(localized: "Aus Text importieren", bundle: .module)
        case .web: return String(localized: "Aus Webseite importieren", bundle: .module)
        case .photo: return String(localized: "Aus Fotos importieren", bundle: .module)
        }
    }

    // MARK: Input

    @ViewBuilder
    var inputSections: some View {
        if source == .photo {
            Section {
                if isReading {
                    HStack(spacing: 10) {
                        ProgressView()
                        Text(String(localized: "Text wird erkannt …", bundle: .module))
                    }
                } else {
                    Button(String(localized: "Foto aufnehmen", bundle: .module)) { takesPhoto = true }
                    Button(String(localized: "Foto auswählen", bundle: .module)) { picksPhoto = true }
                }
            } footer: {
                Text(String(localized: "Ein Buch oder ein Zettel: Der Text wird auf dem Telefon erkannt und erscheint im Feld zum Prüfen. Mehrere Seiten nacheinander aufnehmen. Die Fotos verlassen das Gerät nicht.", bundle: .module))
            }
        }
        Section {
            if source == .web {
                TextField(String(localized: "Adresse der Rezeptseite", bundle: .module), text: $address)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)
            } else {
                TextField(String(localized: "Rezepttext", bundle: .module), text: $text, axis: .vertical)
                    .lineLimit(20)
            }
        } footer: {
            Text(source == .web
                 ? String(localized: "Die Seite wird auf dem Telefon geladen; nur ihr Text geht zur Analyse.", bundle: .module)
                 : String(localized: "Zutaten und Zubereitung einfügen, z. B. aus einer Notiz oder E-Mail. Nur dieser Text wird zur Analyse gesendet.", bundle: .module))
        }
        Section {
            if isAnalyzing {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(String(localized: "Wird analysiert … das dauert bis zu einer Minute.", bundle: .module))
                }
            } else {
                Button(String(localized: "Analysieren", bundle: .module)) { analyze() }
                    .disabled(!canAnalyze)
            }
            if let failure {
                Text(failure)
                    .font(.footnote)
                    .foregroundStyle(Palette.danger(colorScheme))
            }
        }
    }

    var canAnalyze: Bool {
        guard !isAnalyzing else { return false }
        if source == .web { return RecipeWebPageLoader.normalizedURL(from: address) != nil }
        return text.trimmingCharacters(in: .whitespacesAndNewlines).count >= Self.minimumCharacters
    }

    /// Reads the photo's text on the phone and adds it to the field, a
    /// blank line after what is there already.
    func readText(on data: Data) {
        let file = URL.temporaryDirectory.appendingPathComponent("import-\(UUID().uuidString).jpg")
        do {
            try data.write(to: file)
        } catch {
            failure = error.localizedDescription
            return
        }
        failure = nil
        isReading = true
        reader.read(path: file.path)
        Task {
            // The reader answers by its state; a page takes a second or two.
            for _ in 0..<120 {
                try? await Task.sleep(nanoseconds: 250_000_000)
                if reader.state != "reading" { break }
            }
            isReading = false
            try? FileManager.default.removeItem(at: file)
            let found = reader.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if reader.state == "done" && !found.isEmpty {
                let current = text.trimmingCharacters(in: .whitespacesAndNewlines)
                text = current.isEmpty ? found : current + "\n\n" + found
            } else if reader.state == "reading" {
                failure = String(localized: "Die Texterkennung hat zu lange gedauert. Bitte noch einmal versuchen.", bundle: .module)
            } else if reader.state == "failed" {
                failure = String(localized: "Die Texterkennung ist fehlgeschlagen. Bitte ein anderes Foto versuchen.", bundle: .module)
            } else {
                failure = String(localized: "Auf den Bildern wurde kein Text erkannt.", bundle: .module)
            }
        }
    }

    func analyze() {
        failure = nil
        isAnalyzing = true
        let materials = library.materials
        let existing = library.recipes
        Task {
            defer { isAnalyzing = false }
            do {
                var body = text
                var url: URL?
                if source == .web, let pageURL = RecipeWebPageLoader.normalizedURL(from: address) {
                    let page = try await RecipeWebPageLoader.load(pageURL)
                    body = page.analysisText
                    url = pageURL
                }
                let analysis = try await CareImportClient.analyze(body, sourceURL: url)
                let names = CosmeticImport.Names(
                    recipe: String(localized: "Neues Rezept", bundle: .module),
                    block: String(localized: "Zutaten", bundle: .module),
                    preservation: String(localized: "Konservierung", bundle: .module),
                    intermediate: { number in String(localized: "Halbfertigprodukt \(number)", bundle: .module) },
                    intermediateFor: { part, product in String(localized: "\(part /*%@*/) für \(product /*%@*/)", bundle: .module) })
                result = CosmeticImport.convert(analysis.recipe, materials: materials, existingRecipes: existing,
                                                source: url?.absoluteString ?? "", names: names)
            } catch {
                failure = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            }
        }
    }

    // MARK: Result

    @ViewBuilder
    func resultSections(_ result: CosmeticImportResult) -> some View {
        Section(String(localized: "Gefunden", bundle: .module)) {
            ForEach(result.recipes, id: \.id) { recipe in
                VStack(alignment: .leading, spacing: 2) {
                    Text(recipe.name)
                        .foregroundStyle(Palette.cardTitle(colorScheme))
                    Text(recipe.isIntermediate ? String(localized: "Halbfertigprodukt", bundle: .module) : recipe.productType.title)
                        .font(.footnote)
                        .foregroundStyle(Palette.subtitle(colorScheme))
                }
            }
        }
        if !result.reusedIntermediates.isEmpty {
            Section {
                ForEach(result.reusedIntermediates, id: \.id) { recipe in
                    Text(recipe.name)
                }
            } header: {
                Text(String(localized: "Schon vorhanden", bundle: .module))
            } footer: {
                Text(String(localized: "Gleiche Rezeptur wie ein Halbfertigprodukt, das du schon hast; es wird verwendet, samt Vorrat.", bundle: .module))
            }
        }
        if !result.newMaterials.isEmpty {
            Section {
                ForEach(result.newMaterials, id: \.id) { material in
                    HStack {
                        Text(material.name)
                        Spacer()
                        Text(material.category.title)
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text(String(localized: "Neue Rohstoffe", bundle: .module))
            } footer: {
                Text(String(localized: "Werden angelegt; Dichte und INCI-Namen unter Rohstoffe ergänzen.", bundle: .module))
            }
        }
        if !result.warnings.isEmpty || !result.missingAmounts.isEmpty {
            Section(String(localized: "Bitte prüfen", bundle: .module)) {
                ForEach(keyedRows(result.warnings.map { "⚠ " + $0 } + result.missingAmounts.map { name in
                    String(localized: "Ohne Menge: \(name /*%@*/)", bundle: .module)
                }, "check"), id: \.key) { row in
                    Text(row.text)
                        .foregroundStyle(Palette.warning(colorScheme))
                }
            }
        }
        Section {
            Button(String(localized: "Übernehmen und bearbeiten", bundle: .module)) {
                if let product = library.adopt(result) {
                    dismiss()
                    onImported(product)
                }
            }
            Button(String(localized: "Noch einmal", bundle: .module)) { self.result = nil }
        }
    }
}

/// This installation's Firebase user ID, to send to the developer: listed
/// in Firestore's `admins`, it lifts the import limits for an
/// administrator. Shared as text, as on the iPhone.
struct SupportIDRow: View {
    @State var uid: String?
    /// The sign-in did not succeed (offline, say); a tap tries again.
    @State var failed = false

    var body: some View {
        Group {
            if let uid {
                ShareLink(item: uid) {
                    HStack {
                        Text(String(localized: "Benutzerkennung teilen", bundle: .module))
                        Spacer()
                        Text(String(uid.prefix(8)) + "…")
                            .foregroundStyle(.secondary)
                    }
                }
            } else if failed {
                Button {
                    failed = false
                    Task { await load() }
                } label: {
                    HStack {
                        Text(String(localized: "Benutzerkennung teilen", bundle: .module))
                        Spacer()
                        Text(String(localized: "nicht verfügbar", bundle: .module))
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                HStack {
                    Text(String(localized: "Benutzerkennung teilen", bundle: .module))
                    Spacer()
                    ProgressView()
                }
            }
        }
        .task { await load() }
    }

    /// Signed in at the first import at the latest; until then the row
    /// signs in itself, so the row is always there and has an ID to send.
    func load() async {
        #if os(Android)
        if Auth.auth().currentUser == nil {
            _ = try? await Auth.auth().signInAnonymously()
        }
        uid = Auth.auth().currentUser?.uid
        failed = uid == nil
        #endif
    }
}
