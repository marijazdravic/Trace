//
//  CaptureViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceCore
import TraceiOS

final class CaptureViewComposer {
    static func composeCaptureView(
        save: @escaping (Trace) throws -> Void,
        loadDraft: @escaping () throws -> String?,
        saveDraft: @escaping (TextContent) throws -> Void,
        discardDraft: @escaping () throws -> Void,
        cameraAccess: @escaping () -> CameraAccess,
        requestCameraAccess: @escaping (@escaping @MainActor (Bool) -> Void) -> Void,
        traceStore: TraceScreenStore,
        backgroundWork: BackgroundWork
    ) -> CaptureRootView {
        let navigation = CaptureNavigation()

        func openTextEditor() {
            let initialText: String
            do {
                initialText = try loadDraft() ?? ""
            } catch {
                navigation.destination = .draftLoadFailure
                return
            }

            let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                save: save,
                onClose: { [weak navigation] in navigation?.destination = nil },
                onSaveDraft: saveDraft,
                onDiscardDraft: discardDraft,
                schedule: scheduleDraftSave,
                currentTime: { ContinuousClock.now },
                initialText: initialText)
            navigation.destination = .text(viewModel)
        }

        func showCamera() {
            navigation.destination = .camera(CameraView(
                onCapture: { [weak navigation] image in
                    let traceNavigation = TraceCameraNavigation()
                    let screen = TraceViewComposer.composeTraceScreen(
                        capturedImage: image,
                        store: traceStore,
                        backgroundWork: backgroundWork,
                        schedule: scheduleDraftSave,
                        currentTime: { ContinuousClock.now },
                        onAddPhoto: {
                            cameraAccess().openCameraWhenAllowed(
                                requestAccess: requestCameraAccess,
                                show: { traceNavigation.destination = .camera },
                                showError: { traceNavigation.destination = .cameraError }
                            )
                        },
                        onClose: { [weak navigation] in navigation?.destination = nil }
                    )
                    navigation?.destination = .trace(TraceScreenHost(navigation: traceNavigation, screen: screen))
                },
                onCancel: { [weak navigation] in navigation?.destination = nil }
            ))
        }

        func openCamera() {
            cameraAccess().openCameraWhenAllowed(
                requestAccess: requestCameraAccess,
                show: showCamera,
                showError: { navigation.destination = .cameraError }
            )
        }

        let capture = CaptureView(
            onTextTap: openTextEditor,
            onPhotoTap: openCamera,
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture, retryDraftLoad: openTextEditor)
    }

    static func scheduleDraftSave(
        after delay: Duration,
        _ action: @escaping () -> Void
    ) -> CancelDraftSave {
        let task = draftSaveTask(wait: { try await Task.sleep(for: delay) }, action: action)
        return { task.cancel() }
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
