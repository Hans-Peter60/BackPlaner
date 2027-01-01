//
//  KitchenSampleDishes.swift
//  BakePlannerCore
//
//  Three everyday dishes of our own, each of several components, broken
//  into the steps a cook actually does, with estimated hands-on and
//  unattended minutes and how long each result keeps. One fits the
//  35-minute budget comfortably, one only just, one needs more time
//  because of its potatoes, so the plan's verdict shows all three cases.
//  A soup and a dessert complete the five-course menu built from all of
//  them (KitchenSampleMenu).
//  No step heats the oven: the plan adds one per temperature (KitchenPreheat).
//  The CookPlanner apps show these dishes as examples; the scheduler's own
//  tests use the dishes in KitchenTestDishes.
//

import Foundation

public enum KitchenSampleDishes {

    /// The time budget a dish is planned against unless the cook sets
    /// another one.
    public static let budget = 35

    public static let all: [KitchenDish] = [spaghetti, haehnchen, lachs, kuerbissuppe, apfelspalten]

    /// Spaghetti mit Tomatensauce, Parmesan und grünem Salat.
    public static let spaghetti = KitchenDish(
        id: "sample-spaghetti",
        name: "Spaghetti mit Tomatensauce, Parmesan und grünem Salat",
        source: .sample,
        tasks: [
            KitchenTask(id: "n1", name: "Nudelwasser aufsetzen und zum Kochen bringen", component: "Spaghetti", hands: 1, unattended: 9, station: .burner, ingredientIDs: ["s-salz1"]),
            KitchenTask(id: "n2", name: "Spaghetti bissfest kochen", component: "Spaghetti", hands: 1, unattended: 9, station: .burner, after: ["n1"], maxWait: 2, window: 8...10, ingredientIDs: ["s-nudeln"]),
            KitchenTask(id: "n3", name: "Abgießen, eine Tasse Kochwasser auffangen", component: "Spaghetti", hands: 1, after: ["n2"], maxWait: 2),

            KitchenTask(id: "t1", name: "Zwiebel und Knoblauch fein würfeln", component: "Tomatensauce", hands: 3, ingredientIDs: ["s-zwiebel", "s-knob"]),
            KitchenTask(id: "t2", name: "Zwiebel und Knoblauch in Olivenöl glasig dünsten", component: "Tomatensauce", hands: 2, unattended: 2, station: .burner, after: ["t1"], ingredientIDs: ["s-oel1"]),
            KitchenTask(id: "t3", name: "Tomaten zugeben, würzen und einköcheln lassen", component: "Tomatensauce", hands: 1, unattended: 12, station: .burner, after: ["t2"], maxWait: 10, window: 10...15, ingredientIDs: ["s-tomaten", "s-oregano", "s-zucker", "s-salz2", "s-pfeffer"]),
            KitchenTask(id: "t4", name: "Spaghetti in der Sauce schwenken, Basilikum zupfen", component: "Tomatensauce", hands: 2, station: .burner, after: ["t3", "n3"], maxWait: 1, ingredientIDs: ["s-basilikum"]),

            KitchenTask(id: "g1", name: "Salat waschen, trocken schleudern und zupfen", component: "Salat", hands: 4, ingredientIDs: ["s-salat"]),
            KitchenTask(id: "g2", name: "Vinaigrette anrühren", component: "Salat", hands: 2, ingredientIDs: ["s-essig", "s-senf", "s-oel2", "s-salz3"]),
            KitchenTask(id: "g3", name: "Salat mit der Vinaigrette anmachen", component: "Salat", hands: 1, after: ["g1", "g2"], maxWait: 5),

            KitchenTask(id: "p1", name: "Parmesan reiben", component: "Parmesan", hands: 2, ingredientIDs: ["s-parmesan"]),

            KitchenTask(id: "x1", name: "Anrichten", component: "Anrichten", hands: 2, after: ["t4", "g3", "p1"])
        ], ingredients: [
            KitchenIngredient(id: "s-nudeln", name: "Spaghetti", amount: 250, unit: "g", component: "Spaghetti"),
            KitchenIngredient(id: "s-salz1", name: "Salz", amount: 1, unit: "EL", component: "Spaghetti", note: "fürs Nudelwasser"),
            KitchenIngredient(id: "s-zwiebel", name: "Zwiebel", amount: 1, component: "Tomatensauce"),
            KitchenIngredient(id: "s-knob", name: "Knoblauchzehe", amount: 2, component: "Tomatensauce"),
            KitchenIngredient(id: "s-oel1", name: "Olivenöl", amount: 2, unit: "EL", component: "Tomatensauce"),
            KitchenIngredient(id: "s-tomaten", name: "Stückige Tomaten", amount: 400, unit: "g", component: "Tomatensauce", note: "aus der Dose"),
            KitchenIngredient(id: "s-oregano", name: "Oregano", amount: 1, unit: "TL", component: "Tomatensauce", note: "getrocknet"),
            KitchenIngredient(id: "s-zucker", name: "Zucker", amount: 1, unit: "Prise", component: "Tomatensauce"),
            KitchenIngredient(id: "s-salz2", name: "Salz", component: "Tomatensauce"),
            KitchenIngredient(id: "s-pfeffer", name: "Schwarzer Pfeffer", component: "Tomatensauce"),
            KitchenIngredient(id: "s-basilikum", name: "Basilikum", amount: 1, unit: "Bund", component: "Tomatensauce"),
            KitchenIngredient(id: "s-salat", name: "Kopfsalat", amount: 1, component: "Salat"),
            KitchenIngredient(id: "s-essig", name: "Weißweinessig", amount: 1, unit: "EL", component: "Salat"),
            KitchenIngredient(id: "s-senf", name: "Senf", amount: 1, unit: "TL", component: "Salat"),
            KitchenIngredient(id: "s-oel2", name: "Olivenöl", amount: 3, unit: "EL", component: "Salat"),
            KitchenIngredient(id: "s-salz3", name: "Salz", component: "Salat"),
            KitchenIngredient(id: "s-parmesan", name: "Parmesan", amount: 40, unit: "g", component: "Parmesan")
        ])

