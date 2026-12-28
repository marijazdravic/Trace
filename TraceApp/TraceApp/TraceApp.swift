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
        scheduleDraftSave: { delay, action in
            TraceApp.scheduleDraftSave(after: delay, action)
        },
        currentTime: { .now }
    )

    var body: some Scene {
        WindowGroup {
            root
        }
    }

    private static func scheduleDraftSave(after delay: Duration, _ action: @escaping () -> Void) -> CancelDraftSave {
        let task = draftSaveTask(wait: { try await Task.sleep(for: delay) }, action: action)
        return { task.cancel() }
    }

    static func draftSaveTask(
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
