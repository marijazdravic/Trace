//
//  TextCaptureView.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 07.12.2026..
//

@Observable
final class TextCaptureModel {
    var text = ""
}

import SwiftUI

public struct TextCaptureView: View {
    public var onSave: (String) -> Void
    public var onClose: () -> Void
    @State private var model = TextCaptureModel()
    
    public init(onSave: @escaping (String) -> Void,
                onClose: @escaping () -> Void
    ) {
        self.onSave = onSave
        self.onClose = onClose
    }
    
    public var body: some View {
        TextEditor(text: $model.text)
            .accessibilityIdentifier("textEditor")
        Button("Done") {
            onSave(model.text)
            onClose()
        }
        .accessibilityIdentifier("doneButton")
        .disabled(model.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
}

#Preview {
    TextCaptureView(onSave: { _ in }, onClose: {})
}
