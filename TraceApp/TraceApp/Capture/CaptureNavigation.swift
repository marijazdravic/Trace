//
//  CaptureNavigation.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Observation
import TraceCore
import TraceiOS

enum CaptureDestination: Identifiable {
    case text(TextCaptureViewModel)
    case draftLoadFailure
    case camera(CameraView)
    case cameraError
    case trace(TraceScreenHost)

    enum ID {
        case text
        case draftLoadFailure
        case camera
        case cameraError
        case trace
    }

    var id: ID {
        switch self {
        case .text: .text
        case .draftLoadFailure: .draftLoadFailure
        case .camera: .camera
        case .cameraError: .cameraError
        case .trace: .trace
        }
    }
}

@Observable
final class CaptureNavigation {
    var destination: CaptureDestination?
}
