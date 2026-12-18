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
    onSaveDraft: @escaping (TextContent) throws -> Void,
    onDiscardDraft: @escaping () throws -> Void,
    schedule: @escaping ScheduleDraftSave,
    currentTime: @escaping () -> ContinuousClock.Instant,
    initialText: String = "",
    traceID: UUID = UUID(),
    blockID: UUID = UUID(),
    createdAt: Date = Date()) -> TextCaptureView {
        let viewModel = composeTextCaptureViewModel(
            save: save,
            onClose: onClose,
            onSaveDraft: onSaveDraft,
            onDiscardDraft: onDiscardDraft,
            schedule: schedule,
            currentTime: currentTime,
            initialText: initialText,
            traceID: traceID,
            blockID: blockID,
            createdAt: createdAt)
        return TextCaptureView(model: viewModel)
    }

    public static func composeTextCaptureViewModel(
    save: @escaping (Trace) throws -> Void,
    onClose: @escaping () -> Void,
    onSaveDraft: @escaping (TextContent) throws -> Void,
    onDiscardDraft: @escaping () throws -> Void,
    schedule: @escaping ScheduleDraftSave,
    currentTime: @escaping () -> ContinuousClock.Instant,
    initialText: String = "",
    traceID: UUID = UUID(),
    blockID: UUID = UUID(),
    createdAt: Date = Date()) -> TextCaptureViewModel {
        let autosave = DraftAutosave(
            initialText: initialText,
            saveDraft: onSaveDraft,
            discardDraft: onDiscardDraft,
            schedule: schedule,
            currentTime: currentTime
        )

        return TextCaptureViewModel(text: initialText, saveTrace: { text in
            guard let content = TextContent(text) else { throw InvalidTrace() }
            let block = Block(id: blockID, createdAt: createdAt, content: .text(content))
            guard let trace = Trace(id: traceID, createdAt: createdAt, blocks: [block]) else { throw InvalidTrace() }
            try save(trace)
        }, onClose: onClose, autosave: autosave)
    }
                             
}
