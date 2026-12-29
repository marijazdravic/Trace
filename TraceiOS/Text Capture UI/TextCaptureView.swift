//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

import SwiftUI
import TraceCore

public struct TextCaptureView: View {
    public enum AccessibilityID {
        public static let textEditor = "textEditor"
        public static let doneButton = "doneButton"
        public static let errorMessage = "errorMessage"
    }

    @Bindable private var model: TextCaptureViewModel
    @Environment(\.scenePhase) private var scenePhase

    public init(model: TextCaptureViewModel) {
        self.model = model
    }

    public var body: some View {
        VStack {
            TextEditor(text: $model.text)
                .accessibilityIdentifier(AccessibilityID.textEditor)

            Button(.done, action: model.done)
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
    TextCaptureView(model: TextCaptureViewModel(
        saveTrace: { _ in },
        onClose: {},
        autosave: TextAutosave(
            initialText: "",
            save: { _ in },
            discard: {},
            schedule: { _, _ in {} },
            currentTime: { .now }
        )
    ))
}
