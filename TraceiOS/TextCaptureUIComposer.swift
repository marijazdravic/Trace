//
//  TextCaptureUIComposer.swift
//  TraceiOS
//

import TraceCore
import Foundation

public final class TextCaptureUIComposer {
    public static func composeTextCaptureView(
    save: @escaping (Trace) throws -> Void,
    onClose: @escaping () -> Void,
    traceID: UUID = UUID(),
    blockID: UUID = UUID(),
    createdAt: Date = Date()) -> TextCaptureView {
        let viewModel = TextCaptureViewModel(onSave: { text in
            guard let content = TextContent(text) else { return }
            let block = Block(id: blockID, createdAt: createdAt, content: .text(content))
            guard let trace = Trace(id: traceID, createdAt: createdAt, blocks: [block]) else { return }
            try save(trace)
        }, onClose: onClose)
        return TextCaptureView(model: viewModel)
    }
}
