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

    static func requestOnMainActor(
        _ request: @escaping (@escaping @Sendable (Bool) -> Void) -> Void
    ) -> (@escaping @MainActor (Bool) -> Void) -> Void {
        { completion in
            request { granted in
                Task { @MainActor in completion(granted) }
            }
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
