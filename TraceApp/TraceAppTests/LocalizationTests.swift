//
//  LocalizationTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Foundation
import Testing
import TraceiOS
@testable import TraceApp

struct LocalizationTests {

    @Test(arguments: [Bundle(for: TextCaptureViewModel.self), Bundle(for: RootViewModel.self)])
    func localizedStrings_haveKeysAndValuesForAllSupportedLocalizations(bundle: Bundle) throws {
        try assertLocalizedKeyAndValuesExist(in: bundle, "Localizable")
    }
}
