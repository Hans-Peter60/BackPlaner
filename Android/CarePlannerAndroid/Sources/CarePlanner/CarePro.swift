import BakePlannerCore
import Foundation
import Observation
import PlayBilling
import SkipFuse
#if os(Android)
import SkipFirebaseAuth
import SkipFirebaseFirestore
#endif

/// CremePlanner Pro on Android: the switches from Firestore, the one-time
/// purchase from Google Play, and the iPhone's decision
/// (`CosmeticProAccess.resolve` in the package) made from both. The
/// switches live in their own document, `config/careplannerMonetizationAndroid`,
/// so Pro can go live on Android without locking the iPhone before its
/// purchase exists (and the other way round). Fail open: without the
/// document everything is free.
///
/// Whoever had the app before Pro keeps it: Google Play does not say which
/// build was installed first, so the first launch of a build with Pro
/// writes it down (`CosmeticProAccess.originalBuild`) – build 0 for an
/// installation that already had its starter materials, which every
/// `grandfatherBeforeBuild` grandfathers.
@MainActor
@Observable
final class CarePro {
    static let shared = CarePro()

    /// The product in the Play Console: a one-time product.
    static let productID = "pro"
    private static let purchasedKey = "pro.purchased"
    private static let configKey = "pro.config"
    private static let adminKey = "pro.admin"
    nonisolated private static let originalBuildKey = "pro.originalBuild"

    /// The running build's versionCode, handed over by Main.kt.
    nonisolated(unsafe) static var currentBuild = 0

    private(set) var config: MonetizationConfig
    private(set) var purchased: Bool
    /// Listed in Firestore's `admins`: Pro without the purchase.
    private(set) var isAdmin: Bool
    let originalBuild: String?
    private(set) var pending = false
    private(set) var price = ""
    /// Play answered, but without the product (no Play, not in the console).
    private(set) var productUnavailable = false
    /// The outcome of the last purchase ("cancelled", "error 6" …), for the paywall.
    private(set) var lastFailure: String?

    private let store = PlayStorePurchase(productID: CarePro.productID)
    private var started = false
    private var seenResults = 0

    private init() {
        purchased = SettingsFile.flag(Self.purchasedKey, default: false)
        isAdmin = SettingsFile.flag(Self.adminKey, default: false)
        if let text = SettingsFile.text(Self.configKey), let data = text.data(using: .utf8),
           let cached = try? JSONDecoder().decode(MonetizationConfig.self, from: data) {
            config = cached
        } else {
            config = .free
        }
        originalBuild = SettingsFile.text(Self.originalBuildKey)
    }

    /// Writes down the build this installation counts as first installed,
    /// once. Called from onInit, after the settings are read and before
    /// the library seeds its starter materials – they tell an installation
    /// from before Pro.
    nonisolated static func recordOriginalBuild() {
        let found = CosmeticProAccess.originalBuild(recorded: SettingsFile.text(originalBuildKey),
                                                    hadDataBefore: SettingsFile.flag(CareLibrary.starterSeededKey, default: false),
                                                    currentBuild: currentBuild)
        if found.isNew { SettingsFile.set(found.build, forKey: originalBuildKey) }
    }

    private var resolution: CosmeticProResolution {
        CosmeticProAccess.resolve(config: config, purchased: purchased || isAdmin, originalBuild: originalBuild)
    }

    func isUnlocked(_ feature: CosmeticProFeature) -> Bool {
        resolution.unlocked(feature)
    }

    /// Whether the settings show the Pro section.
    var storeVisible: Bool { resolution.storeVisible }

    /// Whether Pro is open because the app was there before Pro.
    var isGrandfathered: Bool { resolution.isGrandfathered && !purchased && !isAdmin }

    /// At launch and whenever the app comes to the foreground: the switches
    /// and the purchases read again.
    func start() {
        if !started {
            started = true
            store.start()
        } else {
            store.refresh()
        }
        Task { await refreshConfig() }
        follow(seconds: 15)
    }

