//
//  TraceView+TestHelpers.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI
import TraceiOS
import ViewInspector

extension TraceView {
    func callOnAppear() throws {
        try inspect().image().callOnAppear()
    }

    func shownImage() throws -> Image {
        try inspect().image().actualImage()
    }
}
