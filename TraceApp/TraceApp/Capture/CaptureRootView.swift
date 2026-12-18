//
//  CaptureRootView.swift
//  TraceApp
//

import SwiftUI
import TraceiOS

struct CaptureRootView: View {
    @Bindable var navigation: CaptureNavigation
    let capture: CaptureView
    let retryDraftLoad: () -> Void

    var body: some View {
        capture.sheet(item: $navigation.route) { route in
            switch route {
            case .text(let viewModel):
                TextCaptureView(model: viewModel)
            case .draftLoadFailure:
                ContentUnavailableView {
                    Label("Could not load your draft.", systemImage: "exclamationmark.triangle")
                } actions: {
                    Button("Try again", action: retryDraftLoad)
                    Button("Cancel", role: .cancel, action: navigation.dismiss)
                }
            }
        }
    }
}
