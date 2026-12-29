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

    private var discardButtonTitle: LocalizedStringKey {
        discardsPhoto ? "Discard Photo" : "Discard Changes"
    }

    private var discardConfirmationTitle: LocalizedStringKey {
        discardsPhoto ? "Discard Photo?" : "Discard Changes?"
    }

    private var discardsPhoto: Bool {
        model.contentToDiscard?.includesPhoto ?? false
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

            if let errorMessage = model.errorMessage {
                Text(errorMessage)
                    .accessibilityIdentifier(AccessibilityID.errorMessage)

                Button("Try Again", action: model.tryAgain)
                    .accessibilityIdentifier(AccessibilityID.retryButton)

                if model.contentToDiscard != nil {
                    Button(discardButtonTitle, action: model.requestLeave)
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
        .confirmationDialog(discardConfirmationTitle, isPresented: $model.isConfirmingLeave, titleVisibility: .visible) {
            Button(discardButtonTitle, role: .destructive, action: model.leaveWithoutSaving)
                .accessibilityIdentifier(AccessibilityID.leaveWithoutSavingButton)

            Button("Cancel", role: .cancel, action: model.stay)
                .accessibilityIdentifier(AccessibilityID.stayButton)
        } message: {
            Text(model.leaveWarning)
        }
    }
}
