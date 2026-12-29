//
//  TraceView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI

public struct TraceView: View {
    @Bindable private var model: TraceViewModel
    @Environment(\.scenePhase) private var scenePhase

    public init(model: TraceViewModel) {
        self.model = model
    }

    private var confirmationTitle: LocalizedStringKey {
        (model.contentToDiscard ?? .text).confirmationTitle
    }

    public var body: some View {
        VStack {
            Button("Home", systemImage: "house", action: model.goHome)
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

            Button("Add photo", systemImage: "camera", action: model.requestPhoto)
                .disabled(!model.canAddPhoto)
                .accessibilityIdentifier(AccessibilityID.addPhotoButton)

            if let error = model.error {
                Text(error.message)
                    .accessibilityIdentifier(AccessibilityID.errorMessage)

                Button("Try Again", action: model.tryAgain)
                    .accessibilityIdentifier(AccessibilityID.retryButton)

                if let content = model.contentToDiscard {
                    Button(content.discardButtonTitle, action: model.requestLeave)
                        .accessibilityIdentifier(AccessibilityID.leaveButton)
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
            isPresented: $model.isConfirmingLeave,
            titleVisibility: .visible,
            presenting: model.contentToDiscard
        ) { content in
            Button(content.discardButtonTitle, role: .destructive) { model.leaveWithoutSaving(content) }
                .accessibilityIdentifier(AccessibilityID.leaveWithoutSavingButton)

            Button("Cancel", role: .cancel, action: model.stay)
                .accessibilityIdentifier(AccessibilityID.stayButton)
        } message: { content in
            Text(content.warning)
        }
    }
}
