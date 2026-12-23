//
//  CaptureViewComposerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 09.12.2026..
//

import Testing
import TraceiOS
import SwiftUI
import ViewInspector
import TraceCore
import UIKit
@testable import TraceApp


struct CaptureViewComposerTests {
    
    @Test
    func textButtonAction_showsTextCaptureScreen() throws {
        let sut = makeSUT()
        
        expectTextCaptureScreen(isShown: false, in: sut)
        
        try sut.tapButton(withId: AccessibilityID.textOption)
        
        expectTextCaptureScreen(isShown: true, in: sut)
    }
    
    @Test
    func textButtonAction_displaysStoredDraft() throws {
        let draft = anyText()
        let sut = makeSUT(loadDraft: { draft })

        try sut.tapButton(withId: AccessibilityID.textOption)

        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func textButtonAction_displaysEmptyEditorWhenNoDraftExists() throws {
        let sut = makeSUT(loadDraft: { nil })

        try sut.tapButton(withId: AccessibilityID.textOption)

        #expect(try sut.textEditor().input().isEmpty)
    }

    @Test
    func compose_doesNotRequestDraftLoad() throws {
        var loadCount = 0

        _ = makeSUT(loadDraft: {
            loadCount += 1
            return nil
        })

        #expect(loadCount == 0)
    }

    @Test
    func textButtonAction_reloadsDraftWhenReopeningEditor() throws {
        var draft = anyText()
        let sut = makeSUT(loadDraft: { draft })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try #require(sut.textEditor().input() == draft)
        try sut.tapButton(withId: AccessibilityID.doneButton)

        draft = "another draft"
        try sut.tapButton(withId: AccessibilityID.textOption)

        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func retry_displaysStoredDraftAfterLoadFailure() throws {
        var attempts = 0
        let draft = anyText()
        let sut = makeSUT(loadDraft: {
            attempts += 1
            if attempts == 1 { throw anyNSError() }
            return draft
        })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try #require(attempts == 1)

        try sut.tapButton(withId: AccessibilityID.retryButton)

        #expect(attempts == 2)
        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func textButtonAction_showsErrorWithTryAgainAndCancelWhenTextCannotBeLoaded() throws {
        let sut = makeSUT(loadDraft: { throw anyNSError() })

        try sut.tapButton(withId: AccessibilityID.textOption)

        _ = try sut.inspect().find(text: "Something went wrong.")
        _ = try sut.inspect().find(button: "Try Again")
        _ = try sut.inspect().find(button: "Cancel")
    }

    @Test
    func cancel_dismissesDraftLoadErrorWithoutRetrying() throws {
        var attempts = 0
        let sut = makeSUT(loadDraft: {
            attempts += 1
            throw anyNSError()
        })
        try sut.tapButton(withId: AccessibilityID.textOption)
        _ = try sut.inspect().find(viewWithAccessibilityIdentifier: AccessibilityID.draftLoadErrorMessage)

        try sut.tapButton(withId: AccessibilityID.cancelButton)

        #expect(try sut.inspect().findAll(where: {
            try $0.accessibilityIdentifier() == AccessibilityID.draftLoadErrorMessage
        }).isEmpty)
        expectTextCaptureScreen(isShown: false, in: sut)
        #expect(attempts == 1)
    }

    @Test
    func onDisappear_requestsDraftSaveWithTypedText() throws {
        var savedDrafts = [String]()
        let sut = makeSUT(saveDraft: { savedDrafts.append($0.text) })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())

        try sut.callTextCaptureOnDisappear()

