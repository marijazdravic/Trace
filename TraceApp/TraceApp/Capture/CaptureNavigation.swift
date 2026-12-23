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
    case trace(TraceScreenHost)

    var id: String {
        switch self {
        case .camera: "camera"
        case .trace: "trace"
        }
    }
}

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?
    var cover: CaptureCover?
    var isShowingCameraError = false

    func showTrace(_ trace: TraceScreenHost) {
        cover = .trace(trace)
    }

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
