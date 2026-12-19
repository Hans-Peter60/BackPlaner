//
//  CookPro.swift
//  CookPlanner
//
//  CookPlanner Pro: one non-consumable purchase, bought once. Three parts,
//  as in BakePlanner:
//
//  - `CookProStore` talks to StoreKit: loads the product, buys and
//    restores it, follows the transactions the App Store delivers on its
//    own (a purchase on the iPad, a refund).
//  - `CookProConfigStore` reads the switches from the Firestore document
//    `config/cookplannerMonetization` (proRequired, storeVisible,
//    freeImportsPerMonth) through Firestore's REST interface — the app has
//    no Firestore SDK, and one document a launch does not need one.
//  - `CookPro` answers "may this feature be used?" from both, through the
//    package's `KitchenProAccess`. Every Pro call site asks here.
//
//  Fail open: without a loaded configuration nothing is locked, so the app
//  works offline on first launch and stays fully usable until the purchase
//  exists in App Store Connect and the switch is turned on.
//

import BakePlannerCore
import FirebaseAppCheck
import FirebaseAuth
import FirebaseCore
import Foundation
import Observation
import StoreKit
import SwiftUI
import os

@Observable
@MainActor
final class CookPro {

    static let shared = CookPro(configStore: .shared, store: .shared)

    private let configStore: CookProConfigStore
    private let store: CookProStore

    init(configStore: CookProConfigStore, store: CookProStore) {
        self.configStore = configStore
        self.store = store
    }

    var config: MonetizationConfig { configStore.config }
    /// Whether Pro is open on this installation: bought, or its user is
    /// an administrator (who has Pro without the purchase).
    var hasPurchased: Bool { store.hasPurchased || AdminStatus.shared.isAdmin }

    /// Whether `feature` may be used right now.
    func isUnlocked(_ feature: KitchenProFeature) -> Bool {
        KitchenProAccess.unlocked(feature, config: config, purchased: hasPurchased)
    }

    /// Whether the settings show the Pro section.
    var storeVisible: Bool {
        KitchenProAccess.storeVisible(config: config, purchased: hasPurchased)
    }

    /// What a cloud analysis sends so the Functions can verify Pro for
    /// themselves: the App Store's signed purchase. Empty without one.
    var proClaim: [String: String] {
        guard store.hasPurchased, let jws = store.purchaseJWS else { return [:] }
        return ["proTransaction": jws]
    }

    /// Starts the configuration and the store. Called once at launch.
    func start() {
        configStore.start()
        store.start()
        AdminStatus.shared.start()
    }
}

// MARK: - StoreKit

@Observable
@MainActor
final class CookProStore {

    static let shared = CookProStore()

    /// The product as configured in App Store Connect (and in
    /// CookPlanner/CookPlanner.storekit for runs from Xcode).
    static let productID = "de.hpm64625.CookPlanner.pro"

    private static let purchasedCacheKey = "pro.purchased"
    private static let log = Logger(subsystem: "de.hpm64625.CookPlanner", category: "pro")

    /// The product with its localized price; nil until loaded, or when the
    /// App Store could not be reached.
    private(set) var product: Product?

    /// Whether a verified, unrevoked purchase exists. Starts from the
    /// cached answer of the last run, so the app does not flicker through
    /// a locked state while StoreKit is still answering.
    private(set) var hasPurchased: Bool

    /// The purchase as the App Store signed it (JWS), for the Functions.
    private(set) var purchaseJWS: String?

    private(set) var isPurchasing = false

    /// Whether loading the product failed, so the paywall can say so.
    private(set) var productUnavailable = false

    private var updatesTask: Task<Void, Never>?

    init() {
        #if DEBUG
        // -CookProPurchased 1|0: pretend the purchase exists or not.
        if let override = UserDefaults.standard.object(forKey: "CookProPurchased") as? String {
            hasPurchased = override == "1"
            debugOverride = true
            return
        }
        #endif
        hasPurchased = UserDefaults.standard.bool(forKey: Self.purchasedCacheKey)
    }

    #if DEBUG
    private var debugOverride = false
    #endif

