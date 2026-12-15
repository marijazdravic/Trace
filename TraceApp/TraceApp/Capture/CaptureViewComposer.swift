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
        saveDraft: @escaping (String) throws -> Void = { _ in }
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
                    schedule: { action in
                        Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { _ in
                            MainActor.assumeIsolated { action() }
                        }
                    })
                navigation.showTextCapture(viewModel)
            },
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture)
    }
}
