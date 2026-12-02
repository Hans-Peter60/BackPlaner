//
//  CarePlannerApp.swift
//  CarePlanner
//
//  Natural cosmetics stirred at home, for one's own use: recipes of phases
//  and drops, worked out in grams, INCI names and shelf life by
//  BakePlannerCore's Cosmetic… types. The third app of the family beside
//  BakePlanner and CookPlanner, with data of its own (CarePlannerStorage);
//  see docs/careplanner/Idee-Kosmetik.md and Datenmodell.md. Its users see
//  it as CremePlanner (there is already an App Store app called
//  CarePlanner); bundle id, iCloud container, Firebase app, folders and
//  type names keep the working title CarePlanner.
//

import SwiftUI
import UIKit

/// Registers for CloudKit's silent pushes, so changes from the other
/// devices arrive without waiting for the next launch.
final class CareAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        application.registerForRemoteNotifications()
        return true
    }
}

@main
struct CarePlannerApp: App {
    @UIApplicationDelegateAdaptor(CareAppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var library: CareLibrary

    init() {
        // Before anything else, so the first import carries an App Check token.
        CareImportClient.configure()
        let library = CareLibrary.onDisk()
        #if DEBUG
        CareDemoData.seed(library)
        #endif
        _library = State(initialValue: library)
        CareLibrary.current = library
        CareSpotlightIndexer.shared.schedulePass()
        CareWidgetPublisher.publish(library)
        CareSync.shared.start(library: library)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(library)
                .tint(Theme.accentText)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await CareSync.shared.fetchNow() } }
        }
    }
}
