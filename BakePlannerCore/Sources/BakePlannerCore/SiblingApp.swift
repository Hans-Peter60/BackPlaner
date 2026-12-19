//
//  SiblingApp.swift
//  BakePlannerCore
//

import Foundation

/// The three apps of the family. Each one points to the other two in its
/// settings – and only to those the person does not have yet.
public enum SiblingApp: String, CaseIterable, Sendable {
    case bakePlanner
    case cookPlanner
    case cremePlanner

    /// The name as the stores show it; not translated.
    public var name: String {
        switch self {
        case .bakePlanner: return "BakePlanner"
        case .cookPlanner: return "CookPlanner"
        case .cremePlanner: return "CremePlanner"
        }
    }

    /// The URL scheme the iPhone app registers; asking whether it can be
    /// opened tells whether the app is installed.
    public var urlScheme: String {
        switch self {
        case .bakePlanner: return "bakeplanner"
        case .cookPlanner: return "cookplanner"
        case .cremePlanner: return "cremeplanner"
        }
    }

    /// The Android app's package (CremePlanner is CarePlanner inside).
    public var androidPackage: String {
        switch self {
        case .bakePlanner: return "de.hpm64625.bakeplanner"
        case .cookPlanner: return "de.hpm64625.cookplanner"
        case .cremePlanner: return "de.hpm64625.careplanner"
        }
    }

    /// The app's page on the website, which leads on to the stores – so the
    /// entry works on both platforms and before an app is in a store.
    public var page: URL {
        page(for: HelpLinks.languageCode)
    }

    public func page(for languageCode: String) -> URL {
        switch self {
        case .bakePlanner: return URL(string: "\(HelpLinks.site)index.html#\(languageCode)")!
        case .cookPlanner: return HelpLinks.cookPlannerSupport(for: languageCode)
        case .cremePlanner: return HelpLinks.cremePlannerSupport(for: languageCode)
        }
    }

    /// The SF Symbol beside the entry on the iPhone.
    public var symbol: String {
        switch self {
        case .bakePlanner: return "oven"
        case .cookPlanner: return "frying.pan"
        case .cremePlanner: return "flask"
        }
    }

    /// The other apps an app suggests: never itself, and none the person
    /// already has. Kept in the family's order.
    public func suggestions(isInstalled: (SiblingApp) -> Bool) -> [SiblingApp] {
        SiblingApp.allCases.filter { $0 != self && !isInstalled($0) }
    }
}
