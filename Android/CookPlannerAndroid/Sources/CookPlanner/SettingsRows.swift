import BakePlannerCore
import BakePlannerMedia
import Foundation
import SwiftUI
#if os(Android)
import SkipFirebaseAuth
#endif

// The rows every app's Settings ends with, the same in BakePlanner,
// CookPlanner and CremePlanner and as on the iPhone: the help pages,
// the user ID and the version, each with its symbol. ("book",
// "questionmark.circle" and "building.columns" are symbolsets in
// Module.xcassets; Skip brings the others.)

/// Symbol, title and an optional value, laid out as a Label in an iPhone
/// form: the symbol in the accent colour, a link's title too.
struct SettingsRowLabel: View {
    let title: String
    let systemImage: String
    var value: String? = nil
    var isLink = false
    var isLoading = false
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .foregroundStyle(Palette.accentText(colorScheme))
                .frame(width: 24)
            Text(title)
                .foregroundStyle(isLink ? Palette.accentText(colorScheme) : Color.primary)
            Spacer()
            if isLoading {
                ProgressView()
            } else if let value {
                Text(value)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// A row that opens `url` in the browser.
func helpLink(_ title: String, systemImage: String, url: URL) -> some View {
    Button {
        Task { _ = await UIApplication.shared.open(url) }
    } label: {
        SettingsRowLabel(title: title, systemImage: systemImage, isLink: true)
    }
}

/// The version and build ("2.5 (18)"), for testers' reports.
struct VersionRow: View {
    var body: some View {
        SettingsRowLabel(title: String(localized: "Version", bundle: .module), systemImage: "info.circle",
                         value: AndroidDevice.appVersion)
    }
}

/// This installation's Firebase user ID, to send to the developer: listed
/// in Firestore's `admins`, it lifts the import limits for an
/// administrator. Shared as text, shown shortened, as on the iPhone.
struct SupportIDRow: View {
    @State var uid: String?
    /// The sign-in did not succeed (offline, say); a tap tries again.
    @State var failed = false

    var body: some View {
        let title = String(localized: "Benutzerkennung teilen", bundle: .module)
        Group {
            if let uid {
                ShareLink(item: uid) {
                    SettingsRowLabel(title: title, systemImage: "person.text.rectangle",
                                     value: String(uid.prefix(8)) + "…", isLink: true)
                }
            } else if failed {
                Button {
                    failed = false
                    Task { await load() }
                } label: {
                    SettingsRowLabel(title: title, systemImage: "person.text.rectangle",
                                     value: String(localized: "Nicht verfügbar", bundle: .module), isLink: true)
                }
            } else {
                SettingsRowLabel(title: title, systemImage: "person.text.rectangle", isLink: true, isLoading: true)
            }
        }
        .task { await load() }
    }

    /// Signed in at the app's first use of Firebase at the latest; until
    /// then the row signs in itself, so it always has an ID to send.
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
