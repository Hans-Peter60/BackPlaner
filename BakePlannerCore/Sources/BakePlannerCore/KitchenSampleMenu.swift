//
//  KitchenSampleMenu.swift
//  BakePlannerCore
//
//  The example menu in five courses, put together from the example dishes
//  the way the composer does it (KitchenMenuDraft, KitchenMenu): the salad
//  of the spaghetti as the starter, the pumpkin soup, the salmon with its
//  lemon butter as the fish course, the chicken as the main course and the
//  apple wedges as the dessert. It carries its recipe, so a copy taken as
//  a template opens in the composer. Its words come in the app's language
//  like the dishes'.
//

import Foundation

extension KitchenSampleDishes {

    public static let menuID = "sample-menu"

    /// The examples a new cook finds in the list: the dishes, then the
    /// menu made of them, in `languageCode` (German for any other). Put
    /// together once per language; the lists ask on every drawing.
    public static func examples(languageCode: String?) -> [KitchenDish] {
        switch languageCode {
        case "en": return englishExamples
        case "fr": return frenchExamples
        default: return germanExamples
        }
    }

    private static let germanExamples = makeExamples(languageCode: nil)
    private static let englishExamples = makeExamples(languageCode: "en")
    private static let frenchExamples = makeExamples(languageCode: "fr")

    private static func makeExamples(languageCode: String?) -> [KitchenDish] {
        let dishes = all(languageCode: languageCode)
        guard let menu = menu(from: dishes, languageCode: languageCode) else { return dishes }
        return dishes + [menu]
    }

    /// The courses: whole dishes, or components of one, with the minutes
    /// the guests eat before the next course is plated.
    static let menuRecipe = KitchenMenuRecipe(courses: [
        .init(dishID: "", parts: [KitchenComponentRef(dishID: spaghetti.id, component: "Salat")],
              kind: KitchenCourseKind.starter.rawValue, label: "", gapAfterMinutes: 15),
        .init(dishID: kuerbissuppe.id, parts: [], kind: KitchenCourseKind.soup.rawValue, label: "", gapAfterMinutes: 15),
        .init(dishID: "", parts: [KitchenComponentRef(dishID: lachs.id, component: "Lachs"),
                                  KitchenComponentRef(dishID: lachs.id, component: "Zitronenbutter")],
              kind: KitchenCourseKind.fish.rawValue, label: "", gapAfterMinutes: 20),
        .init(dishID: haehnchen.id, parts: [], kind: KitchenCourseKind.main.rawValue, label: "", gapAfterMinutes: 25),
        .init(dishID: apfelspalten.id, parts: [], kind: KitchenCourseKind.dessert.rawValue, label: "", gapAfterMinutes: 0),
    ])

    /// The menu from `dishes` (the examples in one language); the
    /// components it names are looked up in German and taken as they are
    /// called in that language. Nil only if an example lost a component.
    static func menu(from dishes: [KitchenDish], languageCode: String?) -> KitchenDish? {
        let words = MenuWords(languageCode: languageCode)
        // The recipe names components in German; in another language the
        // same components carry their translated names.
        var recipe = menuRecipe
        if words.language != nil {
            recipe.courses = recipe.courses.map { course in
                var course = course
                course.parts = course.parts.map { KitchenComponentRef(dishID: $0.dishID, component: words.component($0.component)) }
                return course
            }
        }
        let draft = KitchenMenuDraft.reopened(recipe) { id in dishes.first { $0.id == id } }.draft
        guard let courses = draft.menuCourses(label: { index in
            draft.courses[index].kind.map(words.kind) ?? ""
        }, dish: { id in dishes.first { $0.id == id } }, plateTitle: words.plate) else { return nil }
        var menu = KitchenMenu.combined(name: words.name, courses: courses, id: menuID, serveTitle: words.serve)
        menu.source = .sample
        menu.createdAt = nil
        menu.menu = recipe
        return menu
    }

    /// The menu's own words in the three languages; the app says the same
    /// in its catalog ("%@ servieren", the course kinds).
    struct MenuWords {
        let language: KeyPath<Translation, String>?

        init(languageCode: String?) {
            switch languageCode {
            case "en": language = \.en
            case "fr": language = \.fr
            default: language = nil
            }
        }

        private func text(_ german: String, _ en: String, _ fr: String) -> String {
            guard let language else { return german }
            return Translation(en, fr)[keyPath: language]
        }

        func component(_ german: String) -> String {
            guard let language else { return german }
            return translations[german]?[keyPath: language] ?? german
        }

        var name: String {
            text("Festliches Menü in fünf Gängen", "Festive five-course menu", "Menu de fête en cinq services")
        }

        func kind(_ kind: KitchenCourseKind) -> String {
            switch kind {
            case .starter: return text("Vorspeise", "Starter", "Entrée")
            case .soup: return text("Suppe", "Soup", "Potage")
            case .fish: return text("Fischgang", "Fish course", "Poisson")
            case .main: return text("Hauptgang", "Main course", "Plat principal")
            case .dessert: return text("Dessert", "Dessert", "Dessert")
            default: return ""
            }
        }

        func serve(_ course: String) -> String {
            text("\(course) servieren", "Serve \(course)", "Servir \(course)")
        }

        func plate(_ course: String) -> String {
            text("\(course) anrichten", "Plate \(course)", "Dresser \(course)")
        }
    }
}
