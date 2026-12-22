//
//  AppInfoTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing

struct AppInfoTests {

    @Test
    func app_declaresWhyItUsesTheCamera() {
        let description = Bundle.main.object(forInfoDictionaryKey: "NSCameraUsageDescription") as? String

        #expect(description?.isEmpty == false)
    }
}
