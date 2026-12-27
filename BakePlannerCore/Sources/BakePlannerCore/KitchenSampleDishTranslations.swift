//
//  KitchenSampleDishTranslations.swift
//  BakePlannerCore
//
//  The example dishes in English and French. The dishes themselves are
//  written in German (KitchenSampleDishes); here every German text they use
//  — names, steps, components, ingredients, notes and units — has its two
//  translations, so CookPlanner shows the examples in the language it runs
//  in, on the iPhone and on Android alike. Ids, minutes and the order of
//  the steps stay the same in every language.
//

import Foundation

extension KitchenSampleDishes {

    /// The examples in the language the app runs in — the dishes and the
    /// menu made of them: English or French when that is the language,
    /// German otherwise. Read from `AppSettings.locale`, which on Android
    /// follows the device's language where `Locale.current` does not.
    public static var current: [KitchenDish] {
        examples(languageCode: AppSettings.languageCode)
    }

    /// The examples in `languageCode` ("en", "fr"); German for any other.
    public static func all(languageCode: String?) -> [KitchenDish] {
        switch languageCode {
        case "en": return english
        case "fr": return french
        default: return all
        }
    }

    private static let english = all.map { translated($0, into: \.en) }
    private static let french = all.map { translated($0, into: \.fr) }

    /// `dish` with every text the table knows replaced; a text it does not
    /// know ("g", "ml") stays as it is.
    static func translated(_ dish: KitchenDish, into language: KeyPath<Translation, String>) -> KitchenDish {
        func text(_ german: String) -> String {
            translations[german]?[keyPath: language] ?? german
        }
        var copy = dish
        copy.name = text(dish.name)
        copy.tasks = dish.tasks.map { task in
            KitchenTask(id: task.id, name: text(task.name), component: text(task.component),
                        hands: task.handsMinutes, unattended: task.unattendedMinutes, station: task.station,
                        after: task.after, maxWait: task.maxWait, window: task.unattendedWindow,
                        ovenTemperature: task.ovenTemperature, ingredientIDs: task.ingredientIDs)
        }
        copy.ingredients = dish.ingredients.map { ingredient in
            var copy = ingredient
            copy.name = text(ingredient.name)
            copy.unit = text(ingredient.unit)
            copy.component = text(ingredient.component)
            copy.note = text(ingredient.note)
            return copy
        }
        return copy
    }

    struct Translation: Sendable {
        let en: String
        let fr: String
        init(_ en: String, _ fr: String) {
            self.en = en
            self.fr = fr
        }
    }

    /// Units the table leaves alone: the same in all three languages.
    static let unitsAlike: Set<String> = ["", "g", "ml"]

