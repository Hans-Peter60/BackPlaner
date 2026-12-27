//
//  KitchenFoodTable.swift
//  BakePlannerCore
//
//  The foods CookPlanner knows the nutrients of, for its estimate per dish
//  (KitchenNutrition). Values per 100 g of the food as a recipe weighs it —
//  raw, as bought —, rounded typical values from public food tables (USDA
//  FoodData Central, which is in the public domain), carbohydrates without
//  fibre as on European labels. They are good for an estimate, not for a
//  label.
//
//  One line per food, fields split by "|":
//    id | kcal protein fat carbohydrates | grams per millilitre | weights | German | English | French
//  "Weights" are the grams of one counted unit ("stück=90,bund=30"; the
//  unit keys are KitchenNutrition's canonical ones); the names, comma
//  separated, are the ways recipes write the food, singular and plural
//  where the plural is irregular; the first name in each language is the
//  one shown. The table is text rather than Swift literals so the package
//  compiles fast, on Android too.
//

import Foundation

/// A food with its nutrients per 100 g.
public struct KitchenFood: Identifiable, Equatable, Sendable {
    public let id: String
    public let per100g: NutritionValues
    /// Grams per millilitre, for spoons and cups (oil 0.92, flour 0.55).
    public let density: Double
    /// Grams of one counted unit, by canonical unit key ("stück", "bund").
    public let unitGrams: [String: Double]
    public let germanNames: [String]
    public let englishNames: [String]
    public let frenchNames: [String]

    /// The name to show in `languageCode` ("de", "en", "fr"; German otherwise).
    public func name(languageCode: String?) -> String {
        switch languageCode {
        case "en": return englishNames.first ?? germanNames.first ?? id
        case "fr": return frenchNames.first ?? germanNames.first ?? id
        default: return germanNames.first ?? id
        }
    }

    /// Every way the food is written, in all three languages.
    public var allNames: [String] { germanNames + englishNames + frenchNames }
}

public enum KitchenFoodTable {

    /// Every food, in the table's order.
    public static let foods: [KitchenFood] = parse(table)

    private static let byID: [String: KitchenFood] = {
        var result = [String: KitchenFood]()
        for food in foods where result[food.id] == nil { result[food.id] = food }
        return result
    }()

    public static func food(id: String) -> KitchenFood? { byID[id] }

    /// The foods one of whose names fits `text` (folded), best fit first —
    /// the whole name, then its start, then the start of one of its words,
    /// then anywhere in it from three letters on, so "öl" does not find
    /// "Brokkoli" —, then by the name in `languageCode`; all foods, by
    /// name, for an empty text.
    public static func search(_ text: String, languageCode: String?) -> [KitchenFood] {
        let needle = KitchenNutrition.folded(text).trimmingCharacters(in: .whitespaces)
        func shown(_ food: KitchenFood) -> String { food.name(languageCode: languageCode) }
        guard !needle.isEmpty else {
            return foods.sorted { shown($0).localizedStandardCompare(shown($1)) == .orderedAscending }
        }
        func fit(_ name: String) -> Int? {
            let folded = KitchenNutrition.folded(name)
            if folded == needle { return 0 }
            if folded.hasPrefix(needle) { return 1 }
            if KitchenNutrition.tokens(name).contains(where: { $0.hasPrefix(needle) }) { return 2 }
            if needle.count >= 3, folded.contains(needle) { return 3 }
            return nil
        }
        let scored = foods.compactMap { food -> (food: KitchenFood, fit: Int)? in
            guard let best = food.allNames.compactMap(fit).min() else { return nil }
            return (food, best)
        }
        return scored.sorted {
            $0.fit != $1.fit ? $0.fit < $1.fit
                : shown($0.food).localizedStandardCompare(shown($1.food)) == .orderedAscending
        }.map(\.food)
    }

    static func parse(_ text: String) -> [KitchenFood] {
        text.split(separator: "\n").compactMap { line in
            let fields = line.split(separator: "|", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespaces) }
            guard fields.count == 7 else { return nil }
            let numbers = fields[1].split(separator: " ").compactMap { Double($0) }
            guard numbers.count == 4 else { return nil }
            var weights = [String: Double]()
            for pair in fields[3].split(separator: ",") {
                let parts = pair.split(separator: "=")
                if parts.count == 2, let grams = Double(parts[1]) {
                    weights[String(parts[0]).trimmingCharacters(in: .whitespaces)] = grams
                }
            }
            func names(_ field: String) -> [String] {
                field.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            }
            return KitchenFood(id: fields[0],
                               per100g: NutritionValues(kcal: numbers[0], protein: numbers[1], fat: numbers[2], carbohydrates: numbers[3]),
                               density: Double(fields[2]) ?? 1,
                               unitGrams: weights,
                               germanNames: names(fields[4]), englishNames: names(fields[5]), frenchNames: names(fields[6]))
        }
    }

    // swiftlint:disable line_length
    static let table = #"""
