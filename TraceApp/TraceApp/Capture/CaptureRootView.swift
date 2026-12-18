//
//  CaptureRootView.swift
//  TraceApp
//

import SwiftUI
import TraceiOS

struct CaptureRootView: View {
    @Bindable var navigation: CaptureNavigation
    let capture: CaptureView

    var body: some View {
        capture.sheet(item: $navigation.route) { route in
            switch route {
            case .text(let viewModel):
                TextCaptureView(model: viewModel)
            case .draftLoadFailure:
                Text("Could not load your draft.")
            }
        }
    }
}
