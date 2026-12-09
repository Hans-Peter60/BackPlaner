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

    /// The examples in the language the app runs in: English or French
    /// when that is the language, German otherwise. Read from
    /// `AppSettings.locale`, which on Android follows the device's language
    /// where `Locale.current` does not.
    public static var current: [KitchenDish] {
        all(languageCode: languageCode(of: AppSettings.locale.identifier))
    }

    /// "en" for "en_US", "en-GB" or "en".
    static func languageCode(of identifier: String) -> String {
        String(identifier.split(whereSeparator: { $0 == "_" || $0 == "-" }).first ?? "").lowercased()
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
        "Perlhuhnbrust mit Rahm-Wirsing, Kräuterseitlingen und Verjus-Birne":
            Translation("Guinea fowl breast with creamed savoy cabbage, king oyster mushrooms and verjuice pear",
                        "Suprême de pintade, chou frisé à la crème, pleurotes du panicaut et poire au verjus"),
        "Gefüllte Wirsingrolle mit Sahnesauce, Birnen-Haselnuss-Kompott und Estragon-Öl":
            Translation("Stuffed savoy cabbage roll with cream sauce, pear and hazelnut compote and tarragon oil",
                        "Chou frisé farci, sauce à la crème, compotée poire-noisette et huile d’estragon"),
        "Perlhuhn-Geschnetzeltes in Verjus-Estragon-Rahm mit Pilzen, Birne und knuspriger Haut":
            Translation("Sliced guinea fowl in verjuice and tarragon cream with mushrooms, pear and crispy skin",
                        "Émincé de pintade à la crème verjus-estragon, champignons, poire et peau croustillante"),

        // Components
        "Perlhuhnbrust": Translation("Guinea fowl breast", "Suprême de pintade"),
        "Wirsing": Translation("Savoy cabbage", "Chou frisé"),
        "Kräuterseitlinge": Translation("King oyster mushrooms", "Pleurotes du panicaut"),
        "Verjus-Birne": Translation("Verjuice pear", "Poire au verjus"),
        "Garnitur": Translation("Garnish", "Garniture"),
        "Anrichten": Translation("Plating", "Dressage"),
        "Wirsingrolle": Translation("Cabbage roll", "Chou farci"),
        "Kompott": Translation("Compote", "Compotée"),
        "Sahnesauce": Translation("Cream sauce", "Sauce à la crème"),
        "Estragon-Öl": Translation("Tarragon oil", "Huile d’estragon"),
        "Geschnetzeltes": Translation("Sliced guinea fowl", "Émincé de pintade"),
        "Knusprige Haut": Translation("Crispy skin", "Peau croustillante"),
        "Birne": Translation("Pear", "Poire"),

        // Steps: Perlhuhnbrust
        "Perlhuhn trocken tupfen, Sehnen entfernen, Haut salzen":
            Translation("Pat the guinea fowl dry, remove the sinews, salt the skin",
                        "Sécher la pintade, retirer les nerfs, saler la peau"),
        "Perlhuhn auf der Haut braten":
            Translation("Sear the guinea fowl skin side down", "Saisir la pintade côté peau"),
        "Wenden, Butter, Knoblauch, Thymian, arrosieren":
            Translation("Turn, add butter, garlic and thyme, baste", "Retourner, beurre, ail, thym, arroser"),
        "Perlhuhn ruhen lassen": Translation("Rest the guinea fowl", "Laisser reposer la pintade"),
        "Perlhuhn würzen und tranchieren":
            Translation("Season and carve the guinea fowl", "Assaisonner et trancher la pintade"),
        "Wirsing in Streifen, Schalotte und Knoblauch würfeln":
            Translation("Shred the cabbage, dice shallot and garlic", "Émincer le chou, ciseler l’échalote et l’ail"),
        "Anschwitzen, Wirsing zugeben, Fond und Sahne angießen":
            Translation("Sweat, add the cabbage, pour in stock and cream",
                        "Faire suer, ajouter le chou, mouiller avec le fond et la crème"),
        "Wirsing cremig garen": Translation("Cook the cabbage until creamy", "Cuire le chou jusqu’à ce qu’il soit crémeux"),
        "Bergkäse reiben": Translation("Grate the mountain cheese", "Râper le fromage de montagne"),
        "Miso anrühren, Käse unterziehen, abschmecken":
            Translation("Stir in the miso, fold in the cheese, season", "Délayer le miso, incorporer le fromage, rectifier"),
        "Kräuterseitlinge in Scheiben schneiden":
            Translation("Slice the king oyster mushrooms", "Couper les pleurotes en tranches"),
        "Pilze ohne Bewegung goldbraun braten":
            Translation("Fry the mushrooms golden without moving them", "Dorer les champignons sans les remuer"),
        "Wenden, zweite Seite, Butter, Knoblauch, Thymian, würzen":
            Translation("Turn, second side, butter, garlic, thyme, season",
                        "Retourner, deuxième face, beurre, ail, thym, assaisonner"),
        "Birne vierteln, entkernen, schneiden":
            Translation("Quarter, core and slice the pear", "Couper la poire en quartiers, épépiner, trancher"),
        "Birne anbraten, Honig, Verjus, glasieren":
            Translation("Sear the pear, add honey and verjuice, glaze", "Saisir la poire, miel, verjus, glacer"),
        "Orange reiben, Kräuter zupfen, Käse reiben":
            Translation("Zest the orange, pick the herbs, grate the cheese",
                        "Zester l’orange, effeuiller les herbes, râper le fromage"),

        // Steps: Wirsingrolle
        "Perlgraupen waschen, mit Lorbeer in Salzwasser kochen":
            Translation("Rinse the pearl barley, boil it in salted water with the bay leaf",
                        "Rincer l’orge perlé, le cuire à l’eau salée avec le laurier"),
        "Wirsingblätter von den Adern befreien":
            Translation("Cut the thick ribs out of the cabbage leaves", "Retirer les côtes des feuilles de chou"),
        "Wirsingblätter in Salzwasser garen":
            Translation("Blanch the cabbage leaves in salted water", "Blanchir les feuilles de chou à l’eau salée"),
        "Blätter abtropfen lassen": Translation("Drain the leaves", "Égoutter les feuilles"),
        "Haut abziehen, Fleisch vom Knochen lösen, würfeln":
            Translation("Remove the skin, take the meat off the bone, dice it",
                        "Retirer la peau, désosser la viande, la couper en dés"),
        "Haut langsam ausbraten": Translation("Render the skin slowly", "Faire fondre doucement la peau"),
        "Fleisch in Öl anbraten": Translation("Sear the meat in oil", "Saisir la viande à l’huile"),
        "Kräuterseitlinge klein schneiden, anbraten, würzen":
            Translation("Chop the mushrooms, fry and season them", "Hacher les pleurotes, les poêler, assaisonner"),
        "Käse fein würfeln": Translation("Finely dice the cheese", "Couper le fromage en petits dés"),
        "Graupen abgießen, Füllung mischen, mit Verjus abschmecken":
            Translation("Drain the barley, mix the filling, season with verjuice",
                        "Égoutter l’orge, mélanger la farce, relever au verjus"),
        "Blätter füllen, rollen, rundherum anbraten":
            Translation("Fill and roll the leaves, brown them all over",
                        "Farcir et rouler les feuilles, les dorer de tous côtés"),
        "Birne schälen, entkernen, würfeln":
            Translation("Peel, core and dice the pear", "Éplucher, épépiner et couper la poire en dés"),
        "Birne in Butter dünsten, abschmecken":
            Translation("Soften the pear in butter, season", "Étuver la poire au beurre, rectifier"),
        "Haselnüsse im Ofen rösten": Translation("Toast the hazelnuts in the oven", "Torréfier les noisettes au four"),
        "Nüsse hacken und unterheben": Translation("Chop the nuts and fold them in", "Concasser les noisettes et les incorporer"),
        "Sahne und Fond reduzieren": Translation("Reduce the cream and stock", "Réduire la crème et le fond"),
        "Sauce mit Verjus und Miso abschmecken":
            Translation("Season the sauce with verjuice and miso", "Relever la sauce au verjus et au miso"),
        "Öl auf 60 °C erhitzen": Translation("Heat the oil to 60 °C", "Chauffer l’huile à 60 °C"),
        "Estragon pürieren, passieren, salzen":
            Translation("Blend the tarragon, strain, salt", "Mixer l’estragon, filtrer, saler"),

        // Steps: Geschnetzeltes
        "Haut lösen, Fleisch in Streifen, Schalotte würfeln, Estragon schneiden":
            Translation("Remove the skin, cut the meat into strips, dice the shallot, chop the tarragon",
                        "Retirer la peau, émincer la viande, ciseler l’échalote, hacher l’estragon"),
        "Fleisch 60 Sekunden scharf anbraten, herausnehmen, würzen":
            Translation("Sear the meat hard for 60 seconds, take it out, season",
                        "Saisir la viande 60 secondes à feu vif, la retirer, assaisonner"),
        "Schalotte, ablöschen, einkochen, Fond reduzieren, Sahne sämig":
            Translation("Shallot, deglaze, reduce, add the stock and reduce, cream until thick",
                        "Échalote, déglacer, réduire, ajouter le fond, crème jusqu’à ce qu’elle nappe"),
        "Kalte Butter, Estragon, Fleisch warmziehen":
            Translation("Cold butter, tarragon, warm the meat through", "Beurre froid, estragon, réchauffer la viande"),
        "Haut zwischen Backpapier, beschweren, in den Ofen":
            Translation("Skin between baking paper, weigh it down, into the oven",
                        "Peau entre deux papiers cuisson, la lester, au four"),
        "Haut goldbraun backen": Translation("Bake the skin golden", "Dorer la peau au four"),
        "Haut salzen": Translation("Salt the skin", "Saler la peau"),
        "Kräuterseitlinge in Scheiben, Schalotte würfeln":
            Translation("Slice the mushrooms, dice the shallot", "Trancher les pleurotes, ciseler l’échalote"),
        "Pilze 2 Minuten anbraten, wenden, salzen, Thymian":
            Translation("Fry the mushrooms for 2 minutes, turn, salt, thyme",
                        "Poêler les champignons 2 minutes, retourner, saler, thym"),
        "Birne in Spalten schneiden, entkernen":
            Translation("Cut the pear into wedges, core it", "Couper la poire en quartiers, épépiner"),
        "Birne 2 Minuten pro Seite karamellisieren":
            Translation("Caramelise the pear for 2 minutes per side", "Caraméliser la poire 2 minutes par face"),
        "Haselnüsse grob hacken": Translation("Roughly chop the hazelnuts", "Concasser grossièrement les noisettes"),

        // Ingredients
        "Perlhuhnbrüste": Translation("Guinea fowl breasts", "Suprêmes de pintade"),
        "Haut der Perlhuhnbrüste": Translation("Skin of the guinea fowl breasts", "Peau des suprêmes de pintade"),
        "Knoblauchzehe": Translation("Garlic clove", "Gousse d’ail"),
        "Butter": Translation("Butter", "Beurre"),
        "Neutrales Öl": Translation("Neutral oil", "Huile neutre"),
        "Öl": Translation("Oil", "Huile"),
        "Rapsöl": Translation("Rapeseed oil", "Huile de colza"),
        "Thymian": Translation("Thyme", "Thym"),
        "Salz": Translation("Salt", "Sel"),
        "Schwarzer Pfeffer": Translation("Black pepper", "Poivre noir"),
        "Schalotte": Translation("Shallot", "Échalote"),
        "Bergkäse": Translation("Mountain cheese", "Fromage de montagne"),
        "Sahne": Translation("Cream", "Crème liquide"),
        "Gemüsefond": Translation("Vegetable stock", "Fond de légumes"),
        "Geflügelfond": Translation("Chicken stock", "Fond de volaille"),
        "Helle Miso-Paste": Translation("White miso paste", "Pâte de miso blanc"),
        "Muskatnuss": Translation("Nutmeg", "Noix de muscade"),
        "Honig": Translation("Honey", "Miel"),
        "Verjus": Translation("Verjuice", "Verjus"),
        "Orange": Translation("Orange", "Orange"),
        "Petersilie": Translation("Parsley", "Persil"),
        "Perlgraupen": Translation("Pearl barley", "Orge perlé"),
        "Lorbeerblatt": Translation("Bay leaf", "Feuille de laurier"),
        "Haselnüsse": Translation("Hazelnuts", "Noisettes"),
        "Estragon": Translation("Tarragon", "Estragon"),
        "Weißwein": Translation("White wine", "Vin blanc"),
        "Zucker": Translation("Sugar", "Sucre"),

        // Notes
        "mit Haut und Flügelknochen": Translation("skin on, wing bone attached", "avec la peau et l’os de l’aile"),
        "klein": Translation("small", "petite"),
        "kräftig gereift": Translation("well aged", "bien affiné"),
        "Abrieb": Translation("zest", "zeste"),
        "zum Braten": Translation("for frying", "pour la cuisson"),
        "kalt": Translation("cold", "froid"),

        // Units ("Stück" goes: "2 guinea fowl breasts", "2 suprêmes de pintade")
        "Stück": Translation("", ""),
        "EL": Translation("tbsp", "c. à s."),
        "TL": Translation("tsp", "c. à c."),
        "Zweig": Translation("sprig", "brin"),
        "Zweige": Translation("sprigs", "brins"),
        "Bund": Translation("bunch", "botte"),
    ]
}