    /// Hähnchenbrust mit Ofengemüse und Joghurt-Kräuter-Dip.
    public static let haehnchen = KitchenDish(
        id: "sample-haehnchen",
        name: "Hähnchenbrust mit Ofengemüse und Joghurt-Kräuter-Dip",
        source: .sample,
        tasks: [
            KitchenTask(id: "o1", name: "Paprika, Zucchini und rote Zwiebel schneiden, mit Öl und Gewürzen mischen", component: "Ofengemüse", hands: 6, ingredientIDs: ["h-paprika", "h-zucchini", "h-zwiebel", "h-oel1", "h-rosmarin", "h-salz1"]),
            KitchenTask(id: "o2", name: "Gemüse im Ofen rösten", component: "Ofengemüse", hands: 1, unattended: 20, station: .oven, after: ["o1"], window: 18...22, ovenTemperature: 220),

            KitchenTask(id: "h1", name: "Hähnchen trocken tupfen und würzen", component: "Hähnchenbrust", hands: 2, ingredientIDs: ["h-huhn", "h-paprikapulver", "h-salz2", "h-pfeffer"]),
            KitchenTask(id: "h2", name: "Hähnchen auf der ersten Seite braten", component: "Hähnchenbrust", hands: 1, unattended: 5, station: .burner, after: ["h1"], maxWait: 0, ingredientIDs: ["h-oel2"]),
            KitchenTask(id: "h3", name: "Wenden und bei mittlerer Hitze fertig braten", component: "Hähnchenbrust", hands: 1, unattended: 6, station: .burner, after: ["h2"], maxWait: 0),
            KitchenTask(id: "h4", name: "Hähnchen ruhen lassen", component: "Hähnchenbrust", hands: 0, unattended: 4, after: ["h3"], maxWait: 3),
            KitchenTask(id: "h5", name: "Hähnchen in Scheiben schneiden", component: "Hähnchenbrust", hands: 2, after: ["h4"], maxWait: 3),

            KitchenTask(id: "d1", name: "Kräuter hacken, Knoblauch reiben", component: "Dip", hands: 3, ingredientIDs: ["h-kraeuter", "h-knob"]),
            KitchenTask(id: "d2", name: "Joghurt mit Kräutern, Zitrone und Salz verrühren", component: "Dip", hands: 2, after: ["d1"], ingredientIDs: ["h-joghurt", "h-zitrone", "h-salz3"]),

            KitchenTask(id: "x1", name: "Anrichten", component: "Anrichten", hands: 3, after: ["o2", "h5", "d2"])
        ], ingredients: [
            KitchenIngredient(id: "h-paprika", name: "Paprikaschote", amount: 2, component: "Ofengemüse", note: "rot und gelb"),
            KitchenIngredient(id: "h-zucchini", name: "Zucchini", amount: 1, component: "Ofengemüse"),
            KitchenIngredient(id: "h-zwiebel", name: "Rote Zwiebel", amount: 1, component: "Ofengemüse"),
            KitchenIngredient(id: "h-oel1", name: "Olivenöl", amount: 3, unit: "EL", component: "Ofengemüse"),
            KitchenIngredient(id: "h-rosmarin", name: "Rosmarin", amount: 2, unit: "Zweige", component: "Ofengemüse"),
            KitchenIngredient(id: "h-salz1", name: "Salz", component: "Ofengemüse"),
            KitchenIngredient(id: "h-huhn", name: "Hähnchenbrustfilets", amount: 2, unit: "Stück", component: "Hähnchenbrust"),
            KitchenIngredient(id: "h-paprikapulver", name: "Paprikapulver", amount: 1, unit: "TL", component: "Hähnchenbrust", note: "edelsüß"),
            KitchenIngredient(id: "h-oel2", name: "Rapsöl", amount: 1, unit: "EL", component: "Hähnchenbrust"),
            KitchenIngredient(id: "h-salz2", name: "Salz", component: "Hähnchenbrust"),
            KitchenIngredient(id: "h-pfeffer", name: "Schwarzer Pfeffer", component: "Hähnchenbrust"),
            KitchenIngredient(id: "h-joghurt", name: "Griechischer Joghurt", amount: 200, unit: "g", component: "Dip"),
            KitchenIngredient(id: "h-kraeuter", name: "Petersilie und Schnittlauch", amount: 1, unit: "Bund", component: "Dip"),
            KitchenIngredient(id: "h-knob", name: "Knoblauchzehe", amount: 1, component: "Dip"),
            KitchenIngredient(id: "h-zitrone", name: "Zitrone", amount: 0.5, component: "Dip", note: "Saft"),
            KitchenIngredient(id: "h-salz3", name: "Salz", component: "Dip")
        ])

