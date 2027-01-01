//
//  KitchenCourseKind.swift
//  BakePlannerCore
//
//  The courses of a classic menu, in the order they are served. The
//  composer offers them as names for a course and as courses to add; a new
//  course goes where its kind belongs (KitchenMenuDraft.addCourse(_:)).
//  The words live in the apps' catalogs.
//

import Foundation

public enum KitchenCourseKind: String, CaseIterable, Codable, Sendable {
    case aperitif
    case amuseBouche
    case starter
    case soup
    case salad
    case fish
    case intermediate
    case sorbet
    case main
    case cheese
    case preDessert
    case dessert
    case petitFours

    /// The place in the menu, from 0.
    public var order: Int { Self.allCases.firstIndex(of: self) ?? 0 }
}
