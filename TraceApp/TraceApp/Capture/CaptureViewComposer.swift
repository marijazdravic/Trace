//
//  CaptureViewComposer.swift
//  TraceApp
//

import SwiftUI
import TraceCore
import TraceiOS

final class CaptureViewComposer {
    static func composeCaptureView(
        save: @escaping (Trace) throws -> Void,
        loadDraft: @escaping () throws -> String?,
        saveDraft: @escaping (String) throws -> Void = { _ in },
        discardDraft: @escaping () throws -> Void = {}
    ) -> CaptureRootView {
        let navigation = CaptureNavigation()

        func openTextEditor() {
            let initialText: String
            do {
                initialText = try loadDraft() ?? ""
            } catch {
                navigation.route = .draftLoadFailure
                return
            }

            let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                save: save,
                onClose: {
                    [weak navigation] in navigation?.dismiss()
                },
                onSaveDraft: saveDraft,
                onDiscardDraft: discardDraft,
                schedule: scheduleDraftSave,
                currentTime: { ContinuousClock.now },
                initialText: initialText)
            navigation.showTextCapture(viewModel)
        }

        let capture = CaptureView(
            onTextTap: openTextEditor,
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture, retryDraftLoad: openTextEditor)
    }

    static func scheduleDraftSave(
        after delay: Duration,
        _ action: @escaping () -> Void
    ) -> CancelDraftSave {
        let task = Task {
            try await Task.sleep(for: delay)
            action()
        }
        return { task.cancel() }
    }
}
