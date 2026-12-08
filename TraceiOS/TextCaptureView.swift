//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

import SwiftUI


@MainActor
@Observable
public final class TextCaptureViewModel {
    var text = ""
    var errorMessage: String?
    
    public static let saveErrorMessage = "Could not save. Try again."
    
    private let onSave: (String) throws -> Void
    private let onClose: () -> Void
    
    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    public init(onSave: @escaping (String) throws -> Void, onClose: @escaping () -> Void) {
        self.onSave = onSave
        self.onClose = onClose
    }
    
    func save() {
        do {
            try onSave(text)
            onClose()
        } catch {
            errorMessage = Self.saveErrorMessage
        }
    }
}

public struct TextCaptureView: View {
    @Bindable private var model: TextCaptureViewModel
     
    public init(model: TextCaptureViewModel) {
        self.model = model
    }

    public var body: some View {
        TextEditor(text: $model.text)
            .accessibilityIdentifier("textEditor")

        Button("Done", action: model.save)
            .accessibilityIdentifier("doneButton")
            .disabled(!model.canSave)

        if let errorMessage = model.errorMessage {
            Text(errorMessage)
                .accessibilityIdentifier("errorMessage")
        }
    }
}

#Preview {
    TextCaptureView(model: TextCaptureViewModel(onSave: { _ in }, onClose: {}))
}
