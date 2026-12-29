//
//  CameraAccess.swift
//  TraceApp
//
//  Created by Marija Zdravic on 22.12.2026..
//

import AVFoundation

enum CameraAccess {
    case authorized
    case notDetermined
    case denied
    case unavailable

    init(isCameraAvailable: Bool, authorization: AVAuthorizationStatus) {
        guard isCameraAvailable else {
            self = .unavailable
            return
        }
        switch authorization {
        case .authorized:
            self = .authorized
        case .notDetermined:
            self = .notDetermined
        case .denied, .restricted:
            self = .denied
        @unknown default:
            self = .denied
        }
    }

    static func request(completion: @escaping @MainActor (Bool) -> Void) {
        Task {
            completion(await AVCaptureDevice.requestAccess(for: .video))
        }
    }

    func openCameraWhenAllowed(
        requestAccess: (@escaping @MainActor (Bool) -> Void) -> Void,
        show: @escaping () -> Void,
        showError: () -> Void
    ) {
        switch self {
        case .authorized:
            show()
        case .notDetermined:
            requestAccess { granted in
                if granted {
                    show()
                }
            }
        case .denied, .unavailable:
            showError()
        }
    }
}
