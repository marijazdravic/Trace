//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

@Observable
final class TextCaptureModel {
    var text = ""
    var errorMessage: String?
}

import SwiftUI

public struct TextCaptureView: View {
    public static let saveErrorMessage = "Could not save. Try again."

    public var onSave: (String) throws -> Void
    public var onClose: () -> Void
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
        Button("Done") {
            do {
                try onSave(model.text)
                onClose()
            } catch {
                model.errorMessage = Self.saveErrorMessage
            }
        }
        .accessibilityIdentifier("doneButton")
        .disabled(model.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

        if let errorMessage = model.errorMessage {
            Text(errorMessage)
                .accessibilityIdentifier("errorMessage")
        }
    }
}

#Preview {
    TextCaptureView(onSave: { _ in }, onClose: {})
}


