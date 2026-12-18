//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

import SwiftUI

public struct TextCaptureView: View {
    @Bindable private var model: TextCaptureViewModel
    @Environment(\.scenePhase) private var scenePhase

    public init(model: TextCaptureViewModel) {
        self.model = model
    }

    public var body: some View {
        VStack {
            TextEditor(text: $model.text)
                .accessibilityIdentifier(AccessibilityID.textEditor)

            Button("Done", action: model.done)
                .accessibilityIdentifier(AccessibilityID.doneButton)
                .disabled(!model.canSave)

            if let errorMessage = model.errorMessage {
                Text(errorMessage)
                    .accessibilityIdentifier(AccessibilityID.errorMessage)
            }
        }
        .onDisappear(perform: model.persistDraftChanges)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                model.persistDraftChanges()
            }
        }
    }
}

#Preview {
    TextCaptureUIComposer.composeTextCaptureView(
        save: { _ in },
        onClose: {},
        onSaveDraft: { _ in },
        onDiscardDraft: {},
        schedule: { _, _ in {} },
        currentDate: Date.init
    )
}
