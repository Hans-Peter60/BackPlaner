//
//  SeasonalProduceTests.swift
//  BakePlannerCoreTests
//

import Foundation
import Testing
@testable import BakePlannerCore

@Suite("CookPlanner: the seasonal produce table")
struct SeasonalProduceTests {

    @Test("Asparagus in May, not in November; pumpkin in October; kale in January")
    func months() {
        #expect(SeasonalProduce.isInSeason("Weißer Spargel", month: 5) == true)
        #expect(SeasonalProduce.isInSeason("Grüner Spargel", month: 11) == false)
        #expect(SeasonalProduce.isInSeason("Hokkaido-Kürbis", month: 10) == true)
        #expect(SeasonalProduce.isInSeason("Grünkohl", month: 1) == true)
        #expect(SeasonalProduce.isInSeason("Erdbeeren", month: 12) == false)
    }

    @Test("English and French names find the same entries")
    func languages() {
        #expect(SeasonalProduce.entry(for: "Asparagus")?.key == "Spargel")
        #expect(SeasonalProduce.entry(for: "Asperges vertes")?.key == "Spargel")
        #expect(SeasonalProduce.entry(for: "Brussels sprouts")?.key == "Rosenkohl")
        #expect(SeasonalProduce.entry(for: "Épinards frais")?.key == "Spinat")
        #expect(SeasonalProduce.entry(for: "Courgettes")?.key == "Zucchini")
    }

    @Test("Specific names win over the general ones")
    func specificFirst() {
        #expect(SeasonalProduce.entry(for: "Bärlauch")?.key == "Bärlauch")
        #expect(SeasonalProduce.entry(for: "Lauchzwiebeln")?.key == "Frühlingszwiebel")
        #expect(SeasonalProduce.entry(for: "Kirschtomaten")?.key == "Tomate")
        #expect(SeasonalProduce.entry(for: "Pommes de terre")?.key == "Kartoffel")
        #expect(SeasonalProduce.entry(for: "Süßkartoffel")?.key == "Süßkartoffel")
    }

    @Test("Spices, preserves and staples say nothing about the season")
    func neutral() {
        #expect(SeasonalProduce.isInSeason("Paprikapulver", month: 1) == nil)
        #expect(SeasonalProduce.isInSeason("Tomatenmark", month: 1) == nil)
        #expect(SeasonalProduce.isInSeason("Kürbiskerne", month: 1) == nil)
        #expect(SeasonalProduce.isInSeason("Schnittlauch", month: 1) == nil)
        #expect(SeasonalProduce.isInSeason("Apfelessig", month: 6) == nil)
        #expect(SeasonalProduce.isInSeason("Zwiebel", month: 6) == nil)
        #expect(SeasonalProduce.isInSeason("Kleine Kartoffeln", month: 6) == nil)
        #expect(SeasonalProduce.isInSeason("Zitrone", month: 6) == nil)
    }

    @Test("A dish is seasonal with produce in season and none out of it")
    func verdict() {
        let haehnchen = KitchenSampleDishes.haehnchen.ingredients
        #expect(SeasonalProduce.isSeasonal(haehnchen, month: 8))
        #expect(!SeasonalProduce.isSeasonal(haehnchen, month: 12))
        #expect(SeasonalProduce.verdict(["Zwiebel", "Kartoffeln", "Salz"], month: 6) == .neutral)
        #expect(SeasonalProduce.verdict(["Rosenkohl", "Kartoffeln"], month: 11) == .seasonal)
        #expect(SeasonalProduce.verdict(["Rosenkohl", "Tomate"], month: 11) == .outOfSeason)
    }

    @Test("Every entry has sensible months")
    func table() {
        for entry in SeasonalProduce.entries {
            #expect(entry.months.allSatisfy { (1...12).contains($0) }, "\(entry.key)")
        }
        #expect(Set(SeasonalProduce.entries.map(\.key)).count == SeasonalProduce.entries.count)
    }
}
