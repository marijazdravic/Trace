//
//  TraceView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI
import TraceCore

public struct TraceView: View {
    public enum AccessibilityID {
        public static let homeButton = "homeButton"
        public static let progressIndicator = "progressIndicator"
        public static let capturedImage = "capturedImage"
        public static let textEditor = "textEditor"
        public static let addPhotoButton = "addPhotoButton"
        public static let errorMessage = "errorMessage"
        public static let retryButton = "retryButton"
        public static let discardButton = "discardButton"
        public static let discardConfirmationButton = "discardConfirmationButton"
        public static let discardCancelButton = "discardCancelButton"
    }

    @Bindable private var model: TraceViewModel<Image>
    @Environment(\.scenePhase) private var scenePhase

    public init(model: TraceViewModel<Image>) {
        self.model = model
    }

    private var confirmationTitle: LocalizedStringResource {
        (model.contentToDiscard ?? .text).confirmationTitle
    }

    public var body: some View {
        VStack {
            Button(.home, systemImage: "house", action: model.goHome)
                .accessibilityIdentifier(AccessibilityID.homeButton)

            if model.isWaitingToGoHome {
                ProgressView()
                    .accessibilityIdentifier(AccessibilityID.progressIndicator)
            }

            ForEach(model.photos) { photo in
                photo.capturedImage
                    .resizable()
                    .scaledToFit()
                    .accessibilityIdentifier(AccessibilityID.capturedImage)
            }

            TextEditor(text: $model.text)
                .accessibilityIdentifier(AccessibilityID.textEditor)

            Button(.addPhoto, systemImage: SFSymbol.camera, action: model.requestPhoto)
                .disabled(!model.canAddPhoto)
                .accessibilityIdentifier(AccessibilityID.addPhotoButton)

            if let error = model.error {
                Text(error.message)
                    .accessibilityIdentifier(AccessibilityID.errorMessage)

                Button(.tryAgain, action: model.tryAgain)
                    .accessibilityIdentifier(AccessibilityID.retryButton)

                if let content = model.contentToDiscard {
                    Button(content.discardButtonTitle, action: model.discardPressed)
                        .accessibilityIdentifier(AccessibilityID.discardButton)
                }
            }
        }
        .onAppear(perform: model.startSaving)
        .onDisappear(perform: model.persistTextChanges)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                model.persistTextChanges()
            }
        }
        .confirmationDialog(
            confirmationTitle,
            isPresented: $model.isConfirmingDiscard,
            titleVisibility: .visible,
            presenting: model.contentToDiscard
        ) { content in
            Button(content.discardButtonTitle, role: .destructive) { model.discardConfirmed(content) }
                .accessibilityIdentifier(AccessibilityID.discardConfirmationButton)

            Button(.cancel, role: .cancel, action: model.discardCancelled)
                .accessibilityIdentifier(AccessibilityID.discardCancelButton)
        } message: { content in
            Text(content.warning)
        }
    }
}