    static let translations: [String: Translation] = [
        // Dishes
        "Spaghetti mit Tomatensauce, Parmesan und grünem Salat": Translation("Spaghetti with tomato sauce, Parmesan and green salad", "Spaghetti à la sauce tomate, parmesan et salade verte"),
        "Hähnchenbrust mit Ofengemüse und Joghurt-Kräuter-Dip": Translation("Chicken breast with roast vegetables and herb yoghurt dip", "Blanc de poulet, légumes rôtis et sauce yaourt aux herbes"),
        "Lachs mit Zitronenbutter, Rosmarinkartoffeln und Brokkoli": Translation("Salmon with lemon butter, rosemary potatoes and broccoli", "Saumon au beurre citronné, pommes de terre au romarin et brocoli"),
        "Kürbiscremesuppe mit gerösteten Kernen": Translation("Cream of pumpkin soup with toasted seeds", "Velouté de potiron aux graines grillées"),
        "Karamellisierte Apfelspalten mit Mandeln und Vanilleeis": Translation("Caramelised apple wedges with almonds and vanilla ice cream", "Quartiers de pomme caramélisés, amandes et glace vanille"),

        // Components
        "Spaghetti": Translation("Spaghetti", "Spaghetti"),
        "Tomatensauce": Translation("Tomato sauce", "Sauce tomate"),
        "Salat": Translation("Salad", "Salade"),
        "Parmesan": Translation("Parmesan", "Parmesan"),
        "Anrichten": Translation("Plating", "Dressage"),
        "Ofengemüse": Translation("Roast vegetables", "Légumes rôtis"),
        "Hähnchenbrust": Translation("Chicken breast", "Blanc de poulet"),
        "Dip": Translation("Dip", "Sauce"),
        "Rosmarinkartoffeln": Translation("Rosemary potatoes", "Pommes de terre au romarin"),
        "Lachs": Translation("Salmon", "Saumon"),
        "Brokkoli": Translation("Broccoli", "Brocoli"),
        "Zitronenbutter": Translation("Lemon butter", "Beurre citronné"),
        "Suppe": Translation("Soup", "Velouté"),
        "Kürbiskerne": Translation("Pumpkin seeds", "Graines de courge"),
        "Äpfel": Translation("Apples", "Pommes"),
        "Mandeln": Translation("Almonds", "Amandes"),

        // Steps
        "Nudelwasser aufsetzen und zum Kochen bringen": Translation("Put the pasta water on and bring it to the boil", "Mettre l’eau des pâtes à bouillir"),
        "Spaghetti bissfest kochen": Translation("Cook the spaghetti al dente", "Cuire les spaghetti al dente"),
        "Abgießen, eine Tasse Kochwasser auffangen": Translation("Drain, keeping a cup of the cooking water", "Égoutter en gardant une tasse d’eau de cuisson"),
        "Zwiebel und Knoblauch fein würfeln": Translation("Finely dice the onion and garlic", "Hacher finement l’oignon et l’ail"),
        "Zwiebel und Knoblauch in Olivenöl glasig dünsten": Translation("Sweat the onion and garlic in olive oil until soft", "Faire suer l’oignon et l’ail dans l’huile d’olive"),
        "Tomaten zugeben, würzen und einköcheln lassen": Translation("Add the tomatoes, season and let it simmer down", "Ajouter les tomates, assaisonner et laisser réduire"),
        "Spaghetti in der Sauce schwenken, Basilikum zupfen": Translation("Toss the spaghetti in the sauce, tear the basil", "Mélanger les spaghetti à la sauce, effeuiller le basilic"),
        "Salat waschen, trocken schleudern und zupfen": Translation("Wash, spin and tear the lettuce", "Laver, essorer et effeuiller la salade"),
        "Vinaigrette anrühren": Translation("Whisk the vinaigrette", "Préparer la vinaigrette"),
        "Salat mit der Vinaigrette anmachen": Translation("Dress the salad with the vinaigrette", "Assaisonner la salade avec la vinaigrette"),
        "Parmesan reiben": Translation("Grate the Parmesan", "Râper le parmesan"),
        "Paprika, Zucchini und rote Zwiebel schneiden, mit Öl und Gewürzen mischen": Translation("Cut the peppers, courgette and red onion, toss with oil and seasoning", "Couper poivrons, courgette et oignon rouge, mélanger avec l’huile et les épices"),
        "Gemüse im Ofen rösten": Translation("Roast the vegetables in the oven", "Rôtir les légumes au four"),
        "Hähnchen trocken tupfen und würzen": Translation("Pat the chicken dry and season it", "Sécher et assaisonner le poulet"),
        "Hähnchen auf der ersten Seite braten": Translation("Fry the chicken on the first side", "Saisir le poulet sur la première face"),
        "Wenden und bei mittlerer Hitze fertig braten": Translation("Turn and finish over medium heat", "Retourner et finir la cuisson à feu moyen"),
        "Hähnchen ruhen lassen": Translation("Rest the chicken", "Laisser reposer le poulet"),
        "Hähnchen in Scheiben schneiden": Translation("Slice the chicken", "Trancher le poulet"),
        "Kräuter hacken, Knoblauch reiben": Translation("Chop the herbs, grate the garlic", "Hacher les herbes, râper l’ail"),
        "Joghurt mit Kräutern, Zitrone und Salz verrühren": Translation("Stir the yoghurt with herbs, lemon and salt", "Mélanger le yaourt avec les herbes, le citron et le sel"),
        "Kartoffeln waschen und halbieren": Translation("Wash and halve the potatoes", "Laver les pommes de terre et les couper en deux"),
        "Kartoffeln mit Öl, Salz und Rosmarin im Ofen backen": Translation("Roast the potatoes with oil, salt and rosemary", "Rôtir les pommes de terre au four avec huile, sel et romarin"),
        "Lachs trocken tupfen und salzen": Translation("Pat the salmon dry and salt it", "Sécher et saler le saumon"),
        "Lachs auf der Haut braten": Translation("Fry the salmon skin side down", "Saisir le saumon côté peau"),
        "Wenden und kurz fertig garen": Translation("Turn and finish briefly", "Retourner et finir brièvement la cuisson"),
        "Wasser für den Brokkoli aufkochen": Translation("Bring water to the boil for the broccoli", "Porter l’eau du brocoli à ébullition"),
        "Brokkoli in Röschen teilen": Translation("Cut the broccoli into florets", "Détailler le brocoli en fleurettes"),
        "Brokkoli bissfest garen und abgießen": Translation("Cook the broccoli until just tender and drain", "Cuire le brocoli croquant et l’égoutter"),
        "Zitrone abreiben und auspressen, Petersilie hacken": Translation("Zest and squeeze the lemon, chop the parsley", "Zester et presser le citron, hacher le persil"),
        "Butter schmelzen, Zitrone und Petersilie einrühren": Translation("Melt the butter, stir in lemon and parsley", "Faire fondre le beurre, y mêler citron et persil"),
        "Zwiebel würfeln, Kürbis entkernen und in Würfel schneiden": Translation("Dice the onion, deseed and dice the pumpkin", "Émincer l’oignon, épépiner le potiron et le couper en dés"),
        "Zwiebel und Kürbis in Butter andünsten": Translation("Sweat the onion and pumpkin in butter", "Faire revenir l’oignon et le potiron dans le beurre"),
        "Mit Brühe aufgießen und weich köcheln": Translation("Add the stock and simmer until soft", "Mouiller avec le bouillon et cuire jusqu’à tendreté"),
        "Pürieren, Sahne einrühren und abschmecken": Translation("Blend, stir in the cream and season to taste", "Mixer, incorporer la crème et rectifier l’assaisonnement"),
        "Kürbiskerne ohne Fett rösten": Translation("Toast the pumpkin seeds in a dry pan", "Torréfier les graines de courge à sec"),
        "Äpfel schälen, entkernen und in Spalten schneiden": Translation("Peel, core and cut the apples into wedges", "Éplucher, épépiner et couper les pommes en quartiers"),
        "Butter und Zucker in der Pfanne schmelzen": Translation("Melt the butter and sugar in the pan", "Faire fondre le beurre et le sucre à la poêle"),
        "Apfelspalten darin karamellisieren, mit Zimt bestäuben": Translation("Caramelise the apple wedges in it, dust with cinnamon", "Y caraméliser les quartiers de pomme, saupoudrer de cannelle"),
        "Mandelblättchen ohne Fett rösten": Translation("Toast the flaked almonds in a dry pan", "Torréfier les amandes effilées à sec"),

        // Ingredients
        "Salz": Translation("Salt", "Sel"),
        "Zwiebel": Translation("Onion", "Oignon"),
        "Knoblauchzehe": Translation("Garlic clove", "Gousse d’ail"),
        "Olivenöl": Translation("Olive oil", "Huile d’olive"),
        "Stückige Tomaten": Translation("Chopped tomatoes", "Tomates concassées"),
        "Oregano": Translation("Oregano", "Origan"),
        "Zucker": Translation("Sugar", "Sucre"),
        "Schwarzer Pfeffer": Translation("Black pepper", "Poivre noir"),
        "Basilikum": Translation("Basil", "Basilic"),
        "Kopfsalat": Translation("Lettuce", "Laitue"),
        "Weißweinessig": Translation("White wine vinegar", "Vinaigre de vin blanc"),
        "Senf": Translation("Mustard", "Moutarde"),
        "Paprikaschote": Translation("Bell pepper", "Poivron"),
        "Zucchini": Translation("Courgette", "Courgette"),
        "Rote Zwiebel": Translation("Red onion", "Oignon rouge"),
        "Rosmarin": Translation("Rosemary", "Romarin"),
        "Hähnchenbrustfilets": Translation("Chicken breast fillets", "Filets de poulet"),
        "Paprikapulver": Translation("Paprika", "Paprika"),
        "Rapsöl": Translation("Rapeseed oil", "Huile de colza"),
        "Griechischer Joghurt": Translation("Greek yoghurt", "Yaourt à la grecque"),
        "Petersilie und Schnittlauch": Translation("Parsley and chives", "Persil et ciboulette"),
        "Zitrone": Translation("Lemon", "Citron"),
        "Kleine Kartoffeln": Translation("Small potatoes", "Petites pommes de terre"),
        "Lachsfilets": Translation("Salmon fillets", "Filets de saumon"),
        "Butter": Translation("Butter", "Beurre"),
        "Petersilie": Translation("Parsley", "Persil"),
        "Hokkaido-Kürbis": Translation("Hokkaido pumpkin", "Potimarron"),
        "Gemüsebrühe": Translation("Vegetable stock", "Bouillon de légumes"),
        "Sahne": Translation("Cream", "Crème liquide"),
        "Muskatnuss": Translation("Nutmeg", "Noix de muscade"),
        "Kürbiskernöl": Translation("Pumpkin seed oil", "Huile de pépins de courge"),
        "Brauner Zucker": Translation("Brown sugar", "Sucre roux"),
        "Zimt": Translation("Cinnamon", "Cannelle"),
        "Mandelblättchen": Translation("Flaked almonds", "Amandes effilées"),
        "Vanilleeis": Translation("Vanilla ice cream", "Glace à la vanille"),

        // Notes
        "fürs Nudelwasser": Translation("for the pasta water", "pour l’eau des pâtes"),
        "aus der Dose": Translation("tinned", "en conserve"),
        "getrocknet": Translation("dried", "séché"),
        "rot und gelb": Translation("red and yellow", "rouge et jaune"),
        "edelsüß": Translation("sweet", "doux"),
        "Saft": Translation("juice", "jus"),
        "festkochend": Translation("waxy", "à chair ferme"),
        "mit Haut": Translation("skin on", "avec la peau"),
        "unbehandelt": Translation("unwaxed", "non traité"),
        "gehackt": Translation("chopped", "haché"),
        "mit Schale": Translation("unpeeled", "avec la peau"),
        "frisch gerieben": Translation("freshly grated", "fraîchement râpée"),
        "säuerlich, z. B. Boskop": Translation("tart, e.g. Bramley", "acidulées, p. ex. reinette"),

        // Units ("Stück" goes: "2 salmon fillets", "2 filets de saumon")
        "Stück": Translation("", ""),
        "EL": Translation("tbsp", "c. à s."),
        "TL": Translation("tsp", "c. à c."),
        "Prise": Translation("pinch", "pincée"),
        "Zweige": Translation("sprigs", "brins"),
        "Bund": Translation("bunch", "botte"),
    ]
}
