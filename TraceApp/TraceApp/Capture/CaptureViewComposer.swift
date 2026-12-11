//
//  CaptureViewComposer.swift
//  TraceApp
//

import SwiftUI
import TraceCore
import TraceiOS

final class CaptureViewComposer {
    static func composeCaptureView(save: @escaping (Trace) throws -> Void) -> CaptureRootView {
        let navigation = CaptureNavigation()
        let capture = CaptureView(
            onTextTap: {
                let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                    save: save,
                    onClose: { [weak navigation] in navigation?.route = nil })
                navigation.route = .text(viewModel)
            },
            onPhotoTap: {},
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture)
    }
}
