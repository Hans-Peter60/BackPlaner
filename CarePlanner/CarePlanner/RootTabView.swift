//
//  RootTabView.swift
//  CarePlanner
//
//  The app's places as a tab bar: the recipes, and the raw materials they
//  are made of. Batches and the pantry follow (docs/careplanner/Datenmodell.md).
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
