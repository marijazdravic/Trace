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
                        let timer = Timer.scheduledTimer(withTimeInterval: delay / .seconds(1), repeats: false) { _ in
                            MainActor.assumeIsolated { action() }
                        }
                        return { timer.invalidate() }
                    })
                navigation.showTextCapture(viewModel)
            },
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture)
    }
}
