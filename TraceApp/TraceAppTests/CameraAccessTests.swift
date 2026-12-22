//
//  CameraAccessTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import AVFoundation
import Testing
@testable import TraceApp

struct CameraAccessTests {

    @Test(arguments: [
        (AVAuthorizationStatus.authorized, CameraAccess.authorized),
        (.notDetermined, .notDetermined),
        (.denied, .denied),
        (.restricted, .denied)
    ])
    func access_followsTheAuthorizationWhenTheDeviceHasACamera(
        authorization: AVAuthorizationStatus,
        expectedAccess: CameraAccess
    ) {
        let access = CameraAccess(isCameraAvailable: true, authorization: authorization)

        #expect(access == expectedAccess)
    }

    @Test(arguments: [AVAuthorizationStatus.authorized, .notDetermined, .denied, .restricted])
    func access_isUnavailableWithoutACamera(authorization: AVAuthorizationStatus) {
        let access = CameraAccess(isCameraAvailable: false, authorization: authorization)

        #expect(access == .unavailable)
    }

    @Test
    func accessRequest_deliversTheAnswerFromABackgroundThreadOnTheMainActor() async {
        let sut = CameraAccess.requestOnMainActor { answer in
            Task.detached { answer(true) }
        }

        let granted = await withCheckedContinuation { continuation in
            sut { answer in
                MainActor.assertIsolated()
                continuation.resume(returning: answer)
            }
        }

        #expect(granted)
    }
}
