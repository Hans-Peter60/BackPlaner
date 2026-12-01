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

    var body: some View {
        @Bindable var library = library
        TabView {
            Tab("Rezepte", systemImage: "flask") {
                RecipeListView()
            }
            Tab("Chargen", systemImage: "calendar.badge.clock") {
                BatchListView()
            }
            Tab("Rohstoffe", systemImage: "drop") {
                MaterialListView()
            }
        }
        .alert("CarePlanner", isPresented: Binding(get: { library.lastError != nil },
                                                  set: { if !$0 { library.lastError = nil } })) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(library.lastError ?? "")
        }
    }
}
