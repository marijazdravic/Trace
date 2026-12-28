//
//  RootViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore
import TraceiOS

typealias CaptureStore = DraftStore & SaveTraceFromDraftStore & TraceScreenStore

enum RootViewComposer {
    static let storageErrorMessage = "Your saved data isn't available right now."

    private static func scheduleDraftSave(after delay: Duration, _ action: @escaping () -> Void) -> CancelDraftSave {
        let task = draftSaveTask(wait: { try await Task.sleep(for: delay) }, action: action)
        return { task.cancel() }
    }

    static func composeRootView(
        openStore: @escaping () throws -> CaptureStore,
        cameraAccess: @escaping () -> CameraAccess,
        requestCameraAccess: @escaping (@escaping @MainActor (Bool) -> Void) -> Void,
        backgroundWork: BackgroundWork,
        scheduleDraftSave: @escaping ScheduleDraftSave = { delay, action in
            RootViewComposer.scheduleDraftSave(after: delay, action)
        },
        currentTime: @escaping () -> ContinuousClock.Instant = { .now }
    ) -> RootView<CaptureRootView> {
        RootView(
            viewModel: RootViewModel(
                result: Result(catching: openStore),
                reopen: { Result(catching: openStore) }),
            content: { store in
                let drafts = DraftLoader(store: store)
                return CaptureViewComposer.composeCaptureView(
                    save: SaveTraceFromDraftLoader(store: store).saveTrace,
                    loadDraft: { try drafts.loadDraft()?.text },
                    saveDraft: drafts.saveDraft,
                    discardDraft: drafts.discardDraft,
                    cameraAccess: cameraAccess,
                    requestCameraAccess: requestCameraAccess,
                    scheduleDraftSave: scheduleDraftSave,
                    currentTime: currentTime,
                    makeTraceScreen: { image, onClose in
                        TraceViewComposer.composeTraceScreenHost(
                            capturedImage: image,
                            store: store,
                            backgroundWork: backgroundWork,
                            cameraAccess: cameraAccess,
                            requestCameraAccess: requestCameraAccess,
                            scheduleDraftSave: scheduleDraftSave,
                            currentTime: currentTime,
                            onClose: onClose
                        )
                    }
                )
            })
    }

    static func draftSaveTask(
        wait: @escaping () async throws -> Void,
        action: @escaping () -> Void
    ) -> Task<Void, Error> {
        Task {
            try await wait()
            guard !Task.isCancelled else { return }
            action()
        }
    }
}