    /// The price the purchase sheet shows instead of the App Store's:
    /// `-CookProDisplayPrice "4,99 €"` in development builds, for the review
    /// screenshot of the purchase — a simulator either cannot load the
    /// product or loads it in its own storefront's currency.
    var debugDisplayPrice: String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: "CookProDisplayPrice")
        #else
        return nil
        #endif
    }

    /// Starts following the App Store; harmless to call again.
    func start() {
        #if DEBUG
        if debugOverride { return }
        #endif
        guard updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self.refreshPurchases()
            }
        }
        Task {
            await loadProduct()
            await refreshPurchases()
        }
    }

    func loadProduct() async {
        do {
            product = try await Product.products(for: [Self.productID]).first
            productUnavailable = product == nil
        } catch {
            productUnavailable = true
            Self.log.error("Pro product could not be loaded: \(error.localizedDescription)")
        }
    }

    /// Re-reads the current entitlements. A refunded purchase disappears
    /// from them, and Pro ends with it.
    func refreshPurchases() async {
        var purchased = false
        var jws: String?
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.productID,
               transaction.revocationDate == nil {
                purchased = true
                jws = result.jwsRepresentation
            }
        }
        purchaseJWS = jws
        setPurchased(purchased)
    }

    /// Buys Pro. True when the purchase went through, false when cancelled
    /// or pending (Ask to Buy); throws when the App Store refused it.
    func purchase() async throws -> Bool {
        guard let product else { throw CookProError.productUnavailable }
        isPurchasing = true
        defer { isPurchasing = false }

        switch try await product.purchase() {
        case .success(let verification):
            guard case .verified(let transaction) = verification else {
                throw CookProError.unverified
            }
            await transaction.finish()
            purchaseJWS = verification.jwsRepresentation
            setPurchased(true)
            return true
        case .pending, .userCancelled:
            return false
        @unknown default:
            return false
        }
    }

    /// Takes the transaction of a redeemed offer code. Codes are how a cook
    /// gets Pro for free: Hans-Peter creates them in App Store Connect
    /// (In-App Purchases → CookPlanner Pro → Offer Codes, "free") and hands
    /// them out; a redeemed code is a purchase like any other, signed by
    /// the App Store, so the Functions accept it too.
    ///
    /// The redemption sheet of iOS 26 reports only success; the transaction
    /// itself arrives through `Transaction.updates`, which `start()` follows,
    /// so the entitlements are read again here.
    func redeemed(_ result: Result<Void, any Error>) async throws {
        try result.get()
        await refreshPurchases()
    }

    /// "Käufe wiederherstellen", which every store has to offer.
    func restore() async throws {
        try await AppStore.sync()
        await refreshPurchases()
    }

    private func setPurchased(_ purchased: Bool) {
        guard purchased != hasPurchased else { return }
        hasPurchased = purchased
        UserDefaults.standard.set(purchased, forKey: Self.purchasedCacheKey)
        Self.log.info("Pro purchased: \(purchased)")
    }
}

enum CookProError: LocalizedError {
    case productUnavailable
    case unverified

    var errorDescription: String? {
        switch self {
        case .productUnavailable:
            return String(localized: "Der Kauf ist im Moment nicht möglich. Bitte versuche es später noch einmal.")
        case .unverified:
            return String(localized: "Der Kauf konnte nicht bestätigt werden.")
        }
    }
}

// MARK: - Remote switches

@Observable
@MainActor
final class CookProConfigStore {

    static let shared = CookProConfigStore()

    private static let cacheKey = "pro.config"
    private static let log = Logger(subsystem: "de.hpm64625.CookPlanner", category: "pro")

    /// The switches in force: the last ones read, cached across launches,
    /// free until a first answer arrives.
    private(set) var config: MonetizationConfig

    private var started = false
    /// Set by the debug launch arguments: Firestore must not overwrite them.
    private var fixed = false

    init() {
        #if DEBUG
        // -CookProRequired 1 [-CookProStoreVisible 1]: the switches without
        // Firestore, for trying the locks and the paywall.
        if UserDefaults.standard.string(forKey: "CookProRequired") != nil
            || UserDefaults.standard.string(forKey: "CookProStoreVisible") != nil {
            config = MonetizationConfig(proRequired: UserDefaults.standard.string(forKey: "CookProRequired") == "1",
                                        storeVisible: UserDefaults.standard.string(forKey: "CookProStoreVisible") == "1")
            fixed = true
            return
        }
        #endif
        if let data = UserDefaults.standard.data(forKey: Self.cacheKey),
           let cached = try? JSONDecoder().decode(MonetizationConfig.self, from: data) {
            config = cached
        } else {
            config = .free
        }
    }