    /// Lachs mit Zitronenbutter, Rosmarinkartoffeln und Brokkoli.
    public static let lachs = KitchenDish(
        id: "sample-lachs",
        name: "Lachs mit Zitronenbutter, Rosmarinkartoffeln und Brokkoli",
        source: .sample,
        tasks: [
            KitchenTask(id: "k1", name: "Kartoffeln waschen und halbieren", component: "Rosmarinkartoffeln", hands: 4, ingredientIDs: ["l-kartoffeln"]),
            KitchenTask(id: "k2", name: "Kartoffeln mit Öl, Salz und Rosmarin im Ofen backen", component: "Rosmarinkartoffeln", hands: 1, unattended: 30, station: .oven, after: ["k1"], window: 25...35, ovenTemperature: 200, ingredientIDs: ["l-oel1", "l-rosmarin", "l-salz1"]),

            KitchenTask(id: "l1", name: "Lachs trocken tupfen und salzen", component: "Lachs", hands: 1, ingredientIDs: ["l-lachs", "l-salz2"]),
            KitchenTask(id: "l2", name: "Lachs auf der Haut braten", component: "Lachs", hands: 1, unattended: 5, station: .burner, after: ["l1"], maxWait: 0, ingredientIDs: ["l-oel2"]),
            KitchenTask(id: "l3", name: "Wenden und kurz fertig garen", component: "Lachs", hands: 1, unattended: 2, station: .burner, after: ["l2"], maxWait: 2, ingredientIDs: ["l-pfeffer"]),

            KitchenTask(id: "b1", name: "Wasser für den Brokkoli aufkochen", component: "Brokkoli", hands: 1, unattended: 8, station: .burner, ingredientIDs: ["l-salz3"]),
            KitchenTask(id: "b2", name: "Brokkoli in Röschen teilen", component: "Brokkoli", hands: 3, ingredientIDs: ["l-brokkoli"]),
            KitchenTask(id: "b3", name: "Brokkoli bissfest garen und abgießen", component: "Brokkoli", hands: 1, unattended: 5, station: .burner, after: ["b1", "b2"], maxWait: 3),

            KitchenTask(id: "z1", name: "Zitrone abreiben und auspressen, Petersilie hacken", component: "Zitronenbutter", hands: 3, ingredientIDs: ["l-zitrone", "l-petersilie"]),
            KitchenTask(id: "z2", name: "Butter schmelzen, Zitrone und Petersilie einrühren", component: "Zitronenbutter", hands: 2, station: .burner, after: ["z1"], maxWait: 5, ingredientIDs: ["l-butter"]),

            KitchenTask(id: "x1", name: "Anrichten", component: "Anrichten", hands: 3, after: ["k2", "l3", "b3", "z2"])
        ], ingredients: [
            KitchenIngredient(id: "l-kartoffeln", name: "Kleine Kartoffeln", amount: 600, unit: "g", component: "Rosmarinkartoffeln", note: "festkochend"),
            KitchenIngredient(id: "l-oel1", name: "Olivenöl", amount: 2, unit: "EL", component: "Rosmarinkartoffeln"),
            KitchenIngredient(id: "l-rosmarin", name: "Rosmarin", amount: 2, unit: "Zweige", component: "Rosmarinkartoffeln"),
            KitchenIngredient(id: "l-salz1", name: "Salz", component: "Rosmarinkartoffeln"),
            KitchenIngredient(id: "l-lachs", name: "Lachsfilets", amount: 2, unit: "Stück", component: "Lachs", note: "mit Haut"),
            KitchenIngredient(id: "l-oel2", name: "Rapsöl", amount: 1, unit: "EL", component: "Lachs"),
            KitchenIngredient(id: "l-salz2", name: "Salz", component: "Lachs"),
            KitchenIngredient(id: "l-pfeffer", name: "Schwarzer Pfeffer", component: "Lachs"),
            KitchenIngredient(id: "l-brokkoli", name: "Brokkoli", amount: 1, component: "Brokkoli"),
            KitchenIngredient(id: "l-salz3", name: "Salz", component: "Brokkoli"),
            KitchenIngredient(id: "l-butter", name: "Butter", amount: 40, unit: "g", component: "Zitronenbutter"),
            KitchenIngredient(id: "l-zitrone", name: "Zitrone", amount: 1, component: "Zitronenbutter", note: "unbehandelt"),
            KitchenIngredient(id: "l-petersilie", name: "Petersilie", amount: 2, unit: "EL", component: "Zitronenbutter", note: "gehackt")
        ])

