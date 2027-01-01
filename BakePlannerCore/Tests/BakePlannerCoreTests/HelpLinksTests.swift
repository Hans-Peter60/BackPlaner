//
//  HelpLinksTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("The website's pages in the app's language")
struct HelpLinksTests {

    @Test("German and French keep their language, everything else gets English")
    func languageCodes() {
        #expect(HelpLinks.languageCode(for: Locale(identifier: "de_DE")) == "de")
        #expect(HelpLinks.languageCode(for: Locale(identifier: "fr_CH")) == "fr")
        #expect(HelpLinks.languageCode(for: Locale(identifier: "en_GB")) == "en")
        #expect(HelpLinks.languageCode(for: Locale(identifier: "es_ES")) == "en")
    }

    @Test("The pages sit on the site, with the language in the address")
    func addresses() {
        #expect(HelpLinks.manual.absoluteString.hasPrefix(HelpLinks.site + "manual-"))
        #expect(HelpLinks.privacy.absoluteString.hasPrefix(HelpLinks.site + "privacy.html#"))
        #expect(HelpLinks.imprint.absoluteString.hasPrefix(HelpLinks.site + "impressum.html#"))
        #expect(HelpLinks.support.absoluteString.hasPrefix(HelpLinks.site + "index.html#"))
    }

    @Test("BakePlanner's Android app opens its own manual, in each language")
    func androidManual() {
        #expect(HelpLinks.androidManual(for: "de").absoluteString == HelpLinks.site + "android-manual-de.html")
        #expect(HelpLinks.androidManual(for: "en").absoluteString == HelpLinks.site + "android-manual-en.html")
        #expect(HelpLinks.androidManual(for: "fr").absoluteString == HelpLinks.site + "android-manual-fr.html")
    }

    @Test("CookPlanner has its own help page, privacy policy and Android manual")
    func cookPlanner() {
        #expect(HelpLinks.cookPlannerSupport(for: "fr").absoluteString == HelpLinks.site + "cookplanner.html#fr")
        #expect(HelpLinks.cookPlannerPrivacy(for: "de").absoluteString == HelpLinks.site + "cookplanner-privacy.html#de")
        #expect(HelpLinks.cookPlannerManual(for: "de").absoluteString == HelpLinks.site + "cookplanner-manual-de.html")
        #expect(HelpLinks.cookPlannerAndroidManual(for: "en").absoluteString == HelpLinks.site + "cookplanner-android-manual-en.html")
        #expect(HelpLinks.cremePlannerAndroidManual(for: "fr").absoluteString == HelpLinks.site + "cremeplanner-android-manual-fr.html")
    }

    @Test("CremePlanner has its own help page, privacy policy and manual")
    func cremePlanner() {
        #expect(HelpLinks.cremePlannerSupport(for: "fr").absoluteString == HelpLinks.site + "cremeplanner.html#fr")
        #expect(HelpLinks.cremePlannerPrivacy(for: "de").absoluteString == HelpLinks.site + "cremeplanner-privacy.html#de")
        #expect(HelpLinks.cremePlannerManual(for: "en").absoluteString == HelpLinks.site + "cremeplanner-manual-en.html")
    }

    @Test("The other apps point at CookPlanner in the stores")
    func cookPlannerStores() {
        #expect(HelpLinks.cookPlannerAppStore.absoluteString == "https://apps.apple.com/app/id6837355964")
        #expect(HelpLinks.cookPlannerGooglePlay.absoluteString.hasSuffix("id=de.hpm64625.cookplanner"))
    }

    @Test("A shared text ends with the web page, which leads to both stores")
    func shareFooter() {
        #expect(HelpLinks.cookPlannerShareFooter("Geplant mit CookPlanner", languageCode: "de")
                == "Geplant mit CookPlanner: " + HelpLinks.site + "cookplanner.html#de")
    }
}
