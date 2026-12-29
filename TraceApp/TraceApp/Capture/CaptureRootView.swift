//
//  CaptureRootView.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceiOS

struct CaptureRootView: View {
    enum AccessibilityID {
        static let draftLoadErrorMessage = "draftLoadErrorMessage"
        static let retryButton = "retryButton"
        static let cancelButton = "cancelButton"
    }

    let navigation: CaptureNavigation
    let capture: CaptureView
    let retryDraftLoad: () -> Void

    var body: some View {
        capture
            .sheet(item: destination(shownAs: .sheet), content: screen)
            .fullScreenCover(item: destination(shownAs: .fullScreen), content: screen)
            .cameraErrorAlert(isPresented: isShowingCameraError)
    }

    @ViewBuilder
    private func screen(for destination: CaptureDestination) -> some View {
        switch destination {
        case .text(let viewModel):
            TextCaptureView(model: viewModel)
        case .draftLoadFailure:
            draftLoadErrorView()
        case .camera(let camera):
            camera
                .ignoresSafeArea()
        case .trace(let trace):
            trace
        case .cameraError:
            EmptyView()
        }
    }

    private func draftLoadErrorView() -> some View {
        ContentUnavailableView {
            Label(.draftLoadFailure, systemImage: "exclamationmark.triangle")
                .accessibilityIdentifier(AccessibilityID.draftLoadErrorMessage)
        } actions: {
            Button(.tryAgain, action: retryDraftLoad)
                .accessibilityIdentifier(AccessibilityID.retryButton)
            Button(.cancel, role: .cancel, action: close)
                .accessibilityIdentifier(AccessibilityID.cancelButton)
        }
    }

    private func close() {
        navigation.destination = nil
    }

    private var isShowingCameraError: Binding<Bool> {
        let cameraError = destination(shownAs: .alert)
        return Binding(
            get: { cameraError.wrappedValue != nil },
            set: { isShown in
                guard !isShown else { return }
                cameraError.wrappedValue = nil
            }
        )
    }

    private func destination(shownAs presentation: Presentation) -> Binding<CaptureDestination?> {
        Binding(
            get: {
                guard navigation.destination?.presentation == presentation else { return nil }
                return navigation.destination
            },
            set: { newDestination in
                guard newDestination == nil, navigation.destination?.presentation == presentation else { return }
                close()
            }
        )
    }
}

private enum Presentation {
    case sheet
    case fullScreen
    case alert
}

private extension CaptureDestination {
    var presentation: Presentation {
        switch self {
        case .text, .draftLoadFailure: .sheet
        case .camera, .trace: .fullScreen
        case .cameraError: .alert
        }
    }
}
