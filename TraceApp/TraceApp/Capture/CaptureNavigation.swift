//
//  CaptureNavigation.swift
//  TraceApp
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

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?

    func showTextCapture(_ viewModel: TextCaptureViewModel) {
        route = .text(viewModel)
    }

    func dismiss() {
        route = nil
    }
}