        #expect(savedDrafts == [anyText()])
    }

    @Test
    func clearText_requestsDraftDiscard() throws {
        var discardCount = 0
        let sut = makeSUT(loadDraft: { anyText() }, discardDraft: { discardCount += 1 })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try #require(discardCount == 0)

        try sut.typeText("")

        #expect(discardCount == 1)
    }

    @Test
    func done_dismissesTextCaptureScreen() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())
        
        try sut.tapButton(withId: AccessibilityID.doneButton)
        
        expectTextCaptureScreen(isShown: false, in: sut)
    }
    
    @Test
    func done_savesTraceWithTypedText() throws {
        var savedTraces = [Trace]()
        let sut = makeSUT(save: { savedTraces.append($0) })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())
        
        try sut.tapButton(withId: AccessibilityID.doneButton)
        
        #expect(savedTraces.count == 1)
        #expect(savedTraces.first?.firstText == anyText())
    }
    
    @Test
    func done_keepsTextCaptureScreenWhenSaveFails() throws {
        let sut = makeSUT(save: { _ in throw anyNSError() })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())

        try sut.tapButton(withId: AccessibilityID.doneButton)

        expectTextCaptureScreen(isShown: true, in: sut)
    }
    
    @Test
    func textCapture_doesNotLeakNavigationWhileSheetIsOpen() throws {
        weak var weakNavigation: CaptureNavigation?

        do {
            let sut = makeSUT()
            weakNavigation = sut.navigation
            try sut.tapButton(withId: AccessibilityID.textOption)
        }

        #expect(weakNavigation == nil)
    }

    @Test
    func scheduleDraftSave_savesOnceAfterDelayEnds() async throws {
        var saveCount = 0
        let task = CaptureViewComposer.draftSaveTask(wait: {}, action: { saveCount += 1 })

        try await task.value

        #expect(saveCount == 1)
    }

    @Test
    func scheduleDraftSave_doesNotSaveWhenCancelledAsDelayEnds() async throws {
        var saveCount = 0
        let task = CaptureViewComposer.draftSaveTask(wait: {
            withUnsafeCurrentTask { $0?.cancel() }
        }, action: { saveCount += 1 })

        try await task.value

        #expect(saveCount == 0)
    }

    // MARK: - Camera

    @Test
    func photoButtonAction_showsCameraWithCameraAccess() throws {
        let sut = makeSUT(cameraAccess: { .authorized })
        expectCamera(isShown: false, in: sut)

        try sut.tapButton(withId: AccessibilityID.photoOption)

        expectCamera(isShown: true, in: sut)
    }

    @Test
    func photoButtonAction_asksForUndecidedAccessAndShowsCameraOnGrant() throws {
        var accessAnswers = [@MainActor (Bool) -> Void]()
        let sut = makeSUT(cameraAccess: { .notDetermined }, requestCameraAccess: { accessAnswers.append($0) })

        try sut.tapButton(withId: AccessibilityID.photoOption)
        try #require(accessAnswers.count == 1)
        expectCamera(isShown: false, in: sut)

        accessAnswers[0](true)
        expectCamera(isShown: true, in: sut)
    }

    @Test
    func refusingAccessAtFirstRequest_returnsWithoutCameraOrError() throws {
        var accessAnswers = [@MainActor (Bool) -> Void]()
        let sut = makeSUT(cameraAccess: { .notDetermined }, requestCameraAccess: { accessAnswers.append($0) })
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try #require(accessAnswers.count == 1)

        accessAnswers[0](false)

        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessage() == nil)
    }

    @Test(arguments: [CameraAccess.denied, .unavailable])
    func photoButtonAction_showsCameraErrorWithoutCameraAccess(access: CameraAccess) throws {
        let sut = makeSUT(cameraAccess: { access })

        try sut.tapButton(withId: AccessibilityID.photoOption)

        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessage() == "The camera isn't available.")
    }

    @Test
    func cancelInCamera_returnsToCaptureScreenAndSavesNothing() throws {
        var savedTraces = [Trace]()
        let traceStore = TraceScreenStoreSpy()
        let sut = makeSUT(save: { savedTraces.append($0) }, traceStore: traceStore)
        try sut.tapButton(withId: AccessibilityID.photoOption)

        try sut.camera().makeCoordinator().imagePickerControllerDidCancel(UIImagePickerController())

        expectCamera(isShown: false, in: sut)
        #expect(savedTraces.isEmpty)
        #expect(traceStore.messages.isEmpty)
    }

    @Test
    func usePhoto_showsTraceScreenWithTheImageAndTouchesNoDraft() throws {
        var draftRequestCount = 0
        let sut = makeSUT(
            loadDraft: { draftRequestCount += 1; return nil },
            saveDraft: { _ in draftRequestCount += 1 },
            discardDraft: { draftRequestCount += 1 }
        )
        try sut.tapButton(withId: AccessibilityID.photoOption)

        try sut.camera().makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: anyImage()]
        )

        expectCamera(isShown: false, in: sut)
        #expect((try? sut.inspect().find(TraceView<PreparedPhoto>.self)) != nil)
        #expect(draftRequestCount == 0)
    }

    @Test
    func home_closesTraceScreenAfterThePhotoIsSaved() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()

        try sut.tapButton(withId: AccessibilityID.homeButton)

        expectTraceScreen(isShown: false, in: sut)
    }

    @Test
    func addPhotoOnTraceScreen_opensCameraOverIt() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        expectCamera(isShown: false, in: sut)

        try sut.tapButton(withId: AccessibilityID.addPhotoButton)

        expectTraceScreen(isShown: true, in: sut)
        expectCamera(isShown: true, in: sut)
    }

    @Test
    func cancelInCameraOverTraceScreen_returnsToTheSameUnchangedTrace() throws {
        let store = TraceScreenStoreSpy()
        let sut = makeSUT(traceStore: store)
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        try sut.tapButton(withId: AccessibilityID.addPhotoButton)
        let messagesBeforeCancel = store.messages

        try sut.camera().makeCoordinator().imagePickerControllerDidCancel(UIImagePickerController())

        expectCamera(isShown: false, in: sut)
        expectTraceScreen(isShown: true, in: sut)
        #expect(store.messages == messagesBeforeCancel)
    }

    @Test
    func usePhotoInCameraOverTraceScreen_addsThePhotoToTheSameTrace() throws {
        let store = TraceScreenStoreSpy()
        let sut = makeSUT(traceStore: store)
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        try sut.tapButton(withId: AccessibilityID.addPhotoButton)
        guard case let .insertTrace(traceID, _, _) = store.messages.first else {
            Issue.record("Expected a Trace insert first, got \(store.messages)")
            return
        }

        try sut.usePhoto(anyImage())

        expectCamera(isShown: false, in: sut)
        #expect(try sut.inspect().findAll(ViewType.Image.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.capturedImage
        }).count == 2)
        guard case let .insertBlock(_, appendedTraceID) = store.messages.dropFirst(2).first else {
            Issue.record("Expected a photo block insert, got \(store.messages)")
            return
        }
        #expect(appendedTraceID == traceID)
    }

    @Test(arguments: [CameraAccess.denied, .unavailable])
    func addPhotoOnTraceScreenWithoutCameraAccess_showsCameraError(access: CameraAccess) throws {
        var currentAccess = CameraAccess.authorized
        let sut = makeSUT(cameraAccess: { currentAccess })
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        currentAccess = access

        try sut.tapButton(withId: AccessibilityID.addPhotoButton)

        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessageOverTraceScreen() == "The camera isn't available.")
    }

    @Test
    func cameraAccessRefusedOnFirstRequest_keepsTraceScreenOpenWithoutError() throws {
        var currentAccess = CameraAccess.authorized
        var accessAnswers = [@MainActor (Bool) -> Void]()
        let sut = makeSUT(cameraAccess: { currentAccess }, requestCameraAccess: { accessAnswers.append($0) })
        try sut.tapButton(withId: AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        currentAccess = .notDetermined
        try sut.tapButton(withId: AccessibilityID.addPhotoButton)
        try #require(accessAnswers.count == 1)

        accessAnswers[0](false)

        expectTraceScreen(isShown: true, in: sut)
        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessageOverTraceScreen() == nil)
    }

    @Test
    func closingTraceScreen_releasesItsModelAndCapturedImage() throws {
        weak var weakImage: UIImage?
        weak var weakViewModel: TraceViewModel<PreparedPhoto>?
        let sut = makeSUT()
        try sut.tapButton(withId: AccessibilityID.photoOption)
        do {
            let image = anyImage()
            weakImage = image
            try sut.usePhoto(image)
        }
        if case let .trace(trace) = sut.navigation.destination {
            weakViewModel = trace.screen.viewModel
        }
        try #require(weakViewModel != nil)
        try sut.callTraceScreenOnAppear()

        try sut.tapButton(withId: AccessibilityID.homeButton)

        #expect(weakViewModel == nil)
        #expect(weakImage == nil)
    }

    // MARK: - Helpers

    private func makeSUT(
        save: @escaping (Trace) throws -> Void = { _ in },
        loadDraft: @escaping () throws -> String? = { nil },
        saveDraft: @escaping (TextContent) throws -> Void = { _ in },
        discardDraft: @escaping () throws -> Void = {},
        cameraAccess: @escaping () -> CameraAccess = { .authorized },
        requestCameraAccess: @escaping (@escaping @MainActor (Bool) -> Void) -> Void = { _ in },
        traceStore: TraceScreenStore = TraceScreenStoreSpy(),
        backgroundWork: BackgroundWork = ImmediateBackgroundWork()
    ) -> CaptureRootView {
        CaptureViewComposer.composeCaptureView(
            save: save,
            loadDraft: loadDraft,
            saveDraft: saveDraft,
            discardDraft: discardDraft,
            cameraAccess: cameraAccess,
            requestCameraAccess: requestCameraAccess,
            makeTraceScreen: { image, onClose in
                TraceViewComposer.composeTraceScreenHost(
                    capturedImage: image,
                    store: traceStore,
                    backgroundWork: backgroundWork,
                    cameraAccess: cameraAccess,
                    requestCameraAccess: requestCameraAccess,
                    onClose: onClose
                )
            }
        )
    }

    private func expectTraceScreen(
        isShown: Bool,
        in sut: some View,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let isFound = (try? sut.inspect().find(TraceView<PreparedPhoto>.self)) != nil
        #expect(isFound == isShown, sourceLocation: sourceLocation)
    }

    private func expectCamera(
        isShown: Bool,
        in sut: some View,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let isFound = (try? sut.inspect().find(CameraView.self)) != nil
        #expect(isFound == isShown, sourceLocation: sourceLocation)
    }

    private func anyText() -> String {
        "any text"
    }

    private func expectTextCaptureScreen(
        isShown: Bool,
        in sut: some View,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let isFound = (try? sut.inspect().find(TextCaptureView.self)) != nil
        #expect(isFound == isShown, sourceLocation: sourceLocation)
    }
}

private extension View {
    func typeText(_ text: String) throws {
        try textEditor().setInput(text)
    }

    func camera() throws -> CameraView {
        try inspect().find(CameraView.self).actualView()
    }

    func usePhoto(_ image: UIImage) throws {
        try camera().makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: image]
        )
    }

    func callTraceScreenOnAppear() throws {
        try inspect().find(TraceView<PreparedPhoto>.self).vStack().callOnAppear()
    }

    func cameraErrorMessageOverTraceScreen() -> String? {
        try? inspect().find(TraceView<PreparedPhoto>.self).alert().title().string()
    }

    func cameraErrorMessage() -> String? {
        try? inspect().find(ViewType.Alert.self).title().string()
    }
}

private extension Trace {
    var firstText: String? {
        guard case .text(let content)? = blocks.first?.content else { return nil }
        return content.text
    }
}
