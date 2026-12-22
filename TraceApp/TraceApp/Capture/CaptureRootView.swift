//
//  CaptureRootView.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceiOS

struct CaptureRootView: View {
    private static let cameraErrorMessage: LocalizedStringKey = "The camera isn't available."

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
                        .accessibilityIdentifier(AccessibilityID.draftLoadErrorMessage)
                } actions: {
                    Button("Try again", action: retryDraftLoad)
                        .accessibilityIdentifier(AccessibilityID.retryButton)
                    Button("Cancel", role: .cancel, action: navigation.dismiss)
                        .accessibilityIdentifier(AccessibilityID.cancelButton)
                }
            }
        }
        .fullScreenCover(item: $navigation.cover) { cover in
            switch cover {
            case .camera(let camera):
                camera
                    .ignoresSafeArea()
            case .trace(let screen):
                TraceView(model: screen.viewModel)
                    .fullScreenCover(item: $navigation.cameraOverTrace) { cover in
                        cover.camera
                            .ignoresSafeArea()
                    }
                    .alert(Self.cameraErrorMessage, isPresented: $navigation.isShowingCameraErrorOverTrace) {
                        Button("OK", role: .cancel) {}
                    }
            }
        }
        .alert(Self.cameraErrorMessage, isPresented: $navigation.isShowingCameraError) {
            Button("OK", role: .cancel) {}
        }
    }
}
