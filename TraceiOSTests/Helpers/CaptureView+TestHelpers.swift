//
//  CaptureView+TestHelpers.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 16.12.2026..
//

import TraceiOS
import ViewInspector

extension CaptureView {
    func option(withId identifier: String) throws -> InspectableView<ViewType.Button> {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).button()
    }
}
