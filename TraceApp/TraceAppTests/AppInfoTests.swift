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

    @Test
    func app_declaresSupportForOnlyOneWindow() throws {
        let sceneManifest = try #require(Bundle.main.object(forInfoDictionaryKey: "UIApplicationSceneManifest") as? [String: Any])

        #expect(sceneManifest["UIApplicationSupportsMultipleScenes"] as? Bool == false)
    }
}
