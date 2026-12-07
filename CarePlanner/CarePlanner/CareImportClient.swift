//
//  CareImportClient.swift
//  CarePlanner
//
//  The call to the Cloud Function analyzeCosmeticRecipe: the recipe text
//  goes up, the structured recipe comes back (CloudCosmeticAnalysis). The
//  function wants a signed-in user and App Check; the user is anonymous,
//  signed in on first use. Firebase only runs once the app is registered
//  (GoogleService-Info.plist in the bundle, docs/careplanner/Import.md);
//  until then the import says it is not set up.
//

import BakePlannerCore
import FirebaseAppCheck
import FirebaseAuth
import FirebaseCore
@preconcurrency import FirebaseFunctions
import Foundation

/// App Attest on devices; in DEBUG builds the debug provider, whose token
/// printed at first launch is registered once in the Firebase console.
final class CareAppCheckProviderFactory: NSObject, AppCheckProviderFactory {
    func createProvider(with app: FirebaseApp) -> AppCheckProvider? {
        #if DEBUG
        return AppCheckDebugProvider(app: app)
        #else
        return AppAttestProvider(app: app)
        #endif
    }
}

final class CareImportClient: @unchecked Sendable {
    static let shared = CareImportClient()

    /// Whether the app is registered with Firebase, so the import can run.
    static var isAvailable: Bool {
        Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil
    }

    /// Starts Firebase with App Check, once, when the app is registered.
    static func configure() {
        guard isAvailable, FirebaseApp.app() == nil else { return }
        AppCheck.setAppCheckProviderFactory(CareAppCheckProviderFactory())
        FirebaseApp.configure()
    }

    private init() {}

    /// Reads a cosmetics recipe from its text; `sourceURL` for a web page.
    func analyze(_ text: String, sourceURL: URL? = nil) async throws -> CloudCosmeticAnalysis {
        guard Self.isAvailable else { throw CareImportError.notSetUp }
        if Auth.auth().currentUser == nil {
            do {
                try await Auth.auth().signInAnonymously()
            } catch {
                throw CareImportError.from(error)
            }
        }
        let callable = Functions.functions(region: "europe-west1").httpsCallable("analyzeCosmeticRecipe")
        callable.timeoutInterval = 250
        var payload: [String: Any] = ["text": text]
        if let sourceURL { payload["sourceURL"] = sourceURL.absoluteString }
        let result: HTTPSCallableResult
        do {
            result = try await callable.call(payload)
        } catch {
            throw CareImportError.from(error)
        }
        guard let answer = result.data as? [String: Any], JSONSerialization.isValidJSONObject(answer) else {
            throw CareImportError.invalidResponse
        }
        let data = try JSONSerialization.data(withJSONObject: answer)
        do {
            return try JSONDecoder().decode(CloudCosmeticAnalysis.self, from: data)
        } catch {
            throw CareImportError.invalidResponse
        }
    }
}

enum CareImportError: LocalizedError {
    case notSetUp
    case invalidResponse
    /// The analysis itself failed on the server (the model did not answer).
    case analysisFailed
    case hourlyLimit
    case offline
    case timedOut
    case notAllowed
    case other(String)

    static func from(_ error: Error) -> CareImportError {
        if error is CancellationError { return .other("") }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            switch URLError.Code(rawValue: nsError.code) {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .cannotFindHost,
                 .cannotConnectToHost, .dnsLookupFailed, .internationalRoamingOff:
                return .offline
            case .timedOut:
                return .timedOut
            default:
                break
            }
        }
        if nsError.domain == FunctionsErrorDomain {
            switch FunctionsErrorCode(rawValue: nsError.code) {
            case .resourceExhausted: return .hourlyLimit
            case .internal: return .analysisFailed
            case .unavailable: return .offline
            case .deadlineExceeded: return .timedOut
            case .unauthenticated, .permissionDenied, .failedPrecondition: return .notAllowed
            default: break
            }
        }
        if nsError.domain == AuthErrorDomain {
            return AuthErrorCode(rawValue: nsError.code) == .networkError ? .offline : .notAllowed
        }
        return .other(error.localizedDescription)
    }

    var errorDescription: String? {
        switch self {
        case .notSetUp:
            return String(localized: "Der Rezept-Import ist noch nicht eingerichtet.")
        case .invalidResponse:
            return String(localized: "Die Antwort der Analyse war unvollständig.")
        case .analysisFailed:
            return String(localized: "Das Rezept konnte gerade nicht analysiert werden. Bitte gleich noch einmal versuchen.")
        case .hourlyLimit:
            return String(localized: "Das stündliche Analyse-Limit ist erreicht. Bitte später noch einmal.")
        case .offline:
            return String(localized: "Keine Verbindung zum Analyse-Dienst. Bitte die Internetverbindung prüfen und noch einmal versuchen.")
        case .timedOut:
            return String(localized: "Die Analyse hat zu lange gedauert. Bitte noch einmal versuchen.")
        case .notAllowed:
            return String(localized: "Der Analyse-Dienst hat die Anfrage nicht zugelassen. Bitte die App aktualisieren oder später noch einmal versuchen.")
        case .other(let message):
            return message
        }
    }
}
