import Foundation
import SkipFuse
import SwiftUI

/// A logger for the CookPlanner module.
let logger: Logger = Logger(subsystem: "de.hpm64625.cookplanner", category: "CookPlanner")

/// The shared top-level view for the app, loaded from the platform-specific App delegates below.
///
/// The default implementation merely loads the `ContentView` for the app and logs a message.
/* SKIP @bridge */public struct CookPlannerRootView : View {
    /* SKIP @bridge */public init() {
    }

    public var body: some View {
        ContentView()
            .task {
                logger.info("Skip app logs are viewable in the Xcode console for iOS; Android logs can be viewed in Studio or using adb logcat")
            }
    }
}

/// Global application delegate functions.
///
/// These functions can update a shared observable object to communicate app state changes to interested views.
/* SKIP @bridge */public final class CookPlannerAppDelegate : Sendable {
    /* SKIP @bridge */public static let shared = CookPlannerAppDelegate()

    private init() {
    }

    /* SKIP @bridge */public func onInit() {
        // Before any view reads a setting.
        SettingsFile.restore()
        // Firebase for the recipe analysis; App Check follows in Main.kt.
        DishImportClient.configure()
    }

    /* SKIP @bridge */public func onLaunch() {
        logger.debug("onLaunch")
    }

    /* SKIP @bridge */public func onResume() {
        logger.debug("onResume")
        // Pro's switches and purchases, at launch and on every return.
        Task { @MainActor in CookPro.shared.start() }
    }

    /* SKIP @bridge */public func onPause() {
        logger.debug("onPause")
    }

    /* SKIP @bridge */public func onStop() {
        logger.debug("onStop")
    }

    /* SKIP @bridge */public func onDestroy() {
        logger.debug("onDestroy")
    }

    /* SKIP @bridge */public func onLowMemory() {
        logger.debug("onLowMemory")
    }
}
