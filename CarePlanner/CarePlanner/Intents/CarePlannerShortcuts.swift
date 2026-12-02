//
//  CarePlannerShortcuts.swift
//  CarePlanner
//
//  The phrases Siri answers to without any setup. Every phrase names the
//  app (`\(.applicationName)`), which is how Siri tells them from every
//  other app's; those with `\(\.$recipe)` expand to one phrase per recipe.
//  The phrases are a contract with whoever has learnt them: new ones may
//  be added, shipped ones should stay. Their translations live in
//  AppShortcuts.xcstrings.
//

import AppIntents

struct CarePlannerShortcuts: AppShortcutsProvider {

    static let shortcutTileColor: ShortcutTileColor = .teal

    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: ExpiringSoonIntent(),
            phrases: [
                "Was läuft in \(.applicationName) ab",
                "Was läuft bald ab in \(.applicationName)",
                "\(.applicationName) was läuft ab"
            ],
            shortTitle: "Was läuft bald ab",
            systemImageName: "hourglass"
        )
        AppShortcut(
            intent: MissingForRecipeIntent(),
            phrases: [
                "Was fehlt für \(\.$recipe) in \(.applicationName)",
                "Was fehlt in \(.applicationName)"
            ],
            shortTitle: "Was fehlt",
            systemImageName: "cart"
        )
        AppShortcut(
            intent: StartStirringIntent(),
            phrases: [
                "Rühre \(\.$recipe) mit \(.applicationName)",
                "\(\.$recipe) in \(.applicationName) anrühren",
                "Rührmodus in \(.applicationName)"
            ],
            shortTitle: "Rührmodus starten",
            systemImageName: "flask"
        )
    }
}
