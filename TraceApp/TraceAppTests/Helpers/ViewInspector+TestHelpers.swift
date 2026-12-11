//
//  ViewInspector+TestHelpers.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import ViewInspector

extension View {
    func text(withId identifier: String) throws -> String {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).text().string()
    }

    func tapButton(withId identifier: String) throws {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).button().tap()
    }
}
