import BakePlannerCore
import Foundation

/// What to tell the person when the cloud AI, the recipe database or a
/// file refused. An error from the Kotlin side reads only
/// "SwiftJNI.ThrowableError error 1." as `localizedDescription`; the
/// Functions' answers arrive as NSError in "com.firebase.functions" with
/// the gRPC code, the monthly allowance only named in the text.
enum CloudErrorText {

    /// The message for `error`, in the app's words where the error is known.
    static func message(for error: Error) -> String {
        if let known = cloudMessage(for: error) { return known }
        if let described = (error as? LocalizedError)?.errorDescription { return described }
        let text = String(describing: error)
        return text.contains("ThrowableError") ? error.localizedDescription : text
    }

    /// The message for a cloud call that failed, nil for errors that are
    /// none of the known kinds.
    static func cloudMessage(for error: Error) -> String? {
        let nsError = error as NSError
        let text = "\(error)".lowercased()
        if nsError.domain == "com.firebase.functions" {
            switch nsError.code {
            case 8:
                return isMonthly(text)
                    ? String(localized: "Die kostenlosen Cloud-Importe dieses Monats sind aufgebraucht. Mit BakePlanner Pro gibt es kein Monatslimit.", bundle: .module)
                    : String(localized: "Das stündliche Limit der Cloud-KI ist erreicht. Bitte später noch einmal.", bundle: .module)
            case 4:
                return String(localized: "Die Analyse hat zu lange gedauert. Bitte noch einmal versuchen, bei langen Rezepten vielleicht in zwei Teilen.", bundle: .module)
            case 14:
                return String(localized: "Keine Verbindung zur Cloud-KI. Bitte die Internetverbindung prüfen und noch einmal versuchen.", bundle: .module)
            case 7, 9, 16:
                return String(localized: "Die Cloud-KI hat die Anfrage nicht zugelassen. Bitte die App aktualisieren oder später noch einmal versuchen.", bundle: .module)
            default:
                break
            }
        }
        if text.contains("unknownhost") || text.contains("unable to resolve") || text.contains("network is unreachable")
            || text.contains("failed to connect") {
            return String(localized: "Keine Verbindung zur Cloud-KI. Bitte die Internetverbindung prüfen und noch einmal versuchen.", bundle: .module)
        }
        return nil
    }

    /// Whether `error` says the month's free cloud imports are used up.
    static func isMonthlyLimit(_ error: Error) -> Bool {
        let nsError = error as NSError
        return nsError.domain == "com.firebase.functions" && nsError.code == 8 && isMonthly("\(error)".lowercased())
    }

    private static func isMonthly(_ text: String) -> Bool {
        text.contains("monthly") || text.contains("monat") || text.contains("month") || text.contains("mois")
    }
}
