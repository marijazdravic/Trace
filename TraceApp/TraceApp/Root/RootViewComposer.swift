//
//  RootViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore

typealias AppStore = TraceStore & DraftStore

enum RootViewComposer {
    static let storageErrorMessage = "Your saved data isn't available right now."

    static func composeRootView(openStore: @escaping () throws -> AppStore) -> RootView<CaptureRootView> {
        RootView(
            viewModel: RootViewModel(
                result: Result(catching: openStore),
                reopen: { Result(catching: openStore) }),
            content: { store in
                let drafts = DraftLoader(store: store)
                return CaptureViewComposer.composeCaptureView(
                    save: TraceLoader(store: store).saveTrace,
                    loadDraft: { try drafts.loadDraft()?.text }
                )
            })
    }
}
