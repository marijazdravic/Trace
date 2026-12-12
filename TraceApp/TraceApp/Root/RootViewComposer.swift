//
//  RootViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore

enum RootViewComposer {
    static let storageErrorMessage = "Your saved data isn't available right now."

    static func composeRootView(openStore: @escaping () throws -> TraceStore) -> RootView<CaptureRootView> {
        RootView(
            viewModel: RootViewModel(
                result: Result(catching: openStore),
                reopen: { Result(catching: openStore) }),
            content: { store in
                CaptureViewComposer.composeCaptureView(save: TraceLoader(store: store).saveTrace)
            })
    }
}
