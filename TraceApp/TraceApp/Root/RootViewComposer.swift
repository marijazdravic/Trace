//
//  RootViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore

typealias CaptureStore = DraftStore & SaveTraceFromDraftStore

enum RootViewComposer {
    static let storageErrorMessage = "Your saved data isn't available right now."

    static func composeRootView(openStore: @escaping () throws -> CaptureStore) -> RootView<CaptureRootView> {
        RootView(
            viewModel: RootViewModel(
                result: Result(catching: openStore),
                reopen: { Result(catching: openStore) }),
            content: { store in
                let drafts = DraftLoader(store: store)
                return CaptureViewComposer.composeCaptureView(
                    save: SaveTraceFromDraftLoader(store: store).saveTrace,
                    loadDraft: { try drafts.loadDraft()?.text },
                    saveDraft: { text in
                        guard let content = TextContent(text) else { throw DraftLoader.Error.saveFailure }
                        try drafts.saveDraft(content)
                    },
                    discardDraft: drafts.discardDraft
                )
            })
    }
}
