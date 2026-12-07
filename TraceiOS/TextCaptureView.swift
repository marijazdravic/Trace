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
            } catch {}
        }
        .accessibilityIdentifier("doneButton")
        .disabled(model.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }
}

#Preview {
    TextCaptureView(onSave: { _ in }, onClose: {})
}
