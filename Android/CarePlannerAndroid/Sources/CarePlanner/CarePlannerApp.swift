import Foundation
import SkipFuse
import SwiftUI

/// A logger for the CarePlanner module.
let logger: Logger = Logger(subsystem: "de.hpm64625.careplanner", category: "CarePlanner")

/// CremePlanner on Android: natural cosmetics stirred at home, for one's
/// own use – the iPhone app's recipes, batches and raw materials on the
/// same package (BakePlannerCore's Cosmetic… types) and the same SQLite
/// store (CarePlannerStorage). Shown as CremePlanner; the module, package
/// and ids keep the working title CarePlanner, as on the iPhone. See
/// docs/careplanner/Android-CremePlanner.md.
/* SKIP @bridge */public struct CarePlannerRootView : View {
    /* SKIP @bridge */public init() {
    }

    public var body: some View {
        ContentView()
    }
}

/// Global application delegate functions, called from Main.kt.
/* SKIP @bridge */public final class CarePlannerAppDelegate : Sendable {
    /* SKIP @bridge */public static let shared = CarePlannerAppDelegate()

    private init() {
    }

    /* SKIP @bridge */public func onInit() {
        // Before any view reads a setting.
        SettingsFile.restore()
        // Pro's grandfathering: which build this installation counts as
        // first installed, written down before the library seeds anything.
        CarePro.recordOriginalBuild()
        // Firebase for the recipe analysis; App Check follows in Main.kt.
        CareImportClient.configure()
    }

    /* SKIP @bridge */public func onLaunch() {
    }

    /// Another app opened a .cremeplanner file with CremePlanner (Main.kt
    /// hands the address over); the recipe list reads it.
    /* SKIP @bridge */public func onOpenFile(_ urlString: String) {
        Task { @MainActor in OpenedFile.shared.receive(urlString: urlString) }
    }

    /// The activity was started with the extra CareDemoData (Main.kt):
    /// the examples are added once the library has loaded.
    /* SKIP @bridge */public func onDemoDataRequested() {
        CareDemoData.isRequested = true
    }

    /// The running build's versionCode, from Main.kt before onInit.
    /* SKIP @bridge */public func onBuild(_ versionCode: Int) {
        CarePro.currentBuild = versionCode
    }

    /* SKIP @bridge */public func onResume() {
        // Pro's switches and purchases, at launch and on every return.
        Task { @MainActor in CarePro.shared.start() }
    }

    /* SKIP @bridge */public func onPause() {
    }

    /* SKIP @bridge */public func onStop() {
    }

    /* SKIP @bridge */public func onDestroy() {
    }

    /* SKIP @bridge */public func onLowMemory() {
    }
}
