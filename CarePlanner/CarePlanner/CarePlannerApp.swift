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
import UserNotifications

/// Registers for CloudKit's silent pushes, so changes from the other
/// devices arrive without waiting for the next launch, and shows the app's
/// own notifications while it is open: a stir-mode timer runs with the
/// screen on, and without this its end would make no sound.
final class CareAppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        application.registerForRemoteNotifications()
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification)
        async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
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
        CarePro.shared.start()
        #if DEBUG
        CareDemoData.resetIfRequested()
        #endif
        let library = CareLibrary.onDisk()
        #if DEBUG
        CareDemoData.seed(library)
        #endif
        _library = State(initialValue: library)
        CareLibrary.current = library
        CareSpotlightIndexer.shared.schedulePass()
        CareWidgetPublisher.publish(library)
        // Not without the database file: what came from iCloud would be kept
        // only in memory while the sync state on disk moved on past it.
        if library.storageWarning == nil { CareSync.shared.start(library: library) }
    }

    /// The tabs; in development builds `-CareScreen` opens a store picture.
    @ViewBuilder private var root: some View {
        #if DEBUG
        if let screen = CareDemoData.screen {
            CareDemoData.view(for: screen, library: library)
        } else {
            RootTabView()
        }
        #else
        RootTabView()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            root
                .environment(library)
                .tint(Theme.accentText)
                // Photos kept before the 200 KB limit, made small once.
                .task { await CarePhotoStore.fitStoredPhotosOnce() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await CareSync.shared.fetchNow() }
                CarePro.shared.refresh()
                CareReminders.shared.refillIfFull(library)
            }
        }
    }
}
