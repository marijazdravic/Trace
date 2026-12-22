//
//  CaptureNavigation.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Observation
import TraceiOS

enum CaptureRoute: Identifiable {
    case text(TextCaptureViewModel)
    case draftLoadFailure

    var id: String {
        switch self {
        case .text: "text"
        case .draftLoadFailure: "draftLoadFailure"
        }
    }
}

enum CaptureCover: Identifiable {
    case camera(CameraView)

    var id: String {
        switch self {
        case .camera: "camera"
        }
    }
}

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?
    var cover: CaptureCover?
    var isShowingCameraError = false

    func dismissCover() {
        cover = nil
    }

    func showCameraError() {
        isShowingCameraError = true
    }

    func showCamera(_ camera: CameraView) {
        cover = .camera(camera)
    }

    func showTextCapture(_ viewModel: TextCaptureViewModel) {
        route = .text(viewModel)
    }

    func showDraftLoadFailure() {
        route = .draftLoadFailure
    }

    func dismiss() {
        route = nil
    }
}
