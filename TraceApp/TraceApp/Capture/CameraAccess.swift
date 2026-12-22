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
}
