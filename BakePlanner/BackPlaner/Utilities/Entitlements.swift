//
//  Entitlements.swift
//  BackPlaner
//
//  The one place that answers "may this feature be used?". Every Pro call
//  site asks here and nowhere else, so turning the purchase on is one
//  switch in the Firestore document, not a hunt through the views.
//
//  A feature is open when the configuration does not require Pro, when
//  this installation bought Pro, or when it is grandfathered — downloaded
//  before the purchase existed — and the feature was already in the app on
//  that day (ProFeature.introducedBuild). What was free when someone came
//  stays free for them; what came later costs them what it costs everyone.
//  Fail open: without a loaded configuration everything is free.
//

import BakePlannerCore
import FirebaseAppCheck
import FirebaseAuth
import FirebaseCore
import Foundation
import Observation
import WidgetKit
import os

@Observable
@MainActor
final class Entitlements {

    static let shared = Entitlements(configStore: .shared, store: .shared)

    private let configStore: MonetizationConfigStore
    private let store: ProStore

    init(configStore: MonetizationConfigStore, store: ProStore) {
        self.configStore = configStore
        self.store = store
    }

    /// The decision, with the pieces it was made from — the package's,
    /// shared with Android (BakePlannerCore/ProAccess.swift).
    typealias Resolution = ProResolution

    nonisolated static func resolve(config: MonetizationConfig, purchased: Bool, originalAppVersion: String?) -> Resolution {
        ProAccess.resolve(config: config, purchased: purchased, originalAppVersion: originalAppVersion)
    }

    var resolution: Resolution {
        // An administrator has Pro without the purchase; a UI-test override
        // fixes the decision and knows no administrators.
        let isAdmin = UITestSupport.monetizationOverride == nil && AdminStatus.shared.isAdmin
        return Self.resolve(config: configStore.config,
                            purchased: store.hasPurchased || isAdmin,
                            originalAppVersion: store.originalAppVersion)
    }

    /// Whether `feature` may be used right now.
    func isUnlocked(_ feature: ProFeature) -> Bool {
        resolution.unlocked(feature)
    }

    /// Whether there is nothing left to buy: Pro was bought, or every
    /// feature is open anyway. A grandfathered installation that lacks the
    /// newer features is offered the purchase.
    var hasEverything: Bool {
        resolution.unlocksEverything
    }

    /// What a cloud import sends so the Functions can verify Pro for
    /// themselves: the App Store's signed purchase, or for a grandfathered
    /// installation the signed AppTransaction. Empty without Pro, and
    /// under a UI-test override, which has nothing signed to show.
    var proClaim: [String: String] {
        let resolution = resolution
        guard resolution.isPro else { return [:] }
        if store.hasPurchased, let jws = store.purchaseJWS {
            return ["proTransaction": jws]
        }
        if resolution.isGrandfathered, let jws = store.appTransactionJWS {
            return ["proAppTransaction": jws]
        }
        return [:]
    }

    var isPro: Bool { resolution.isPro }
    var storeVisible: Bool { resolution.storeVisible }
    var proRequired: Bool { resolution.proRequired }

    /// Starts the configuration and the store, and keeps the widget's copy
    /// of the decision current. Called once at launch.
    func start() {
        configStore.start()
        store.start()
        AdminStatus.shared.start()
        mirrorForWidgets()
    }

    /// The widget extension cannot ask StoreKit or Firestore in time for a
    /// timeline, so the resolved decision is written into the App Group
    /// (read by `PlanSnapshot.widgetsUnlocked`) and the timelines reload
    /// whenever it changes.
    private func mirrorForWidgets() {
        let unlocked = withObservationTracking { [self] in
            resolution.unlocked(.widgets)
        } onChange: { [weak self] in
            Task { @MainActor in
                self?.mirrorForWidgets()
            }
        }
        let defaults = UserDefaults(suiteName: PlanSnapshot.appGroupIdentifier)
        let previous = defaults?.object(forKey: PlanSnapshot.widgetsUnlockedKey) as? Bool
        guard previous != unlocked else { return }
        defaults?.set(unlocked, forKey: PlanSnapshot.widgetsUnlockedKey)
        WidgetCenter.shared.reloadAllTimelines()
        AppLog.store.info("Widgets unlocked: \(unlocked)")
    }
}

// MARK: - Administrator

/// Whether this installation's Firebase user is listed in Firestore's
/// `admins` (see `AdminAccess`): an administrator has Pro without the
/// purchase. The answer is cached, so it also holds offline, and asked
/// again at launch and whenever the app comes back to the front.
@Observable
@MainActor
final class AdminStatus {

    static let shared = AdminStatus()

    private static let cacheKey = "admin.isAdmin"
    private static let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "app", category: "admin")

    private(set) var isAdmin = UserDefaults.standard.bool(forKey: AdminStatus.cacheKey)
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        // Asked whenever the Firebase user changes: the app signs in on its
        // own at launch, and signing in with Apple switches the user.
        _ = Auth.auth().addStateDidChangeListener { _, _ in
            Task { @MainActor in await AdminStatus.shared.refresh() }
        }
    }

    /// GET of the user's own `admins` document through Firestore's REST
    /// interface, with the App Check token.
    func refresh() async {
        // Tests fix what is unlocked and must not depend on the network.
        guard !UITestSupport.isActive, !UITestSupport.isUnitTestHost else { return }
        do {
            // The app signs in elsewhere; without a user there is no one
            // to look up, and the listener asks again once there is.
            guard let user = Auth.auth().currentUser else { return }
            let idToken = try await user.getIDToken()
            let projectID = FirebaseApp.app()?.options.projectID ?? "back-planer"
            guard let url = URL(string: "https://firestore.googleapis.com/v1/projects/\(projectID)/databases/(default)/documents/\(AdminAccess.document(for: user.uid))") else { return }
            var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
            request.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
            if let appCheck = try? await AppCheck.appCheck().token(forcingRefresh: false) {
                request.setValue(appCheck.token, forHTTPHeaderField: "X-Firebase-AppCheck")
            }
            let (_, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let fresh = AdminAccess.isAdmin(httpStatus: status, cached: isAdmin)
            guard fresh != isAdmin else { return }
            isAdmin = fresh
            UserDefaults.standard.set(fresh, forKey: Self.cacheKey)
            Self.log.info("Administrator: \(fresh)")
        } catch {
            // Keep what was cached; offline is no reason to lock or unlock.
            Self.log.error("Administrator check failed: \(error.localizedDescription)")
        }
    }
}