    /// The paywall opened: Play may have connected after the last resume,
    /// so its price and state are followed for a while again.
    func paywallOpened() {
        follow(seconds: 30)
    }

    /// Opens Play's purchase sheet.
    func purchase() {
        lastFailure = nil
        if !store.purchase() {
            lastFailure = String(localized: "Der Kauf ist im Moment nicht möglich. Bitte versuche es später noch einmal.", bundle: .module)
            return
        }
        follow(seconds: 300)
    }

    /// Restoring is reading the purchases again: Play keeps them with the
    /// Google account. A code redeemed in the Play Store arrives the same way.
    func restore() {
        lastFailure = nil
        store.start()
        follow(seconds: 20)
    }

    /// The billing module answers by its state; it is copied in here for a
    /// while after each step, so the views can observe it.
    private func follow(seconds: Int) {
        Task {
            for _ in 0..<(seconds * 2) {
                copyState()
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            copyState()
        }
    }

    private func copyState() {
        if store.state == "ready" && price != store.price { price = store.price }
        let unavailable = store.state == "unavailable"
        if productUnavailable != unavailable { productUnavailable = unavailable }
        if pending != store.pending { pending = store.pending }
        // A cached purchase changes only on Play's own word: no network at
        // launch must not take Pro away, but an answer without the purchase
        // (refunded, revoked) locks again.
        if store.purchased && !purchased {
            purchased = true
            SettingsFile.set(true, forKey: Self.purchasedKey)
        } else if store.purchasesChecked && !store.purchased && !store.pending && purchased {
            purchased = false
            SettingsFile.set(false, forKey: Self.purchasedKey)
            logger.info("Pro purchase no longer reported by Play; locked again")
        }
        if store.resultCount != seenResults {
            seenResults = store.resultCount
            switch store.lastResult {
            case "cancelled", "", "purchased", "owned":
                break
            case "pending":
                lastFailure = String(localized: "Die Zahlung ist noch nicht abgeschlossen. Pro wird freigeschaltet, sobald Google Play sie bestätigt.", bundle: .module)
            default:
                lastFailure = String(localized: "Der Kauf konnte nicht abgeschlossen werden.", bundle: .module)
                logger.error("Pro purchase: \(self.store.lastResult)")
            }
        }
    }

    /// The document `config/careplannerMonetizationAndroid`, read signed in
    /// anonymously (the rules let any signed-in app read `config/`).
    private func refreshConfig() async {
        #if os(Android)
        do {
            if Auth.auth().currentUser == nil {
                _ = try await Auth.auth().signInAnonymously()
            }
            let snapshot = try await Firestore.firestore().collection("config")
                .document(CosmeticProAccess.androidConfigDocumentID).getDocument()
            let fresh = snapshot.exists ? MonetizationConfig(firestoreData: snapshot.data() ?? [:]) : .free
            guard fresh != config else { return }
            config = fresh
            if let data = try? JSONEncoder().encode(fresh), let text = String(data: data, encoding: .utf8) {
                SettingsFile.set(text, forKey: Self.configKey)
            }
            logger.info("Pro config: required \(fresh.proRequired), visible \(fresh.storeVisible)")
        } catch {
            // Keep what was cached; offline is no reason to lock or unlock.
            logger.error("Pro config could not be read: \(error)")
        }
        await refreshAdmin()
        #endif
    }

    /// Whether this installation's Firebase user has a document under
    /// `admins/{uid}` (see `AdminAccess`): an administrator has Pro without
    /// the purchase. Read with the switches; a failed read keeps what was
    /// known, so offline neither grants nor takes away.
    private func refreshAdmin() async {
        #if os(Android)
        guard let uid = Auth.auth().currentUser?.uid else { return }
        do {
            let snapshot = try await Firestore.firestore().collection("admins").document(uid).getDocument()
            let fresh = snapshot.exists
            guard fresh != isAdmin else { return }
            isAdmin = fresh
            SettingsFile.set(fresh, forKey: Self.adminKey)
            logger.info("Administrator: \(fresh)")
        } catch {
            logger.error("Administrator status could not be read: \(error)")
        }
        #endif
    }
}
