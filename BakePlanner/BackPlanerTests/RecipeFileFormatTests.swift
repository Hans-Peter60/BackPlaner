//
//  RecipeFileFormatTests.swift
//  BackPlanerTests
//
//  The units the calculation logic sees once the app has started. The
//  recipe file format on its own is tested in the package
//  (RecipeFileFormatTests in BakePlannerCoreTests).
//

import BakePlannerCore
import Foundation
import Testing
@testable import BackPlaner

@Suite("The recipe file format")
struct RecipeFileFormatTests {

    @Test("Once the app has started, the logic sees the bundled units and the user's own")
    func unitSetsIncludeCustomUnits() {
        #expect(!GlobalVariables.bundledUnitSets.isEmpty)
        #expect(GlobalVariables.unitSets.count
                == GlobalVariables.bundledUnitSets.count + CustomUnitStore.shared.unitSets.count)
    }
}
