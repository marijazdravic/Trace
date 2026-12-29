//
//  LocalizationTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Foundation
import Testing
import TraceCore
import TraceiOS
@testable import TraceApp

struct LocalizationTests {
    private nonisolated static let bundles = [
        Bundle(for: TextCaptureViewModel.self),
        Bundle(for: CameraView.Coordinator.self),
        Bundle(for: RootViewModel.self)
    ]

    @Test
    func bundles_belongToDifferentModules() {
        #expect(Set(Self.bundles).count == Self.bundles.count)
    }

    @Test(arguments: bundles)
    func localizedStrings_haveKeysAndValuesForAllSupportedLocalizations(bundle: Bundle) throws {
        try assertLocalizedKeyAndValuesExist(in: bundle, "Localizable")
    }
}
