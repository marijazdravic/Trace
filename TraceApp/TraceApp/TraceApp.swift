//
//  TraceApp.swift
//  TraceApp
//
//  Created by Marija Zdravic on 09.12.2026..
//

import AVFoundation
import SwiftUI
import SwiftData
import UIKit
import TraceCore
import TraceiOS
import TraceStorage

@main
struct TraceApp: App {
    private let root = RootViewComposer.composeRootView(
        openStore: { try SwiftDataStore(configuration: ModelConfiguration()) },
        cameraAccess: {
            CameraAccess(
                isCameraAvailable: UIImagePickerController.isSourceTypeAvailable(.camera),
                authorization: AVCaptureDevice.authorizationStatus(for: .video)
            )
        },
        requestCameraAccess: { CameraAccess.request(completion: $0) },
        backgroundWork: DetachedBackgroundWork(),
        scheduleAutosave: { delay, action in
            TraceApp.scheduleAutosave(after: delay, action)
        },
        currentTime: { .now }
    )

    var body: some Scene {
        WindowGroup {
            root
        }
    }

    private static func scheduleAutosave(after delay: Duration, _ action: @escaping () -> Void) -> CancelAutosave {
        let task = autosaveTask(wait: { try await Task.sleep(for: delay) }, action: action)
        return { task.cancel() }
    }

    static func autosaveTask(
        wait: @escaping () async throws -> Void,
        action: @escaping () -> Void
    ) -> Task<Void, Error> {
        Task {
            try await wait()
            guard !Task.isCancelled else { return }
            action()
        }
    }
}