    /// Kürbiscremesuppe mit gerösteten Kernen und Kernöl: the soup of the
    /// example menu.
    public static let kuerbissuppe = KitchenDish(
        id: "sample-kuerbissuppe",
        name: "Kürbiscremesuppe mit gerösteten Kernen",
        source: .sample,
        tasks: [
            KitchenTask(id: "k1", name: "Zwiebel würfeln, Kürbis entkernen und in Würfel schneiden", component: "Suppe", hands: 8, ingredientIDs: ["k-zwiebel", "k-kuerbis"]),
            KitchenTask(id: "k2", name: "Zwiebel und Kürbis in Butter andünsten", component: "Suppe", hands: 2, unattended: 3, station: .burner, after: ["k1"], ingredientIDs: ["k-butter"]),
            KitchenTask(id: "k3", name: "Mit Brühe aufgießen und weich köcheln", component: "Suppe", hands: 1, unattended: 18, station: .burner, after: ["k2"], maxWait: 15, window: 15...20, ingredientIDs: ["k-bruehe"]),
            KitchenTask(id: "k4", name: "Pürieren, Sahne einrühren und abschmecken", component: "Suppe", hands: 3, station: .burner, after: ["k3"], maxWait: 10, ingredientIDs: ["k-sahne", "k-salz", "k-pfeffer", "k-muskat"]),

            KitchenTask(id: "r1", name: "Kürbiskerne ohne Fett rösten", component: "Kürbiskerne", hands: 1, unattended: 3, station: .burner, maxWait: 30, ingredientIDs: ["k-kerne"]),

            KitchenTask(id: "x1", name: "Anrichten", component: "Anrichten", hands: 2, after: ["k4", "r1"], ingredientIDs: ["k-kernoel"])
        ], ingredients: [
            KitchenIngredient(id: "k-kuerbis", name: "Hokkaido-Kürbis", amount: 600, unit: "g", component: "Suppe", note: "mit Schale"),
            KitchenIngredient(id: "k-zwiebel", name: "Zwiebel", amount: 1, component: "Suppe"),
            KitchenIngredient(id: "k-butter", name: "Butter", amount: 20, unit: "g", component: "Suppe"),
            KitchenIngredient(id: "k-bruehe", name: "Gemüsebrühe", amount: 500, unit: "ml", component: "Suppe"),
            KitchenIngredient(id: "k-sahne", name: "Sahne", amount: 100, unit: "ml", component: "Suppe"),
            KitchenIngredient(id: "k-salz", name: "Salz", component: "Suppe"),
            KitchenIngredient(id: "k-pfeffer", name: "Schwarzer Pfeffer", component: "Suppe"),
            KitchenIngredient(id: "k-muskat", name: "Muskatnuss", amount: 1, unit: "Prise", component: "Suppe", note: "frisch gerieben"),
            KitchenIngredient(id: "k-kerne", name: "Kürbiskerne", amount: 2, unit: "EL", component: "Kürbiskerne"),
            KitchenIngredient(id: "k-kernoel", name: "Kürbiskernöl", amount: 1, unit: "EL", component: "Anrichten")
        ])

