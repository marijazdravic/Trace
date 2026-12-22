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
                navigation.showDraftLoadFailure()
                return
            }

            let viewModel = TextCaptureUIComposer.composeTextCaptureViewModel(
                save: save,
                onClose: {
                    [weak navigation] in navigation?.dismiss()
                },
                onSaveDraft: saveDraft,
                onDiscardDraft: discardDraft,
                schedule: scheduleDraftSave,
                currentTime: { ContinuousClock.now },
                initialText: initialText)
            navigation.showTextCapture(viewModel)
        }

        func showCamera() {
            navigation.showCamera(CameraView(
                onCapture: { [weak navigation] image in
                    navigation?.showTrace(TraceViewComposer.composeTraceScreen(
                        capturedImage: image,
                        store: traceStore,
                        backgroundWork: backgroundWork,
                        schedule: scheduleDraftSave,
                        currentTime: { ContinuousClock.now },
                        onAddPhoto: { [weak navigation] in
                            guard let navigation else { return }
                            openCameraWhenAllowed(
                                access: cameraAccess(),
                                requestAccess: requestCameraAccess,
                                show: { [weak navigation] in
                                    navigation?.showCameraOverTrace(CameraView(
                                        onCapture: { [weak navigation] image in navigation?.addPhotoToTrace(image) },
                                        onCancel: { [weak navigation] in navigation?.dismissCameraOverTrace() }
                                    ))
                                },
                                showError: navigation.showCameraErrorOverTrace
                            )
                        },
                        onClose: { [weak navigation] in navigation?.dismissCover() }
                    ))
                },
                onCancel: { [weak navigation] in navigation?.dismissCover() }
            ))
        }

        func openCamera() {
            openCameraWhenAllowed(
                access: cameraAccess(),
                requestAccess: requestCameraAccess,
                show: showCamera,
                showError: navigation.showCameraError
            )
        }

        let capture = CaptureView(
            onTextTap: openTextEditor,
            onPhotoTap: openCamera,
            onCollectionTap: {})

        return CaptureRootView(navigation: navigation, capture: capture, retryDraftLoad: openTextEditor)
    }

    static func openCameraWhenAllowed(
        access: CameraAccess,
        requestAccess: (@escaping @MainActor (Bool) -> Void) -> Void,
        show: @escaping () -> Void,
        showError: () -> Void
    ) {
        switch access {
        case .authorized:
            show()
        case .notDetermined:
            requestAccess { granted in
                if granted {
                    show()
                }
            }
        case .denied, .unavailable:
            showError()
        }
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