onion|40 1.1 0.1 8|1|stück=90|Zwiebel,Zwiebeln,Gemüsezwiebel,Rote Zwiebel,Rote Zwiebeln,Speisezwiebel,Weiße Zwiebel,Zwiebelringe,Zwiebelwürfel|onion,onions,red onion,yellow onion,white onion|oignon,oignons,oignon rouge,oignons rouges,oignon jaune
shallot|72 2.5 0.1 15|1|stück=25|Schalotte,Schalotten|shallot,shallots|échalote,échalotes
spring_onion|32 1.8 0.2 5|1|stück=15,bund=100|Frühlingszwiebel,Frühlingszwiebeln,Lauchzwiebel,Lauchzwiebeln|spring onion,spring onions,scallion,scallions,green onion,green onions|oignon vert,oignons verts,cébette,cébettes,ciboule
garlic|149 6.4 0.5 31|1|stück=4,zehe=4,knolle=50|Knoblauch,Knoblauchzehe,Knoblauchzehen,Knoblauchknolle|garlic,garlic clove,garlic cloves|ail,gousse d'ail,gousses d'ail
leek|61 1.5 0.3 12|1|stück=200,stange=200|Lauch,Porree,Lauchstange|leek,leeks|poireau,poireaux
carrot|41 0.9 0.2 7|1|stück=80|Karotte,Karotten,Möhre,Möhren,Mohrrübe,Mohrrüben,Gelbe Rübe,Gelbe Rüben|carrot,carrots|carotte,carottes
potato|77 2 0.1 15|1|stück=150|Kartoffel,Kartoffeln,Erdapfel,Erdäpfel,Drillinge,Festkochende Kartoffeln,Mehligkochende Kartoffeln|potato,potatoes|pomme de terre,pommes de terre,patate,patates
sweet_potato|86 1.6 0.1 17|1|stück=250|Süßkartoffel,Süßkartoffeln|sweet potato,sweet potatoes|patate douce,patates douces
tomato|18 0.9 0.2 2.6|1|stück=120|Tomate,Tomaten,Rispentomate,Rispentomaten,Strauchtomate,Strauchtomaten,Fleischtomate,Fleischtomaten,Romatomate,Romatomaten|tomato,tomatoes,plum tomato,plum tomatoes|tomate,tomates
cherry_tomato|18 0.9 0.2 2.6|1|stück=15|Cherrytomate,Cherrytomaten,Kirschtomate,Kirschtomaten,Cocktailtomate,Cocktailtomaten,Datteltomate,Datteltomaten|cherry tomato,cherry tomatoes,grape tomatoes|tomate cerise,tomates cerises
canned_tomato|24 1.2 0.2 3.5|1|dose=400,packung=400|Dosentomaten,Tomaten aus der Dose,Stückige Tomaten,Gehackte Tomaten,Pizzatomaten,Geschälte Tomaten,Tomatenstücke|canned tomatoes,chopped tomatoes,diced tomatoes,crushed tomatoes,peeled tomatoes,tinned tomatoes|tomates concassées,tomates pelées,tomates en conserve,tomates en dés
passata|30 1.4 0.2 5|1|glas=500,packung=500,flasche=700|Passierte Tomaten,Passata,Tomatenpüree,Tomatensauce,Tomatensoße,Tomatensugo|passata,tomato puree,tomato sauce,marinara|coulis de tomate,coulis de tomates,passata,purée de tomates,sauce tomate
tomato_paste|82 4.3 0.5 16|1.1|tube=200,dose=70|Tomatenmark|tomato paste,tomato concentrate|concentré de tomate,concentré de tomates
dried_tomato|213 5 14 20|0.6|stück=6,glas=180|Getrocknete Tomaten,Tomaten getrocknet,Sonnengetrocknete Tomaten|sun-dried tomatoes,sundried tomatoes,dried tomatoes|tomates séchées
bell_pepper|31 1 0.3 5|1|stück=160|Paprikaschote,Paprikaschoten,Rote Paprika,Gelbe Paprika,Grüne Paprika,Spitzpaprika,Paprika|bell pepper,bell peppers,red pepper,red peppers,green pepper,green peppers,yellow pepper,yellow peppers,peppers|poivron,poivrons,poivron rouge,poivrons rouges,poivron vert,poivron jaune
chili|40 1.9 0.4 7|1|stück=10|Chili,Chilischote,Chilischoten,Peperoni,Peperoncino,Jalapeño,Jalapeños,Rote Chili,Grüne Chili|chili,chilis,chili pepper,chilli,chillies,red chili,green chili,jalapeno,jalapenos|piment,piments,piment rouge,piment vert
zucchini|17 1.2 0.3 2.2|1|stück=250|Zucchini,Zucchino|zucchini,zucchinis,courgette,courgettes|courgette,courgettes
aubergine|25 1 0.2 3|1|stück=300|Aubergine,Auberginen,Melanzani|eggplant,eggplants,aubergine,aubergines|aubergine,aubergines
cucumber|15 0.7 0.1 2.2|1|stück=400|Gurke,Gurken,Salatgurke,Salatgurken,Minigurke|cucumber,cucumbers|concombre,concombres
pickle|12 0.5 0.2 1.5|1|stück=40,glas=360|Gewürzgurke,Gewürzgurken,Essiggurke,Essiggurken,Cornichons|pickle,pickles,gherkin,gherkins|cornichon,cornichons
mushroom|22 3.1 0.3 1|1|stück=20,packung=250,schale=250|Champignon,Champignons,Pilze,Pilz,Egerlinge,Braune Champignons,Kräuterseitlinge,Austernpilze,Steinpilze,Pfifferlinge,Shiitake,Shiitakepilze,Waldpilze|mushroom,mushrooms,button mushrooms,cremini,chestnut mushrooms,porcini,chanterelles,shiitake,oyster mushrooms|champignon,champignons,champignons de paris,cèpes,girolles,pleurotes,shiitakés
dried_mushroom|296 30 3 30|1|packung=20|Getrocknete Steinpilze,Steinpilze getrocknet,Getrocknete Pilze,Trockenpilze|dried porcini,dried mushrooms|cèpes séchés,champignons séchés
spinach|23 2.9 0.4 0.6|0.3|handvoll=30,packung=450|Spinat,Blattspinat,Babyspinat,Rahmspinat|spinach,baby spinach|épinards,pousses d'épinards
broccoli|34 2.8 0.4 3|1|stück=500,kopf=500|Brokkoli,Broccoli,Brokkoliröschen|broccoli,broccoli florets|brocoli,brocolis
cauliflower|25 1.9 0.3 2.5|1|stück=800,kopf=800|Blumenkohl,Karfiol,Blumenkohlröschen|cauliflower,cauliflower florets|chou-fleur,chou fleur
cabbage|25 1.3 0.1 4|1|stück=1000,kopf=1000|Weißkohl,Weißkraut,Spitzkohl,Kohl,Wirsing,Wirsingkohl,Chinakohl,Pak Choi,Kraut|cabbage,white cabbage,savoy cabbage,napa cabbage,pak choi,bok choy|chou,chou blanc,chou frisé,chou chinois,pak choï
red_cabbage|31 1.4 0.2 5|1|stück=1000,kopf=1000|Rotkohl,Rotkraut,Blaukraut|red cabbage|chou rouge
red_cabbage_jar|60 1.2 1.5 10|1|glas=720|Apfelrotkohl,Rotkohl aus dem Glas,Fertigrotkohl|braised red cabbage|chou rouge braisé
brussels_sprouts|43 3.4 0.3 5|1|stück=12|Rosenkohl|brussels sprouts,brussel sprouts|choux de bruxelles,chou de bruxelles
sauerkraut|19 0.9 0.1 1.5|1|dose=500,packung=500|Sauerkraut|sauerkraut|choucroute
celery|16 0.7 0.2 1.5|1|stück=40,stange=40|Staudensellerie,Stangensellerie,Selleriestange,Selleriestangen|celery,celery stalk,celery stalks,celery stick,celery sticks|céleri,céleri branche,branche de céleri,branches de céleri
celeriac|42 1.5 0.3 6|1|stück=600,knolle=600|Knollensellerie,Sellerie,Sellerieknolle|celeriac,celery root|céleri-rave,céleri rave
fennel|31 1.2 0.2 4|1|stück=250,knolle=250|Fenchel,Fenchelknolle,Fenchelknollen|fennel,fennel bulb|fenouil,fenouils
pumpkin|26 1 0.1 5|1|stück=1000|Kürbis,Hokkaido,Hokkaidokürbis,Butternut,Butternutkürbis,Muskatkürbis|pumpkin,squash,butternut squash,butternut,hokkaido|potiron,courge,potimarron,courge butternut,butternut
peas|81 5.4 0.4 10|0.6|packung=450|Erbsen,Erbse,TK-Erbsen,Tiefkühlerbsen,Zuckerschoten,Kaiserschoten|peas,green peas,frozen peas,snow peas,sugar snap peas|petits pois,pois gourmands
green_beans|31 1.8 0.2 4|1|packung=450,dose=220|Grüne Bohnen,Bohnen,Brechbohnen,Prinzessbohnen,Buschbohnen,Stangenbohnen,Fisolen|green beans,string beans,french beans|haricots verts,haricot vert
corn|86 3.3 1.4 16|0.75|dose=285,stück=200|Mais,Zuckermais,Maiskolben,Maiskörner|corn,sweetcorn,sweet corn,corn kernels,corn on the cob|maïs,maïs doux,épi de maïs
asparagus|20 2.2 0.1 2|1|stück=20,stange=20,bund=500|Spargel,Grüner Spargel,Weißer Spargel,Spargelstangen|asparagus,green asparagus,white asparagus|asperges,asperge,asperges vertes,asperges blanches
beetroot|43 1.6 0.2 8|1|stück=150,knolle=150,packung=500|Rote Bete,Rote Beete,Rote Rübe,Rote Rüben|beetroot,beetroots,beet,beets|betterave,betteraves
radish|16 0.7 0.1 2|1|stück=10,bund=200|Radieschen,Rettich|radish,radishes|radis
lettuce|15 1.4 0.2 1.5|1|stück=300,kopf=300,handvoll=20,packung=125|Salat,Kopfsalat,Eisbergsalat,Römersalat,Romanasalat,Feldsalat,Rucola,Rauke,Blattsalat,Pflücksalat,Endivie,Radicchio,Chicorée|lettuce,salad,salad leaves,arugula,rocket,lamb's lettuce,romaine,iceberg lettuce,endive,radicchio|salade,laitue,roquette,mâche,frisée,endive,endives,radicchio,sucrine
kohlrabi|27 1.7 0.1 4|1|stück=300,knolle=300|Kohlrabi|kohlrabi|chou-rave
parsnip|75 1.2 0.3 13|1|stück=150|Pastinake,Pastinaken,Petersilienwurzel,Petersilienwurzeln,Steckrübe,Steckrüben,Schwarzwurzeln,Schwarzwurzel,Topinambur|parsnip,parsnips,parsley root,turnip,turnips,swede,salsify,jerusalem artichoke|panais,navet,navets,rutabaga,salsifis,topinambour,topinambours
olives|145 1 15 1|0.6|stück=4,glas=150|Oliven,Olive,Schwarze Oliven,Grüne Oliven,Kalamata-Oliven|olives,olive,black olives,green olives,kalamata olives|olives,olive,olives noires,olives vertes
capers|23 2.4 0.9 2|0.6||Kapern|capers|câpres
soup_greens|30 1.2 0.2 5|1|bund=500,packung=500|Suppengrün,Suppengemüse,Wurzelgemüse,Gemüse,Tiefkühlgemüse,Gemüsemischung,Pfannengemüse|mixed vegetables,vegetables,soup vegetables,mirepoix,frozen vegetables|légumes,légumes pour soupe,mirepoix,julienne de légumes,légumes surgelés
horseradish|100 2 5 10|1|glas=140,tube=100,stück=100|Meerrettich,Sahnemeerrettich,Kren,Wasabi|horseradish,wasabi|raifort,wasabi
fried_onions|580 6 40 45|0.25|packung=100|Röstzwiebeln,Geröstete Zwiebeln|fried onions,crispy onions|oignons frits
chestnuts|190 2.5 2 41|1|packung=200|Maronen,Esskastanien,Kastanien|chestnuts|marrons,châtaignes
dumplings|170 5 3 30|1|stück=80,packung=400|Knödel,Semmelknödel,Kartoffelknödel,Kartoffelklöße,Klöße,Serviettenknödel|dumplings,bread dumplings,potato dumplings|knödel,quenelles de pain
biscuits|420 7 12 70|0.4|stück=8,packung=200|Löffelbiskuits,Biskuits,Kekse,Butterkekse,Amarettini,Zwieback,Cantuccini|ladyfingers,savoiardi,biscuits,cookies,shortbread|biscuits à la cuillère,boudoirs,biscuits,petits-beurre,spéculoos
ginger|80 1.8 0.8 16|1|stück=20|Ingwer,Ingwerwurzel,Frischer Ingwer|ginger,fresh ginger,ginger root|gingembre,gingembre frais
avocado|160 2 14.7 2|1|stück=150|Avocado,Avocados|avocado,avocados|avocat,avocats
bean_sprouts|30 3 0.2 4|1|packung=200|Sojasprossen,Mungbohnensprossen,Sprossen|bean sprouts,sprouts|pousses de soja,germes de soja
chickpeas|139 7 2.6 19|0.65|dose=240|Kichererbsen,Kichererbsen aus der Dose|chickpeas,garbanzo beans,canned chickpeas|pois chiches,pois chiche
dried_chickpeas|364 19 6 50|0.8||Getrocknete Kichererbsen,Kichererbsen getrocknet|dried chickpeas|pois chiches secs
beans|110 7.5 0.6 15|0.65|dose=250|Kidneybohnen,Rote Bohnen,Schwarze Bohnen,Weiße Bohnen,Cannellini-Bohnen,Cannellinibohnen,Borlottibohnen,Bohnen aus der Dose,Baked Beans|kidney beans,black beans,white beans,cannellini beans,borlotti beans,pinto beans,canned beans,baked beans|haricots rouges,haricots blancs,haricots noirs,flageolets,haricots en conserve
lentils|330 24 1.5 50|0.8||Linsen,Rote Linsen,Berglinsen,Belugalinsen,Tellerlinsen,Gelbe Linsen,Grüne Linsen|lentils,red lentils,green lentils,brown lentils,beluga lentils|lentilles,lentilles corail,lentilles vertes,lentilles du puy
tofu|120 12 7 2|1|packung=200,stück=200|Tofu,Räuchertofu,Seidentofu,Tempeh,Seitan|tofu,silken tofu,smoked tofu,tempeh,seitan|tofu,tofu fumé,tofu soyeux,tempeh,seitan
pasta|356 12.5 1.5 70|0.5|packung=500|Nudeln,Pasta,Spaghetti,Spaghettini,Penne,Tagliatelle,Fusilli,Rigatoni,Makkaroni,Maccheroni,Farfalle,Linguine,Orecchiette,Bandnudeln,Lasagneplatten,Lasagneblätter,Pappardelle,Fettuccine,Conchiglie,Bucatini,Eiernudeln,Hörnchennudeln,Mie-Nudeln,Mienudeln,Udon-Nudeln,Ramen-Nudeln,Suppennudeln,Vollkornnudeln|pasta,spaghetti,penne,noodles,macaroni,linguine,fettuccine,lasagna sheets,lasagne sheets,rigatoni,fusilli,tagliatelle,egg noodles,udon noodles,ramen noodles|pâtes,spaghetti,penne,tagliatelles,lasagnes,feuilles de lasagne,coquillettes,macaronis,nouilles,fusilli,rigatoni
fresh_pasta|270 10 2.5 50|0.5|packung=250|Frische Nudeln,Frische Pasta,Frische Tagliatelle,Tortellini,Ravioli,Spätzle,Schupfnudeln,Maultaschen|fresh pasta,tortellini,ravioli,spaetzle|pâtes fraîches,raviolis,tortellinis,spätzle
gnocchi|150 3.5 0.3 32|0.6|packung=500|Gnocchi,Kartoffelgnocchi|gnocchi,potato gnocchi|gnocchis,gnocchi
rice_noodles|360 6 0.6 80|0.4|packung=250|Reisnudeln,Glasnudeln|rice noodles,glass noodles,rice vermicelli|nouilles de riz,vermicelles de riz
rice|350 7 0.6 78|0.85|packung=500,beutel=125|Reis,Basmatireis,Basmati-Reis,Basmati,Jasminreis,Langkornreis,Risottoreis,Arborio,Arborioreis,Carnaroli,Milchreis,Sushireis,Vollkornreis,Parboiled-Reis,Wildreis,Rundkornreis|rice,basmati rice,basmati,jasmine rice,long-grain rice,arborio rice,risotto rice,sushi rice,brown rice,wild rice|riz,riz basmati,riz arborio,riz rond,riz complet,riz à risotto,riz thaï
couscous|356 12 1.6 70|0.75||Couscous,Bulgur,Hartweizengrieß,Grieß,Weichweizengrieß|couscous,bulgur,semolina|couscous,boulgour,semoule
quinoa|368 14 6 57|0.8||Quinoa|quinoa|quinoa
polenta|360 8 1.5 76|0.75||Polenta,Maisgrieß|polenta,cornmeal|polenta
oats|372 13.5 7 59|0.4||Haferflocken,Hafer,Zarte Haferflocken,Kernige Haferflocken|oats,rolled oats,oatmeal,porridge oats|flocons d'avoine,avoine
flour|340 10 1 70|0.55||Mehl,Weizenmehl,Weizenmehl Type 405,Weizenmehl 405,Weizenmehl 550,Dinkelmehl,Dinkelmehl 630,Vollkornmehl,Weizenvollkornmehl,Roggenmehl,Glattes Mehl|flour,all-purpose flour,plain flour,wheat flour,bread flour,whole wheat flour,spelt flour|farine,farine de blé,farine t45,farine t55,farine complète,farine d'épeautre
starch|350 0.3 0.1 86|0.6||Speisestärke,Maisstärke,Stärke,Kartoffelstärke,Mondamin|cornstarch,corn starch,cornflour,potato starch|fécule,maïzena,fécule de maïs,fécule de pomme de terre,amidon
breadcrumbs|360 12 2 72|0.45||Paniermehl,Semmelbrösel,Panko,Brösel,Croutons|breadcrumbs,bread crumbs,panko,croutons|chapelure,panko,croûtons
bread|250 8.5 1.5 48|0.3|stück=60,scheibe=40|Brot,Weißbrot,Baguette,Ciabatta,Toast,Toastbrot,Bauernbrot,Mischbrot,Brötchen,Semmel,Semmeln,Weckerl,Sauerteigbrot,Vollkornbrot,Knödelbrot,Altbackenes Brot,Brioche|bread,white bread,baguette,ciabatta,toast,bread roll,bread rolls,rolls,sourdough bread,brioche|pain,baguette,pain de mie,pain de campagne,petit pain,petits pains,brioche,pain rassis
tortilla|300 8 7 50|1|stück=40|Tortilla,Tortillas,Wraps,Wrap,Fladenbrot,Pitabrot,Pita,Naan|tortilla,tortillas,wrap,wraps,pita,pitta,flatbread,naan|tortilla,tortillas,galette de blé,pain pita,pita,naan
puff_pastry|400 5.5 25 37|1|packung=275,rolle=275|Blätterteig|puff pastry|pâte feuilletée
pastry_dough|380 6 20 45|1|packung=230,rolle=230|Mürbeteig,Quicheteig,Quiche-Teig,Tarteteig,Tarte-Teig|shortcrust pastry,pie crust,pastry|pâte brisée,pâte sablée
pizza_dough|250 7 4 45|1|packung=400,rolle=400|Pizzateig|pizza dough|pâte à pizza
sugar|400 0 0 100|0.85||Zucker,Rohrzucker,Brauner Zucker,Puderzucker,Rohrohrzucker,Kristallzucker,Feinzucker,Gelierzucker,Kandiszucker|sugar,brown sugar,icing sugar,powdered sugar,caster sugar,granulated sugar,cane sugar|sucre,sucre roux,sucre glace,cassonade,sucre en poudre,sucre semoule,sucre de canne
vanilla_sugar|400 0 0 100|0.85|packung=8|Vanillezucker,Vanillinzucker,Bourbon-Vanillezucker|vanilla sugar|sucre vanillé
vanilla|230 3 11 25|1|stück=3,stange=3|Vanilleschote,Vanilleschoten,Vanille,Vanilleextrakt,Vanillemark|vanilla,vanilla pod,vanilla bean,vanilla extract|vanille,gousse de vanille,gousses de vanille,extrait de vanille
honey|304 0.3 0 82|1.4||Honig,Akazienhonig,Blütenhonig|honey|miel
syrup|260 0 0.1 67|1.32||Ahornsirup,Sirup,Agavendicksaft,Zuckerrübensirup,Reissirup,Dattelsirup|maple syrup,agave syrup,syrup,golden syrup|sirop d'érable,sirop d'agave,sirop
jam|250 0.4 0.1 60|1.3|glas=340|Marmelade,Konfitüre,Gelee,Aprikosenkonfitüre,Johannisbeergelee,Preiselbeeren|jam,jelly,marmalade,preserves,lingonberries,cranberry sauce|confiture,gelée,marmelade
chocolate|540 6 32 50|0.6|packung=100,tafel=100|Schokolade,Zartbitterschokolade,Bitterschokolade,Kuvertüre,Vollmilchschokolade,Zartbitterkuvertüre,Schokotropfen,Schokoladenstückchen,Weiße Schokolade|chocolate,dark chocolate,milk chocolate,white chocolate,chocolate chips,bittersweet chocolate|chocolat,chocolat noir,chocolat au lait,chocolat blanc,pépites de chocolat,chocolat pâtissier
cocoa|360 20 20 11|0.45||Kakao,Kakaopulver,Backkakao|cocoa,cocoa powder|cacao,cacao en poudre
baking_powder|50 0 0 12|0.9|packung=15|Backpulver,Weinsteinbackpulver|baking powder|levure chimique
baking_soda|0 0 0 0|1.1|packung=5|Natron,Kaiser-Natron|baking soda,bicarbonate of soda|bicarbonate,bicarbonate de soude
yeast|80 12 1 6|1|würfel=42,packung=42,stück=42|Hefe,Frischhefe,Frische Hefe,Backhefe,Hefewürfel|yeast,fresh yeast|levure,levure fraîche,levure de boulanger
dry_yeast|320 40 5 30|0.7|packung=7|Trockenhefe,Instanthefe|dry yeast,instant yeast,active dry yeast|levure sèche,levure déshydratée
gelatin|340 84 0 0|0.7|blatt=1.7,packung=9|Gelatine,Blattgelatine,Gelatineblätter,Agar-Agar|gelatin,gelatine,gelatin sheets,agar|gélatine,feuilles de gélatine,agar-agar
egg|137 12.6 9.5 0.7|1|stück=55|Ei,Eier,Hühnerei,Hühnereier,Vollei,Eier Größe M,Eier Größe L|egg,eggs,large egg,large eggs,whole egg|œuf,œufs,oeuf,oeufs,œuf entier,œufs entiers
egg_yolk|330 16 29 0.5|1|stück=18|Eigelb,Eigelbe,Eidotter,Dotter|egg yolk,egg yolks,yolk,yolks|jaune d'œuf,jaunes d'œufs,jaune d'oeuf,jaunes d'oeufs,jaune,jaunes
egg_white|48 11 0.2 0.7|1|stück=35|Eiweiß,Eiklar,Eiweiße|egg white,egg whites|blanc d'œuf,blancs d'œufs,blanc d'oeuf,blancs d'oeufs,blancs
milk|64 3.3 3.5 4.8|1.03|packung=1000|Milch,Vollmilch,Frischmilch,Fettarme Milch,Hafermilch,Pflanzenmilch,Mandelmilch,Sojamilch,Haferdrink,Sojadrink,Mandeldrink|milk,whole milk,skim milk,oat milk,almond milk,soy milk|lait,lait entier,lait demi-écrémé,lait d'avoine,lait d'amande,lait de soja
buttermilk|38 3.4 0.5 4|1.03|becher=500|Buttermilch,Kefir|buttermilk,kefir|babeurre,lait ribot,kéfir
cream|292 2.4 30 3.2|1|becher=200,packung=200|Sahne,Schlagsahne,Schlagobers,Obers,Rahm,Süße Sahne,Konditorsahne|cream,heavy cream,whipping cream,double cream,heavy whipping cream|crème liquide,crème fleurette,crème entière,crème liquide entière,crème
cooking_cream|160 3 15 4|1|becher=200,packung=200|Kochsahne,Cremefine,Cuisine-Sahne,Sahne zum Kochen|cooking cream,light cream,single cream,half-and-half|crème légère,crème liquide légère,crème allégée
creme_fraiche|290 2.4 30 2.5|1|becher=150|Crème fraîche,Creme fraiche,Crème double,Creme double|crème fraîche,creme fraiche|crème fraîche,crème épaisse,crème double
sour_cream|210 2.8 20 3.5|1|becher=200|Schmand,Saure Sahne,Sauerrahm,Sour Cream|sour cream|crème aigre
yogurt|61 3.5 3.5 4.5|1.03|becher=150|Joghurt,Naturjoghurt,Jogurt,Vollmilchjoghurt,Sojajoghurt|yogurt,yoghurt,plain yogurt,natural yogurt|yaourt,yaourt nature,yogourt
ice_cream|207 3.5 11 23|0.55|packung=500,kugel=60|Vanilleeis,Speiseeis,Eiscreme,Sahneeis,Schokoladeneis,Erdbeereis|ice cream,vanilla ice cream,chocolate ice cream|glace,glace à la vanille,glace vanille,crème glacée
greek_yogurt|115 5 10 3.5|1.03|becher=150|Griechischer Joghurt,Joghurt griechischer Art,Skyr|greek yogurt,greek-style yogurt,skyr|yaourt grec,skyr
quark|110 12 5 3.5|1.05|packung=250,becher=250|Quark,Speisequark,Topfen,Schichtkäse,Hüttenkäse,Körniger Frischkäse|quark,cottage cheese|fromage blanc,faisselle,cottage cheese
low_fat_quark|67 12 0.3 4|1.05|packung=250,becher=250|Magerquark,Magertopfen|low-fat quark|fromage blanc 0%
butter|741 0.7 83 0.6|0.95|packung=250|Butter,Süßrahmbutter,Sauerrahmbutter,Kalte Butter,Weiche Butter,Butterflöckchen,Salzbutter|butter,unsalted butter,salted butter|beurre,beurre doux,beurre demi-sel,beurre mou,noix de beurre
ghee|900 0 100 0|0.9||Butterschmalz,Ghee,Geklärte Butter|ghee,clarified butter|beurre clarifié,ghee
oil|884 0 100 0|0.92|flasche=750|Öl,Olivenöl,Rapsöl,Sonnenblumenöl,Pflanzenöl,Sesamöl,Erdnussöl,Speiseöl,Kokosöl,Bratöl,Natives Olivenöl,Olivenöl extra vergine,Walnussöl,Trüffelöl,Chiliöl,Neutrales Öl|oil,olive oil,extra virgin olive oil,vegetable oil,canola oil,rapeseed oil,sunflower oil,sesame oil,peanut oil,coconut oil,neutral oil|huile,huile d'olive,huile de colza,huile de tournesol,huile végétale,huile de sésame,huile d'arachide,huile neutre,huile de coco
margarine|720 0.2 80 0.4|0.95|packung=250|Margarine,Pflanzenmargarine|margarine|margarine
lard|900 0 100 0|0.9||Schmalz,Schweineschmalz,Gänseschmalz,Entenschmalz|lard,duck fat,goose fat|saindoux,graisse de canard,graisse d'oie
parmesan|400 35 28 0|0.4|stück=30|Parmesan,Parmigiano,Parmigiano Reggiano,Grana Padano,Pecorino,Pecorino Romano,Hartkäse|parmesan,parmigiano,parmigiano reggiano,pecorino,grana padano|parmesan,pecorino,parmigiano
mozzarella|250 18 19 1|1|stück=125,kugel=125,packung=125|Mozzarella,Büffelmozzarella,Burrata,Mozzarellakugeln|mozzarella,buffalo mozzarella,burrata|mozzarella,mozzarella di bufala,burrata
cheese|360 25 28 0|0.4|scheibe=20,stück=200|Käse,Gouda,Emmentaler,Bergkäse,Gruyère,Greyerzer,Cheddar,Reibekäse,Geriebener Käse,Pizzakäse,Raclettekäse,Comté,Appenzeller,Edamer,Manchego,Butterkäse,Tilsiter,Leerdammer,Scamorza,Halloumi|cheese,cheddar,gruyere,gruyère,swiss cheese,grated cheese,shredded cheese,emmental,comte,manchego,halloumi|fromage,gruyère,comté,emmental,fromage râpé,beaufort,cantal,raclette,tomme,halloumi
feta|265 17 21 1|0.6|packung=200,stück=200|Feta,Schafskäse,Hirtenkäse,Weißkäse|feta,feta cheese|feta,fêta
cream_cheese|280 5 27 3|1|packung=200,becher=175|Frischkäse,Doppelrahmfrischkäse,Philadelphia,Kräuterfrischkäse|cream cheese,soft cheese|fromage frais,fromage à tartiner,cream cheese,saint-moret
mascarpone|435 5 44 4|1|packung=250,becher=250|Mascarpone|mascarpone|mascarpone
ricotta|150 9 11 3|1|packung=250,becher=250|Ricotta|ricotta|ricotta
goat_cheese|300 18 24 1|1|stück=100,rolle=150|Ziegenkäse,Ziegenfrischkäse,Ziegenkäserolle|goat cheese,goat's cheese,chèvre|chèvre,fromage de chèvre,bûche de chèvre
blue_cheese|350 21 29 0.5|0.6||Gorgonzola,Blauschimmelkäse,Roquefort,Bleu|blue cheese,gorgonzola,roquefort,stilton|bleu,roquefort,gorgonzola,fourme d'ambert
soft_cheese|300 20 24 0.5|1|stück=250|Camembert,Brie,Weichkäse,Reblochon,Taleggio|camembert,brie,soft-ripened cheese|camembert,brie,reblochon,munster
ground_beef|250 18 20 0|1|packung=500|Rinderhack,Rinderhackfleisch,Hackfleisch vom Rind,Hackfleisch Rind|ground beef,minced beef,beef mince|bœuf haché,viande hachée de bœuf,steak haché
ground_meat|260 17 21 0|1|packung=500|Hackfleisch,Gemischtes Hackfleisch,Hack,Gehacktes,Faschiertes,Schweinehack,Schweinehackfleisch,Lammhack,Brät,Bratwurstbrät,Mett|ground meat,minced meat,mince,ground pork,minced pork,ground lamb,sausage meat|viande hachée,haché,porc haché,chair à saucisse,agneau haché
ground_poultry|150 19 8 0|1|packung=400|Geflügelhack,Putenhack,Hähnchenhack|ground turkey,ground chicken|dinde hachée,poulet haché
beef|150 21 7 0|1||Rindfleisch,Rindergulasch,Gulasch,Gulaschfleisch,Rinderschulter,Rinderbraten,Tafelspitz,Rinderhüfte,Schmorfleisch,Beinscheibe,Rinderbacken,Ochsenbacken,Rinderbrust,Suppenfleisch,Rouladen,Rinderrouladen,Ochsenschwanz|beef,stewing beef,beef chuck,braising beef,beef brisket,beef cheeks,short ribs,oxtail|bœuf,bœuf à braiser,bœuf bourguignon,paleron,joue de bœuf,plat de côtes,queue de bœuf
steak|180 21 10 0|1|stück=250|Steak,Rumpsteak,Entrecôte,Ribeye,Rib-Eye-Steak,Rinderfilet,Filetsteak,Hüftsteak,Roastbeef,Flanksteak,Rinderlende|steak,beef steak,sirloin,ribeye,rib eye,beef tenderloin,fillet steak,flank steak,roast beef|steak,entrecôte,faux-filet,filet de bœuf,rumsteck,bavette,côte de bœuf,rôti de bœuf
veal|105 21 2 0|1||Kalbfleisch,Kalbsschnitzel,Kalb,Kalbsrücken,Kalbsschulter,Kalbsbraten,Kalbshaxe,Kalbsfilet|veal,veal cutlet,veal shank|veau,escalope de veau,blanquette,jarret de veau,rôti de veau
pork_lean|110 22 2 0|1|stück=150|Schweinefilet,Schweinelende,Schweineschnitzel,Schnitzel,Schweinemedaillons,Schweinerücken|pork tenderloin,pork loin,pork cutlet,pork chop|filet mignon de porc,escalope de porc,longe de porc
pork|200 18 14 0|1|stück=200|Schweinefleisch,Schweinenacken,Schweineschulter,Kotelett,Koteletts,Schweinebraten,Schweinekotelett,Nackensteak,Schweinegulasch,Schweinshaxe,Eisbein,Kassler,Kasseler,Spareribs|pork,pork shoulder,pork neck,pork roast,spare ribs,pulled pork|porc,échine de porc,épaule de porc,rôti de porc,côte de porc,travers de porc
pork_belly|280 15 24 0|1||Schweinebauch,Bauchfleisch,Schweinebauchscheiben|pork belly|poitrine de porc
bacon|350 15 32 0|1|scheibe=10,packung=125|Speck,Bacon,Frühstücksspeck,Speckwürfel,Durchwachsener Speck,Bauchspeck,Räucherspeck,Pancetta,Guanciale,Lardo|bacon,pancetta,guanciale,bacon slices,streaky bacon|lardons,poitrine fumée,pancetta,guanciale,bacon,lardons fumés
ham|110 19 3 1|1|scheibe=25,packung=150|Kochschinken,Schinken,Hinterschinken,Schinkenwürfel,Formschinken|ham,cooked ham|jambon,jambon blanc,dés de jambon
cured_ham|250 27 16 0|1|scheibe=15,packung=80|Rohschinken,Parmaschinken,Serranoschinken,Serrano,Prosciutto,Schwarzwälder Schinken,Coppa,Bresaola|prosciutto,parma ham,serrano ham,cured ham,bresaola|jambon cru,jambon de parme,jambon serrano,jambon de bayonne,coppa
sausage|290 13 26 1|1|stück=100|Wurst,Bratwurst,Bratwürste,Würstchen,Wiener,Wiener Würstchen,Frankfurter,Weißwurst,Salsiccia,Salsicce,Mettwurst,Leberkäse,Fleischwurst,Merguez,Rauchwurst,Krakauer,Cabanossi,Debreziner,Pinkel,Grützwurst|sausage,sausages,bratwurst,hot dogs,frankfurters,italian sausage,merguez|saucisse,saucisses,saucisse de toulouse,merguez,saucisse de strasbourg,knacki
salami|420 22 36 1|1|scheibe=5|Salami,Chorizo,Peperoniwurst,Paprikawurst,Sobrasada|salami,chorizo,pepperoni|salami,chorizo,saucisson,saucisson sec
chicken_breast|110 23 1.5 0|1|stück=150|Hähnchenbrust,Hähnchenbrustfilet,Hähnchenbrustfilets,Hühnerbrust,Hühnerbrustfilet,Hähnchenfilet,Hähnchenfilets,Putenbrust,Putenbrustfilet,Putenfilet,Putenschnitzel,Hähnchenschnitzel,Hähnchenbrustfilet ohne Haut|chicken breast,chicken breasts,chicken fillet,chicken fillets,turkey breast,turkey cutlet,boneless chicken|blanc de poulet,blancs de poulet,filet de poulet,filets de poulet,escalope de dinde,escalopes de poulet,suprême de volaille
chicken|170 16 11 0|1|stück=250|Hähnchen,Huhn,Hühnchen,Hähnchenschenkel,Hähnchenkeule,Hähnchenkeulen,Hühnerkeule,Hühnerkeulen,Hähnchenoberkeule,Hähnchenoberkeulen,Hähnchenunterschenkel,Poularde,Maishähnchen,Suppenhuhn,Hähnchenflügel,Chicken Wings,Hähnchenteile,Hähnchenfleisch,Putenkeule,Pute,Putenfleisch|chicken,chicken thighs,chicken thigh,chicken legs,chicken drumsticks,chicken wings,whole chicken,turkey,chicken meat|poulet,cuisses de poulet,cuisse de poulet,pilons de poulet,ailes de poulet,poulet entier,haut de cuisse,hauts de cuisse,dinde,volaille
duck|240 19 18 0|1|stück=300|Ente,Entenbrust,Entenbrüste,Entenkeule,Entenkeulen,Gans,Gänsekeule,Gänsebrust|duck,duck breast,duck breasts,duck legs,goose|canard,magret de canard,magrets de canard,cuisses de canard,oie
lamb|230 18 17 0|1|stück=100|Lamm,Lammfleisch,Lammkeule,Lammschulter,Lammkoteletts,Lammkotelett,Lammrücken,Lammlachse,Lammhaxe,Lammfilet|lamb,lamb leg,leg of lamb,lamb shoulder,lamb chops,lamb rack,lamb shanks|agneau,gigot d'agneau,épaule d'agneau,côtelettes d'agneau,carré d'agneau,souris d'agneau
game|120 22 3 0|1||Wild,Reh,Rehrücken,Rehkeule,Hirsch,Hirschgulasch,Wildschwein,Wildgulasch,Kaninchen,Hase|venison,game,rabbit,wild boar|gibier,chevreuil,cerf,sanglier,lapin,lièvre
liver|135 20 4 4|1||Leber,Kalbsleber,Hühnerleber,Geflügelleber|liver,chicken livers,calf's liver|foie,foies de volaille,foie de veau
fish|85 18 1 0|1|stück=150|Fisch,Fischfilet,Fischfilets,Kabeljau,Kabeljaufilet,Seelachs,Seelachsfilet,Dorsch,Zander,Zanderfilet,Pangasius,Rotbarsch,Scholle,Seehecht,Barsch,Dorade,Doraden,Wolfsbarsch,Loup de Mer,Forelle,Forellen,Forellenfilet,Saibling,Heilbutt,Schellfisch,Seeteufel,Tilapia,Weißfisch|fish,fish fillet,fish fillets,cod,cod fillet,pollock,haddock,white fish,trout,sea bass,sea bream,halibut,hake,monkfish,tilapia|poisson,filet de poisson,cabillaud,dos de cabillaud,colin,lieu,merlu,truite,dorade,bar,loup,lotte,églefin,sandre,flétan
salmon|200 20 13 0|1|stück=125|Lachs,Lachsfilet,Lachsfilets,Lachsforelle,Makrele,Makrelen,Thunfischsteak,Hering,Sardinen,Saibling|salmon,salmon fillet,salmon fillets,mackerel,tuna steak,herring,sardines|saumon,pavé de saumon,pavés de saumon,filet de saumon,maquereau,thon frais,hareng,sardines
smoked_salmon|180 23 9 0|1|scheibe=15,packung=100|Räucherlachs,Graved Lachs,Stremellachs,Räucherforelle,Geräucherte Makrele|smoked salmon,gravlax,smoked trout,smoked mackerel|saumon fumé,truite fumée,gravlax
tuna|110 25 1 0|1|dose=150|Thunfisch,Thunfisch in Wasser,Thunfisch aus der Dose,Thunfischdose|tuna,canned tuna,tinned tuna|thon,thon en boîte,thon au naturel
anchovies|130 20 5 0|1|stück=4,dose=50,glas=50|Sardellen,Sardellenfilets,Anchovis|anchovies,anchovy fillets|anchois,filets d'anchois
shrimp|85 19 1 0|1|stück=15,packung=200|Garnelen,Garnele,Shrimps,Krabben,Scampi,Gambas,Riesengarnelen,Crevetten,Nordseekrabben,Flusskrebse|shrimp,shrimps,prawns,prawn,king prawns,scampi|crevettes,crevette,gambas,langoustines,scampis
mussels|30 4.5 0.8 1.2|1|packung=1000|Miesmuscheln,Muscheln,Venusmuscheln,Vongole,Jakobsmuscheln|mussels,clams,scallops|moules,palourdes,coques,noix de saint-jacques,saint-jacques
squid|80 16 1 1|1||Tintenfisch,Tintenfischringe,Calamari,Kalmar,Pulpo,Oktopus,Sepia|squid,calamari,octopus,cuttlefish|calamars,calamar,poulpe,seiche,encornets
almonds|590 22 52 6|0.6|handvoll=25|Mandeln,Mandel,Gemahlene Mandeln,Mandelblättchen,Mandelstifte,Mandelmehl|almonds,almond,ground almonds,flaked almonds,slivered almonds,almond flour|amandes,amande,poudre d'amandes,amandes effilées,poudre d'amande
walnuts|670 15 65 7|0.5|handvoll=25|Walnüsse,Walnuss,Walnusskerne,Pekannüsse,Pekannuss,Nüsse,Nusskerne,Gemischte Nüsse,Macadamianüsse,Paranüsse|walnuts,walnut,pecans,pecan nuts,nuts,mixed nuts,macadamia nuts|noix,cerneaux de noix,noix de pécan,fruits à coque,noix de macadamia
hazelnuts|650 14 61 10|0.6|handvoll=25|Haselnüsse,Haselnuss,Haselnusskerne,Gemahlene Haselnüsse|hazelnuts,hazelnut,ground hazelnuts|noisettes,noisette,poudre de noisettes
pine_nuts|680 14 68 4|0.6||Pinienkerne|pine nuts,pine kernels|pignons,pignons de pin
cashews|570 18 44 26|0.6|handvoll=25|Cashewkerne,Cashews,Cashewnüsse,Pistazien|cashews,cashew nuts,pistachios|noix de cajou,cajou,pistaches
peanuts|600 25 49 12|0.6|handvoll=25|Erdnüsse,Erdnuss,Erdnusskerne|peanuts,peanut|cacahuètes,arachides
peanut_butter|610 25 50 14|1.05||Erdnussbutter,Erdnussmus,Mandelmus,Cashewmus|peanut butter,almond butter|beurre de cacahuète,beurre de cacahuètes,purée d'amandes
seeds|580 25 48 10|0.6||Sonnenblumenkerne,Kürbiskerne,Sesam,Sesamsaat,Leinsamen,Chiasamen,Mohn,Hanfsamen|sunflower seeds,pumpkin seeds,sesame,sesame seeds,flaxseeds,chia seeds,poppy seeds|graines de tournesol,graines de courge,sésame,graines de sésame,graines de lin,graines de chia,pavot
tahini|600 17 54 10|1.05||Tahin,Tahini,Sesampaste,Sesammus|tahini,sesame paste|tahini,tahin,purée de sésame
coconut_milk|190 2 19 3|1|dose=400|Kokosmilch,Kokosnussmilch,Kokoscreme,Kokossahne|coconut milk,coconut cream|lait de coco,crème de coco
coconut|660 6 62 7|0.35||Kokosraspeln,Kokosflocken,Kokosnuss|desiccated coconut,shredded coconut,coconut flakes|noix de coco râpée,coco râpée,noix de coco
raisins|300 2.5 0.5 68|0.65|handvoll=30|Rosinen,Sultaninen,Korinthen,Getrocknete Cranberries,Cranberries|raisins,sultanas,currants,dried cranberries|raisins secs,raisins de corinthe,cranberries séchées
dried_fruit|260 2.5 0.5 60|0.65|stück=10|Datteln,Getrocknete Feigen,Getrocknete Aprikosen,Trockenpflaumen,Backpflaumen,Softaprikosen,Trockenfrüchte|dates,dried figs,dried apricots,prunes,dried fruit|dattes,figues sèches,abricots secs,pruneaux,fruits secs
lemon|35 0.7 0.3 3|1|stück=100|Zitrone,Zitronen,Bio-Zitrone,Unbehandelte Zitrone|lemon,lemons|citron,citrons,citron jaune
lime|30 0.7 0.2 8|1|stück=60|Limette,Limetten,Limone,Limonen|lime,limes|citron vert,citrons verts
zest|50 1.5 0.3 5|0.4|stück=2|Zitronenabrieb,Zitronenschale,Abrieb,Orangenabrieb,Orangenschale,Limettenabrieb,Limettenschale,Schale|lemon zest,orange zest,lime zest,zest|zeste de citron,zeste d'orange,zeste de citron vert,zeste,zestes
lemon_juice|22 0.4 0.2 2.4|1||Zitronensaft,Limettensaft,Saft einer Zitrone,Saft einer Limette|lemon juice,lime juice|jus de citron,jus de citron vert
orange|47 1 0.2 9|1|stück=200|Orange,Orangen,Mandarine,Mandarinen,Clementine,Clementinen,Blutorange,Grapefruit|orange,oranges,mandarin,clementine,clementines,grapefruit|orange,oranges,mandarine,clémentine,clémentines,pamplemousse
juice|45 0.6 0.2 10|1||Orangensaft,Apfelsaft,Saft,Traubensaft,Fruchtsaft,Granatapfelsaft,Cranberrysaft|orange juice,apple juice,juice,grape juice|jus d'orange,jus de pomme,jus,jus de raisin
apple|54 0.3 0.2 12|1|stück=150|Apfel,Äpfel,Säuerliche Äpfel,Boskop|apple,apples|pomme,pommes
banana|93 1.1 0.3 20|1|stück=120|Banane,Bananen|banana,bananas|banane,bananes
pear|55 0.4 0.1 12|1|stück=170|Birne,Birnen,Quitte,Quitten|pear,pears,quince|poire,poires,coing
berries|40 1 0.5 7|0.6|handvoll=50,packung=250,schale=250|Beeren,Erdbeeren,Himbeeren,Heidelbeeren,Blaubeeren,Johannisbeeren,Brombeeren,Beerenmischung,Tiefkühlbeeren,Kirschen,Sauerkirschen,Rhabarber|berries,strawberries,raspberries,blueberries,blackberries,redcurrants,mixed berries,cherries,rhubarb|fruits rouges,fraises,framboises,myrtilles,mûres,groseilles,cerises,rhubarbe
stone_fruit|45 0.8 0.1 10|1|stück=120|Pfirsich,Pfirsiche,Nektarine,Nektarinen,Aprikose,Aprikosen,Marille,Marillen,Pflaume,Pflaumen,Zwetschgen,Zwetschken,Mirabellen,Feige,Feigen,Kiwi,Kiwis|peach,peaches,nectarine,nectarines,apricot,apricots,plum,plums,fig,figs,kiwi|pêche,pêches,nectarine,abricot,abricots,prune,prunes,mirabelles,figue,figues,kiwi
tropical_fruit|62 0.6 0.3 14|1|stück=300|Mango,Mangos,Ananas,Papaya,Granatapfel,Granatapfelkerne,Melone,Wassermelone,Honigmelone,Weintrauben,Trauben|mango,mangoes,pineapple,papaya,pomegranate,pomegranate seeds,melon,watermelon,grapes|mangue,ananas,papaye,grenade,melon,pastèque,raisin,raisins
herbs|40 3 0.6 4|0.25|bund=30,zweig=1,stück=1,handvoll=15,topf=30|Kräuter,Frische Kräuter,Petersilie,Glatte Petersilie,Krause Petersilie,Schnittlauch,Basilikum,Basilikumblätter,Koriander,Koriandergrün,Dill,Minze,Pfefferminze,Thymian,Rosmarin,Salbei,Oregano,Majoran,Estragon,Kerbel,Liebstöckel,Bärlauch,Zitronengras,Kresse,Gartenkresse,Thymianzweige,Thymianzweig,Rosmarinzweige,Rosmarinzweig,Salbeiblätter,Minzblätter,Petersilienblätter,Korianderblätter|herbs,fresh herbs,parsley,flat-leaf parsley,chives,basil,basil leaves,cilantro,coriander,dill,mint,thyme,rosemary,sage,oregano,marjoram,tarragon,chervil,lemongrass,cress,bouquet garni,thyme sprigs,rosemary sprigs,sage leaves,mint leaves|bouquet garni,herbes,fines herbes,persil,persil plat,ciboulette,basilic,coriandre,aneth,menthe,thym,romarin,sauge,origan,marjolaine,estragon,cerfeuil,citronnelle,cresson
bay_leaf|313 7.6 8.4 48|0.2|blatt=0.2,stück=0.2|Lorbeerblatt,Lorbeerblätter,Lorbeer,Kaffirlimettenblätter,Limettenblätter|bay leaf,bay leaves,kaffir lime leaves|laurier,feuille de laurier,feuilles de laurier
spices|300 12 10 35|0.5|stück=1,stange=3|Gewürze,Paprikapulver,Paprika edelsüß,Paprika rosenscharf,Geräuchertes Paprikapulver,Currypulver,Curry,Kreuzkümmel,Cumin,Kümmel,Zimt,Zimtstange,Zimtstangen,Muskat,Muskatnuss,Chiliflocken,Chilipulver,Cayennepfeffer,Kurkuma,Koriandersamen,Garam Masala,Ras el Hanout,Nelken,Gewürznelken,Sternanis,Kardamom,Fenchelsamen,Senfsaat,Senfkörner,Ingwerpulver,Knoblauchpulver,Zwiebelpulver,Getrockneter Oregano,Getrockneter Thymian,Kräuter der Provence,Italienische Kräuter,Wacholderbeeren,Pimentkörner,Safran,Sumach,Za'atar,Lebkuchengewürz,Fünf-Gewürze-Pulver|spices,paprika,smoked paprika,curry powder,cumin,ground cumin,caraway,cinnamon,cinnamon stick,nutmeg,chili flakes,red pepper flakes,chili powder,cayenne,cayenne pepper,turmeric,coriander seeds,garam masala,cloves,star anise,cardamom,fennel seeds,mustard seeds,ground ginger,garlic powder,onion powder,dried oregano,dried thyme,italian seasoning,herbes de provence,juniper berries,allspice,saffron,sumac,za'atar|épices,paprika,paprika fumé,curry,cumin,carvi,cannelle,bâton de cannelle,muscade,noix de muscade,piment d'espelette,flocons de piment,piment de cayenne,curcuma,graines de coriandre,clous de girofle,clou de girofle,anis étoilé,badiane,cardamome,graines de fenouil,graines de moutarde,gingembre en poudre,ail en poudre,herbes de provence,baies de genièvre,safran,quatre-épices,ras el hanout,sumac
pepper|250 10 3 40|0.5||Pfeffer,Schwarzer Pfeffer,Weißer Pfeffer,Pfefferkörner,Bunter Pfeffer,Pfeffer aus der Mühle,Grüner Pfeffer|pepper,black pepper,white pepper,peppercorns,ground pepper|poivre,poivre noir,poivre blanc,poivre du moulin,grains de poivre
salt|0 0 0 0|1.2||Salz,Meersalz,Fleur de Sel,Salzflocken,Jodsalz,Grobes Salz,Steinsalz,Kräutersalz,Selleriesalz|salt,sea salt,kosher salt,flaky salt,table salt|sel,fleur de sel,sel fin,gros sel,sel de mer
water|0 0 0 0|1||Wasser,Eiswasser,Mineralwasser,Eiswürfel,Kochwasser,Nudelwasser,Lauwarmes Wasser,Kaltes Wasser,Heißes Wasser,Sprudelwasser|water,ice,ice water,ice cubes,cold water,warm water,hot water|eau,eau froide,eau chaude,glaçons,eau tiède,eau gazeuse
vinegar|20 0 0 0.6|1|flasche=500|Essig,Weißweinessig,Rotweinessig,Apfelessig,Reisessig,Sherryessig,Kräuteressig,Branntweinessig,Obstessig,Himbeeressig|vinegar,white wine vinegar,red wine vinegar,apple cider vinegar,cider vinegar,rice vinegar,sherry vinegar|vinaigre,vinaigre de vin,vinaigre de cidre,vinaigre de riz,vinaigre de xérès
balsamic|100 0.5 0 22|1.1||Balsamico,Aceto balsamico,Balsamicoessig,Balsamessig,Balsamico-Creme,Balsamicocreme|balsamic vinegar,balsamic,balsamic glaze|vinaigre balsamique,balsamique,crème de balsamique
mustard|90 6 5 4|1.05|glas=200,tube=200|Senf,Dijonsenf,Dijon-Senf,Körniger Senf,Mittelscharfer Senf,Süßer Senf,Estragonsenf|mustard,dijon mustard,wholegrain mustard,yellow mustard|moutarde,moutarde de dijon,moutarde à l'ancienne
soy_sauce|60 8 0 6|1.15|flasche=150|Sojasauce,Sojasoße,Helle Sojasauce,Dunkle Sojasauce,Shoyu,Tamari|soy sauce,light soy sauce,dark soy sauce,tamari|sauce soja,sauce soja sucrée,tamari
fish_sauce|35 5 0 3.6|1.2||Fischsauce,Fischsoße|fish sauce|sauce poisson,nuoc-mâm,nuoc mam
asian_sauce|200 3 3 40|1.2||Hoisinsauce,Hoisin-Sauce,Austernsauce,Teriyakisauce,Teriyaki-Sauce,Süßsauer-Sauce,Süße Chilisauce,Mirin|hoisin sauce,oyster sauce,teriyaki sauce,sweet chili sauce,mirin|sauce hoisin,sauce d'huître,sauce teriyaki,sauce chili douce,mirin
hot_sauce|60 2 2 8|1.1||Sambal Oelek,Sambal,Harissa,Sriracha,Chilisauce,Tabasco,Chilipaste,Gochujang|sambal oelek,harissa,sriracha,hot sauce,chili sauce,tabasco,chili paste,gochujang|sambal,harissa,sriracha,sauce piquante,tabasco,pâte de piment
curry_paste|120 2 8 10|1.1|glas=110|Currypaste,Rote Currypaste,Grüne Currypaste,Gelbe Currypaste,Massaman-Currypaste,Miso,Misopaste|curry paste,red curry paste,green curry paste,yellow curry paste,miso,miso paste|pâte de curry,pâte de curry rouge,pâte de curry vert,miso,pâte miso
ketchup|110 1.2 0.2 25|1.1||Ketchup,Tomatenketchup,Barbecuesauce,BBQ-Sauce,Grillsauce,Chutney,Mangochutney|ketchup,barbecue sauce,bbq sauce,chutney,mango chutney|ketchup,sauce barbecue,chutney
worcester|80 0 0 19|1.1||Worcestershiresauce,Worcestersauce,Worcester-Sauce,Maggi,Würze,Speisewürze|worcestershire sauce|sauce worcestershire
mayonnaise|700 1 75 3|0.95|glas=250,tube=250|Mayonnaise,Mayo,Remoulade,Aioli|mayonnaise,mayo,aioli,remoulade|mayonnaise,aïoli,rémoulade
pesto|450 5 45 5|1|glas=190|Pesto,Pesto Genovese,Basilikumpesto,Rotes Pesto,Bärlauchpesto|pesto,basil pesto,red pesto|pesto,pistou,pesto rouge
broth|5 0.5 0.2 0.5|1|packung=1000,glas=400|Brühe,Gemüsebrühe,Hühnerbrühe,Rinderbrühe,Fleischbrühe,Geflügelbrühe,Fond,Kalbsfond,Rinderfond,Geflügelfond,Fischfond,Wildfond,Gemüsefond,Bouillon,Hühnersuppe,Knochenbrühe|broth,stock,chicken stock,vegetable stock,beef stock,chicken broth,vegetable broth,beef broth,fish stock,veal stock,bone broth|bouillon,fond,fond de veau,fond blanc,bouillon de légumes,bouillon de volaille,bouillon de bœuf,fumet de poisson,fond de volaille
stock_cube|250 10 15 20|0.8|würfel=10,stück=10|Brühwürfel,Gemüsebrühwürfel,Hühnerbrühwürfel,Fleischbrühwürfel,Instantbrühe,Gekörnte Brühe,Brühpulver,Suppenwürze,Gemüsebrühpulver,Fondpulver|stock cube,stock cubes,bouillon cube,bouillon cubes,bouillon powder,stock powder|cube de bouillon,cubes de bouillon,bouillon cube,bouillon en poudre
wine|80 0.1 0 2.5|1|flasche=750,glas=150|Wein,Weißwein,Rotwein,Weisswein,Trockener Weißwein,Trockener Rotwein,Roséwein,Sekt,Prosecco,Champagner,Cidre,Apfelwein|wine,white wine,red wine,dry white wine,dry red wine,rosé,sparkling wine,cider|vin,vin blanc,vin rouge,vin blanc sec,rosé,champagne,cidre,vin mousseux
fortified_wine|150 0.2 0 12|1|flasche=750|Sherry,Portwein,Madeira,Marsala,Vermouth,Wermut,Noilly Prat,Reiswein,Sake,Shaoxing-Wein|sherry,port,madeira,marsala,vermouth,rice wine,sake,shaoxing wine|xérès,porto,madère,marsala,vermouth,vin de riz,saké
beer|43 0.5 0 3.5|1|flasche=500,dose=500|Bier,Dunkles Bier,Helles,Malzbier,Pils,Weizenbier,Stout,Guinness|beer,dark beer,lager,ale,stout|bière,bière brune,bière blonde
spirits|230 0 0 0|0.95||Cognac,Brandy,Weinbrand,Rum,Grand Marnier,Cointreau,Schnaps,Obstbrand,Kirschwasser,Calvados,Whisky,Whiskey,Wodka,Gin,Amaretto,Likör,Orangenlikör|cognac,brandy,rum,whisky,whiskey,vodka,gin,grand marnier,amaretto,liqueur|cognac,armagnac,rhum,calvados,whisky,vodka,gin,grand marnier,amaretto,liqueur,eau-de-vie,kirsch
coffee|2 0.1 0 0|1||Kaffee,Espresso,Tee,Schwarzer Tee,Grüner Tee|coffee,espresso,tea,black tea,green tea|café,expresso,thé,thé noir,thé vert
"""#
    // swiftlint:enable line_length
}