    /// Reads the document once at launch and again whenever the app comes
    /// back after a while; harmless to call repeatedly.
    func start() {
        guard !started else { return }
        started = true
        Task { await refresh() }
    }

    func refresh() async {
        guard !fixed else { return }
        do {
            let fresh = try await Self.fetch()
            guard fresh != config else { return }
            config = fresh
            if let data = try? JSONEncoder().encode(fresh) {
                UserDefaults.standard.set(data, forKey: Self.cacheKey)
            }
            Self.log.info("Pro config: required \(fresh.proRequired), visible \(fresh.storeVisible)")
        } catch {
            // Keep what was cached; offline is no reason to lock or unlock.
            Self.log.error("Pro config could not be read: \(error.localizedDescription)")
        }
    }

    /// GET of the document through Firestore's REST interface, signed in
    /// anonymously (the rules let any signed-in app read `config/`) and
    /// with the App Check token. A missing document means the free default.
    private static func fetch() async throws -> MonetizationConfig {
        if Auth.auth().currentUser == nil {
            try await Auth.auth().signInAnonymously()
        }
        guard let user = Auth.auth().currentUser else { return .free }
        let idToken = try await user.getIDToken()
        let projectID = FirebaseApp.app()?.options.projectID ?? "back-planer"
        let url = URL(string: "https://firestore.googleapis.com/v1/projects/\(projectID)/databases/(default)/documents/\(KitchenProAccess.configDocument)")!
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        request.setValue("Bearer \(idToken)", forHTTPHeaderField: "Authorization")
        if let appCheck = try? await AppCheck.appCheck().token(forcingRefresh: false) {
            request.setValue(appCheck.token, forHTTPHeaderField: "X-Firebase-AppCheck")
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 404 { return .free }
        guard status == 200 else { throw URLError(.badServerResponse) }
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let fields = object?["fields"] as? [String: Any] ?? [:]
        return MonetizationConfig(firestoreRESTFields: fields)
    }
}

/// This installation's Firebase user ID, to send to the developer: listed
/// in Firestore's `admins`, it lifts the import limits for an
/// administrator (each app and installation signs in on its own, so each
/// has its own ID). Shared as text; shown shortened.
struct SupportIDRow: View {
    @State private var uid: String?
    /// The sign-in did not succeed (offline, say); a tap tries again.
    @State private var failed = false

    var body: some View {
        Group {
            if let uid {
                ShareLink(item: uid) {
                    LabeledContent {
                        Text(verbatim: String(uid.prefix(8)) + "…")
                    } label: {
                        Label("Benutzerkennung teilen", systemImage: "person.text.rectangle")
                    }
                }
            } else if failed {
                Button {
                    failed = false
                    Task { await load() }
                } label: {
                    LabeledContent {
                        Text("Nicht verfügbar")
                    } label: {
                        Label("Benutzerkennung teilen", systemImage: "person.text.rectangle")
                    }
                }
            } else {
                LabeledContent {
                    ProgressView()
                } label: {
                    Label("Benutzerkennung teilen", systemImage: "person.text.rectangle")
                }
            }
        }
        .task { await load() }
    }

    /// The app signs in anonymously at launch for its switches; when that
    /// has not happened (yet), the row signs in itself, so the row is
    /// always there and has an ID to send.
    private func load() async {
        if Auth.auth().currentUser == nil {
            _ = try? await Auth.auth().signInAnonymously()
        }
        uid = Auth.auth().currentUser?.uid
        failed = uid == nil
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
        Task { await refresh() }
    }

    /// GET of the user's own `admins` document through Firestore's REST
    /// interface, signed in anonymously if need be and with the App Check
    /// token, as the Pro configuration is read.
    func refresh() async {
        do {
            if Auth.auth().currentUser == nil {
                try await Auth.auth().signInAnonymously()
            }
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
