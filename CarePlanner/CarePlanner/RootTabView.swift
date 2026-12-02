//
//  RootTabView.swift
//  CarePlanner
//
//  The app's places as a tab bar: the recipes, what was stirred from them
//  (batches, with the stock of intermediates), and the raw materials.
//

import SwiftUI

struct RootTabView: View {

    @Environment(CareLibrary.self) private var library
    @State private var sync = CareSync.shared
    @State private var requests = CareRequests.shared

    var body: some View {
        @Bindable var library = library
        TabView(selection: $requests.tab) {
            Tab("Rezepte", systemImage: "flask", value: CareTab.recipes) {
                RecipeListView()
            }
            Tab("Chargen", systemImage: "calendar.badge.clock", value: CareTab.batches) {
                BatchListView()
            }
            Tab("Rohstoffe", systemImage: "drop", value: CareTab.materials) {
                MaterialListView()
            }
        }
        // Another Apple ID on the device: what is here may be someone else's.
        .alert("Anderes iCloud-Konto", isPresented: Binding(get: { sync.accountSwitchPending },
                                                           set: { if !$0 { sync.resolveAccountSwitch(uploadLocalData: false) } })) {
            Button("In das Konto übertragen") { sync.resolveAccountSwitch(uploadLocalData: true) }
            Button("Nur hier behalten", role: .cancel) { sync.resolveAccountSwitch(uploadLocalData: false) }
        } message: {
            Text("Auf diesem Gerät ist jetzt ein anderes iCloud-Konto angemeldet. Sollen die Rezepte, Rohstoffe und Chargen, die hier gespeichert sind, in dieses Konto übertragen werden? Was dort schon liegt, kommt in jedem Fall herunter.")
        }
        .alert("CremePlanner", isPresented: Binding(get: { library.lastError != nil },
                                                  set: { if !$0 { library.lastError = nil } })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(library.lastError ?? "")
        }
    }
}
