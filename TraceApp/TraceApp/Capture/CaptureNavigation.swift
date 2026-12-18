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

@Observable
final class CaptureNavigation {
    var route: CaptureRoute?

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
