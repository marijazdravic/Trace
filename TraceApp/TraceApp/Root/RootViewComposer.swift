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

    static func composeRootView(
        openStore: @escaping () throws -> CaptureStore,
        cameraAccess: @escaping () -> CameraAccess,
        requestCameraAccess: @escaping (@escaping @MainActor (Bool) -> Void) -> Void,
        backgroundWork: BackgroundWork,
        scheduleAutosave: @escaping ScheduleAutosave,
        currentTime: @escaping () -> ContinuousClock.Instant
    ) -> RootView<CaptureRootView> {
        RootView(
            viewModel: RootViewModel(
                openedStore: Result(catching: openStore),
                openStore: { Result(catching: openStore) }),
            content: { store in
                let drafts = DraftLoader(store: store)
                return CaptureViewComposer.composeCaptureView(
                    save: SaveTraceFromDraftLoader(store: store).saveTrace,
                    loadDraft: { try drafts.loadDraft()?.text },
                    saveDraft: drafts.saveDraft,
                    discardDraft: drafts.discardDraft,
                    cameraAccess: cameraAccess,
                    requestCameraAccess: requestCameraAccess,
                    scheduleAutosave: scheduleAutosave,
                    currentTime: currentTime,
                    makeTraceScreen: { image, onClose in
                        TraceViewComposer.composeTraceScreenHost(
                            capturedImage: image,
                            store: store,
                            backgroundWork: backgroundWork,
                            cameraAccess: cameraAccess,
                            requestCameraAccess: requestCameraAccess,
                            scheduleAutosave: scheduleAutosave,
                            currentTime: currentTime,
                            onClose: onClose
                        )
                    }
                )
            })
    }
}
