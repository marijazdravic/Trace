//
//  TextCaptureUIComposer.swift
//  TraceiOS
//

import TraceCore
import Foundation

public final class TextCaptureUIComposer {
    private struct InvalidTrace: Error {}

    public static func composeTextCaptureView(
    save: @escaping (Trace) throws -> Void,
    onClose: @escaping () -> Void,
    traceID: UUID = UUID(),
    blockID: UUID = UUID(),
    createdAt: Date = Date()) -> TextCaptureView {
        let viewModel = composeTextCaptureViewModel(
            save: save,
            onClose: onClose,
            traceID: traceID,
            blockID: blockID,
            createdAt: createdAt)
        return TextCaptureView(model: viewModel)
    }

    public static func composeTextCaptureViewModel(
    save: @escaping (Trace) throws -> Void,
    onClose: @escaping () -> Void,
    traceID: UUID = UUID(),
    blockID: UUID = UUID(),
    createdAt: Date = Date()) -> TextCaptureViewModel {
        TextCaptureViewModel(onSave: { text in
            guard let content = TextContent(text) else { throw InvalidTrace() }
            let block = Block(id: blockID, createdAt: createdAt, content: .text(content))
            guard let trace = Trace(id: traceID, createdAt: createdAt, blocks: [block]) else { throw InvalidTrace() }
            try save(trace)
        }, onClose: onClose)
    }
}
