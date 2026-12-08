//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//


public final class TextCaptureUIComposer {
    public static func composeTextCaptureView(
    onSave: @escaping (String) throws -> Void,
    onClose: @escaping () -> Void) -> TextCaptureView {
        let viewModel = TextCaptureViewModel(onSave: onSave, onClose: onClose)
        return TextCaptureView(model: viewModel)
    }
}

import SwiftUI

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
