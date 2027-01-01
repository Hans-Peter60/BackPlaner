//
//  SavedRecipeCollectionFilterTests.swift
//  BakePlannerCoreTests
//
//  The filter behind a saved collection survives the JSON round trip; the
//  store that keeps the collections in the defaults is the app's and tested
//  there (SavedRecipeCollectionsTests).
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Saved collections: the filter as JSON")
struct SavedRecipeCollectionFilterTests {

    private var sampleFilter: RecipeFacetFilter {
        var filter = RecipeFacetFilter()
        filter.leavening = .sourdough
        filter.equipment = .dutchOven
        filter.lowWorkOnly = true
        return filter
    }

    @Test("The filter survives JSON, with every facet and the toggle")
    func filterRoundTrip() throws {
        var filter = sampleFilter
        filter.duration = .overnight
        filter.dayFlow = .eveningToMorning
        filter.grain = .wholeGrain
        filter.doughYield = .soft
        filter.history = .favourites
        filter.pantryOnly = true
        let data = try JSONEncoder().encode(filter)
        #expect(try JSONDecoder().decode(RecipeFacetFilter.self, from: data) == filter)
    }

    @Test("An unknown facet value or a missing key leaves the rest of the filter intact")
    func lenientDecoding() throws {
        let json = #"{"leavening":"sourdough","equipment":"woodFiredOven"}"#
        let filter = try JSONDecoder().decode(RecipeFacetFilter.self, from: Data(json.utf8))
        #expect(filter.leavening == .sourdough)
        #expect(filter.equipment == nil)
        #expect(!filter.lowWorkOnly)
    }
}
