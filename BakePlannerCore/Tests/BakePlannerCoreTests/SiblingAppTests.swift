//
//  SiblingAppTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("Each app points to the other two, unless they are installed")
struct SiblingAppTests {

    @Test("An app suggests the two others and never itself")
    func others() {
        #expect(SiblingApp.bakePlanner.suggestions { _ in false } == [.cookPlanner, .cremePlanner])
        #expect(SiblingApp.cookPlanner.suggestions { _ in false } == [.bakePlanner, .cremePlanner])
        #expect(SiblingApp.cremePlanner.suggestions { _ in false } == [.bakePlanner, .cookPlanner])
    }

    @Test("An installed app is left out; with both installed nothing is suggested")
    func installed() {
        #expect(SiblingApp.bakePlanner.suggestions { $0 == .cookPlanner } == [.cremePlanner])
        #expect(SiblingApp.cremePlanner.suggestions { _ in true }.isEmpty)
    }

    @Test("Every entry opens the app's page on the website, in the language asked for")
    func pages() {
        #expect(SiblingApp.bakePlanner.page(for: "fr").absoluteString == HelpLinks.site + "index.html#fr")
        #expect(SiblingApp.cookPlanner.page(for: "de").absoluteString == HelpLinks.site + "cookplanner.html#de")
        #expect(SiblingApp.cremePlanner.page(for: "en").absoluteString == HelpLinks.site + "cremeplanner.html#en")
    }

    @Test("Schemes and packages are the ones the apps register")
    func identifiers() {
        #expect(SiblingApp.allCases.map(\.urlScheme) == ["bakeplanner", "cookplanner", "cremeplanner"])
        #expect(SiblingApp.allCases.map(\.androidPackage) == ["de.hpm64625.bakeplanner", "de.hpm64625.cookplanner", "de.hpm64625.careplanner"])
    }
}
