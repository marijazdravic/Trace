//
//  CaptureNavigation.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Observation
import TraceiOS
import UIKit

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
    case trace(TraceScreen)

    var id: String {
        switch self {
        case .camera: "camera"
        case .trace: "trace"
        }
    }
}

struct CameraCover: Identifiable {
    let id = "camera"
    let camera: CameraView
}

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?
    var cover: CaptureCover?
    var cameraOverTrace: CameraCover?
    var isShowingCameraError = false
    var isShowingCameraErrorOverTrace = false

    func showCameraErrorOverTrace() {
        isShowingCameraErrorOverTrace = true
    }

    func showTrace(_ screen: TraceScreen) {
        cover = .trace(screen)
    }

    func showCameraOverTrace(_ camera: CameraView) {
        cameraOverTrace = CameraCover(camera: camera)
    }

    func dismissCameraOverTrace() {
        cameraOverTrace = nil
    }

    func addPhotoToTrace(_ image: UIImage) {
        cameraOverTrace = nil
        guard case let .trace(screen) = cover else { return }
        screen.addPhoto(image)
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
