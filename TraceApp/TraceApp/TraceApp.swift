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
        backgroundWork: DetachedBackgroundWork()
    )

    var body: some Scene {
        WindowGroup {
            root
        }
    }
}
