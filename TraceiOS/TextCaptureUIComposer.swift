//
//  TextCaptureUIComposer.swift
//  TraceiOS
//

import TraceCore
import Foundation

public final class TextCaptureUIComposer {
    public static func composeTextCaptureView(
    onSave: @escaping (String) throws -> Void,
    save: @escaping (Trace) throws -> Void,
    onClose: @escaping () -> Void) -> TextCaptureView {
        let viewModel = TextCaptureViewModel(onSave: { text in
            try onSave(text)
            guard let content = TextContent(text) else { return }
            let block = Block(id: UUID(), createdAt: Date(), content: .text(content))
            guard let trace = Trace(id: UUID(), createdAt: Date(), blocks: [block]) else { return }
            try save(trace)
        }, onClose: onClose)
        return TextCaptureView(model: viewModel)
    }
}
