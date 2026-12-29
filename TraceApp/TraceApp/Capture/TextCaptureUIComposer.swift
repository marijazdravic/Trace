//
//  TextCaptureUIComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 08.12.2026..
//

import Foundation
import TraceCore
import TraceiOS

enum TextCaptureUIComposer {
    private struct InvalidTrace: Error {}

    static func composeTextCaptureViewModel(
        save: @escaping (Trace) throws -> Void,
        onClose: @escaping () -> Void,
        onSaveDraft: @escaping (TextContent) throws -> Void,
        onDiscardDraft: @escaping () throws -> Void,
        schedule: @escaping ScheduleAutosave,
        currentTime: @escaping () -> ContinuousClock.Instant,
        initialText: String
    ) -> TextCaptureViewModel {
        let traceID = UUID()
        let blockID = UUID()
        let createdAt = Date()

        let autosave = TextAutosave(
            initialText: initialText,
            save: onSaveDraft,
            discard: onDiscardDraft,
            schedule: schedule,
            currentTime: currentTime
        )

        return TextCaptureViewModel(saveTrace: { text in
            guard let content = TextContent(text) else { throw InvalidTrace() }
            let block = Block(id: blockID, createdAt: createdAt, content: .text(content))
            guard let trace = Trace(id: traceID, createdAt: createdAt, blocks: [block]) else { throw InvalidTrace() }
            try save(trace)
        }, onClose: onClose, autosave: autosave)
    }
}
