//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

import SwiftUI

@Observable
final class TextCaptureModel {
    var text = ""
    var errorMessage: String?

    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

public struct TextCaptureView: View {
    public static let saveErrorMessage = "Could not save. Try again."

    private let onSave: (String) throws -> Void
    private let onClose: () -> Void
    @State private var model = TextCaptureModel()

    public init(onSave: @escaping (String) throws -> Void,
                onClose: @escaping () -> Void
    ) {
        self.onSave = onSave
        self.onClose = onClose
    }

    public var body: some View {
        TextEditor(text: $model.text)
            .accessibilityIdentifier("textEditor")

        Button("Done", action: save)
            .accessibilityIdentifier("doneButton")
            .disabled(!model.canSave)

        if let errorMessage = model.errorMessage {
            Text(errorMessage)
                .accessibilityIdentifier("errorMessage")
        }
    }

    private func save() {
        do {
            try onSave(model.text)
            onClose()
        } catch {
            model.errorMessage = Self.saveErrorMessage
        }
    }
}

#Preview {
    TextCaptureView(onSave: { _ in }, onClose: {})
}
