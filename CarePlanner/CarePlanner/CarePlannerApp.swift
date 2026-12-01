//
//  CarePlannerApp.swift
//  CarePlanner
//
//  Natural cosmetics stirred at home, for one's own use: recipes of phases
//  and drops, worked out in grams, INCI names and shelf life by
//  BakePlannerCore's Cosmetic… types. The third app of the family beside
//  BakePlanner and CookPlanner, with data of its own (CarePlannerStorage);
//  see docs/careplanner/Idee-Kosmetik.md and Datenmodell.md.
//

import SwiftUI

@main
struct CarePlannerApp: App {
    @State private var library: CareLibrary

    init() {
        // Before anything else, so the first import carries an App Check token.
        CareImportClient.configure()
        let library = CareLibrary.onDisk()
        #if DEBUG
        CareDemoData.seed(library)
        #endif
        _library = State(initialValue: library)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(library)
                .tint(Theme.accentText)
        }
    }
}