    /// Karamellisierte Apfelspalten mit Mandeln und Vanilleeis: the dessert
    /// of the example menu.
    public static let apfelspalten = KitchenDish(
        id: "sample-apfelspalten",
        name: "Karamellisierte Apfelspalten mit Mandeln und Vanilleeis",
        source: .sample,
        tasks: [
            KitchenTask(id: "a1", name: "Äpfel schälen, entkernen und in Spalten schneiden", component: "Äpfel", hands: 6, ingredientIDs: ["a-aepfel", "a-zitrone"]),
            KitchenTask(id: "a2", name: "Butter und Zucker in der Pfanne schmelzen", component: "Äpfel", hands: 1, unattended: 2, station: .burner, after: ["a1"], ingredientIDs: ["a-butter", "a-zucker"]),
            KitchenTask(id: "a3", name: "Apfelspalten darin karamellisieren, mit Zimt bestäuben", component: "Äpfel", hands: 3, unattended: 4, station: .burner, after: ["a2"], maxWait: 5, ingredientIDs: ["a-zimt"]),

            KitchenTask(id: "m1", name: "Mandelblättchen ohne Fett rösten", component: "Mandeln", hands: 1, unattended: 3, station: .burner, maxWait: 30, ingredientIDs: ["a-mandeln"]),

            KitchenTask(id: "x1", name: "Anrichten", component: "Anrichten", hands: 2, after: ["a3", "m1"], ingredientIDs: ["a-eis"])
        ], ingredients: [
            KitchenIngredient(id: "a-aepfel", name: "Äpfel", amount: 2, component: "Äpfel", note: "säuerlich, z. B. Boskop"),
            KitchenIngredient(id: "a-zitrone", name: "Zitrone", amount: 0.5, component: "Äpfel", note: "Saft"),
            KitchenIngredient(id: "a-butter", name: "Butter", amount: 20, unit: "g", component: "Äpfel"),
            KitchenIngredient(id: "a-zucker", name: "Brauner Zucker", amount: 2, unit: "EL", component: "Äpfel"),
            KitchenIngredient(id: "a-zimt", name: "Zimt", amount: 1, unit: "Prise", component: "Äpfel"),
            KitchenIngredient(id: "a-mandeln", name: "Mandelblättchen", amount: 2, unit: "EL", component: "Mandeln"),
            KitchenIngredient(id: "a-eis", name: "Vanilleeis", amount: 150, unit: "g", component: "Anrichten")
        ])
}
