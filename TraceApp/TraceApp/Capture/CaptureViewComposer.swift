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
        saveDraft: @escaping (String) throws -> Void = { _ in },
        discardDraft: @escaping () throws -> Void = {}
    ) -> CaptureRootView {
        let navigation = CaptureNavigation()
        let capture = CaptureView(
            onTextTap: {
                let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                    save: save,
                    onClose: {
                        [weak navigation] in navigation?.dismiss()
                    },
                    onSaveDraft: saveDraft,
                    onDiscardDraft: discardDraft,
                    schedule: { delay, action in
                        let task = Task {
                            try await Task.sleep(for: delay)
                            action()
                        }
                        return { task.cancel() }
                    })
                navigation.showTextCapture(viewModel)
            },
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture)
    }
}
