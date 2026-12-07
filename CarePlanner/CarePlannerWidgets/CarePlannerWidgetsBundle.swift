//
//  CarePlannerWidgetsBundle.swift
//  CarePlannerWidgets
//
//  The extension holds the widget of what runs out soon.
//

import SwiftUI
import WidgetKit

@main
struct CarePlannerWidgetsBundle: WidgetBundle {
    var body: some Widget {
        CareExpiryWidget()
    }
}
