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
    private let cameraErrorMessage = "The camera isn't available."
    private let cancelButtonTitle = "Cancel"
    
    @Test
    func textButtonAction_showsTextCaptureScreen() throws {
        let sut = makeSUT()
        
        expectTextCaptureScreen(isShown: false, in: sut)
        
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        
        expectTextCaptureScreen(isShown: true, in: sut)
    }
    
    @Test
    func textButtonAction_displaysStoredDraft() throws {
        let draft = anyText()
        let sut = makeSUT(loadDraft: { draft })

        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)

        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func textButtonAction_displaysEmptyEditorWhenNoDraftExists() throws {
        let sut = makeSUT(loadDraft: { nil })

        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)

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
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try #require(sut.textEditor().input() == draft)
        try sut.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)

        draft = "another draft"
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)

        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func tryAgainButtonAction_displaysTheStoredDraftAfterLoadingFails() throws {
        var attempts = 0
        let draft = anyText()
        let sut = makeSUT(loadDraft: {
            attempts += 1
            if attempts == 1 { throw anyNSError() }
            return draft
        })
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try #require(attempts == 1)

        try sut.tapButton(withId: CaptureRootView.AccessibilityID.retryButton)

        #expect(attempts == 2)
        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func textButtonAction_showsErrorWithTryAgainAndCancelWhenTextCannotBeLoaded() throws {
        let sut = makeSUT(loadDraft: { throw anyNSError() })

        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)

        _ = try sut.inspect().find(text: "Something went wrong.")
        #expect(try sut.buttonTitle(withId: CaptureRootView.AccessibilityID.retryButton) == tryAgainButtonTitle)
        #expect(try sut.buttonTitle(withId: CaptureRootView.AccessibilityID.cancelButton) == cancelButtonTitle)
    }

    @Test
    func cancelButtonAction_dismissesTheDraftLoadErrorWithoutRetrying() throws {
        var attempts = 0
        let sut = makeSUT(loadDraft: {
            attempts += 1
            throw anyNSError()
        })
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        _ = try sut.inspect().find(viewWithAccessibilityIdentifier: CaptureRootView.AccessibilityID.draftLoadErrorMessage)

        try sut.tapButton(withId: CaptureRootView.AccessibilityID.cancelButton)

        #expect(try sut.inspect().findAll(where: {
            try $0.accessibilityIdentifier() == CaptureRootView.AccessibilityID.draftLoadErrorMessage
        }).isEmpty)
        expectTextCaptureScreen(isShown: false, in: sut)
        #expect(attempts == 1)
    }

    @Test
    func onDisappear_requestsDraftSaveWithTypedText() throws {
        var savedDrafts = [String]()
        let sut = makeSUT(saveDraft: { savedDrafts.append($0.text) })
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try sut.typeText(anyText())

        try sut.callTextCaptureOnDisappear()

        #expect(savedDrafts == [anyText()])
    }

    @Test
    func clearText_requestsDraftDiscard() throws {
        var discardCount = 0
        let sut = makeSUT(loadDraft: { anyText() }, discardDraft: { discardCount += 1 })
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try #require(discardCount == 0)

        try sut.typeText(emptyText())

        #expect(discardCount == 1)
    }

    @Test
    func doneButtonAction_closesTheTextEditor() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try sut.typeText(anyText())
        
        try sut.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)
        
        expectTextCaptureScreen(isShown: false, in: sut)
    }
    
    @Test
    func doneButtonAction_savesTheTraceWithTypedText() throws {
        var savedTraces = [Trace]()
        let sut = makeSUT(save: { savedTraces.append($0) })
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try sut.typeText(anyText())
        
        try sut.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)
        
        #expect(savedTraces.count == 1)
        #expect(savedTraces.first?.firstText == anyText())
        #expect(savedTraces.first?.blocks.first?.createdAt == savedTraces.first?.createdAt)
    }
    
    @Test
    func doneButtonAction_savesEditedTextInTheSameTraceWhenRetried() throws {
        var requestedTraces = [Trace]()
        let sut = makeSUT(save: {
            requestedTraces.append($0)
            if requestedTraces.count == 1 { throw anyNSError() }
        })
        let editedText = "an edited text"
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try sut.typeText(anyText())
        try sut.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)
        let first = try #require(requestedTraces.first)

        try sut.typeText(editedText)
        try sut.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)

        #expect(requestedTraces == [first, try first.replacingText(with: editedText)])
    }

    @Test
    func doneButtonAction_keepsTheTextEditorOpenWhenSavingFails() throws {
        let sut = makeSUT(save: { _ in throw anyNSError() })
        try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        try sut.typeText(anyText())

        try sut.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)

        expectTextCaptureScreen(isShown: true, in: sut)
    }
    
    @Test
    func textCapture_doesNotLeakNavigationWhileSheetIsOpen() throws {
        weak var weakNavigation: CaptureNavigation?

        do {
            let sut = makeSUT()
            weakNavigation = sut.navigation
            try sut.tapButton(withId: CaptureView.AccessibilityID.textOption)
        }

        #expect(weakNavigation == nil)
    }

    // MARK: - Camera

    @Test
    func photoButtonAction_showsCameraWithCameraAccess() throws {
        let sut = makeSUT(cameraAccess: { .authorized })
        expectCamera(isShown: false, in: sut)

        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)

        expectCamera(isShown: true, in: sut)
    }

    @Test
    func photoButtonAction_asksForUndecidedAccessAndShowsCameraOnGrant() throws {
        var accessAnswers = [@MainActor (Bool) -> Void]()
        let sut = makeSUT(cameraAccess: { .notDetermined }, requestCameraAccess: { accessAnswers.append($0) })

        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try #require(accessAnswers.count == 1)
        expectCamera(isShown: false, in: sut)

        accessAnswers[0](true)
        expectCamera(isShown: true, in: sut)
    }

    @Test
    func cameraAccessRefusedOnFirstRequest_keepsCaptureScreenOpenWithoutError() throws {
        var accessAnswers = [@MainActor (Bool) -> Void]()
        let sut = makeSUT(cameraAccess: { .notDetermined }, requestCameraAccess: { accessAnswers.append($0) })
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try #require(accessAnswers.count == 1)

        accessAnswers[0](false)

        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessage() == nil)
    }

    @Test(arguments: [CameraAccess.denied, .unavailable])
    func photoButtonAction_showsCameraErrorWithoutCameraAccess(access: CameraAccess) throws {
        let sut = makeSUT(cameraAccess: { access })

        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)

        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessage() == cameraErrorMessage)
    }

    @Test
    func cancelButtonAction_returnsToCaptureWithoutSavingFromTheCamera() throws {
        var savedTraces = [Trace]()
        let traceStore = TraceScreenStoreSpy()
        let sut = makeSUT(save: { savedTraces.append($0) }, traceStore: traceStore)
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)

        try sut.camera().makeCoordinator().imagePickerControllerDidCancel(UIImagePickerController())

        expectCamera(isShown: false, in: sut)
        #expect(savedTraces.isEmpty)
        #expect(traceStore.messages.isEmpty)
    }

    @Test
    func usePhotoButtonAction_showsTheTraceWithThePhotoAndPreservesTheDraft() throws {
        var draftRequestCount = 0
        let sut = makeSUT(
            loadDraft: { draftRequestCount += 1; return nil },
            saveDraft: { _ in draftRequestCount += 1 },
            discardDraft: { draftRequestCount += 1 }
        )
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)

        try sut.camera().makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: anyImage()]
        )

        expectCamera(isShown: false, in: sut)
        #expect((try? sut.inspect().find(TraceView.self)) != nil)
        #expect(draftRequestCount == 0)
    }

    @Test
    func homeButtonAction_closesTheTraceScreenAfterThePhotoIsSaved() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()

        try sut.tapButton(withId: TraceView.AccessibilityID.homeButton)

        expectTraceScreen(isShown: false, in: sut)
    }

    @Test
    func addPhotoButtonAction_opensTheCameraOverTheTraceScreen() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        expectCamera(isShown: false, in: sut)

        try sut.tapButton(withId: TraceView.AccessibilityID.addPhotoButton)

        expectTraceScreen(isShown: true, in: sut)
        expectCamera(isShown: true, in: sut)
    }

    @Test
    func cancelButtonAction_returnsToTheSameTraceWithoutAddingAPhoto() throws {
        let store = TraceScreenStoreSpy()
        let sut = makeSUT(traceStore: store)
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        try sut.tapButton(withId: TraceView.AccessibilityID.addPhotoButton)
        let messagesBeforeCancel = store.messages

        try sut.camera().makeCoordinator().imagePickerControllerDidCancel(UIImagePickerController())

        expectCamera(isShown: false, in: sut)
        expectTraceScreen(isShown: true, in: sut)
        #expect(store.messages == messagesBeforeCancel)
    }

    @Test
    func usePhotoButtonAction_addsThePhotoToTheSameTrace() throws {
        let store = TraceScreenStoreSpy()
        let sut = makeSUT(traceStore: store)
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        try sut.tapButton(withId: TraceView.AccessibilityID.addPhotoButton)
        let traceID = try store.firstInsertedTrace().id

        try sut.usePhoto(anyImage())

        expectCamera(isShown: false, in: sut)
        #expect(try sut.inspect().findAll(ViewType.Image.self, where: {
            try $0.accessibilityIdentifier() == TraceView.AccessibilityID.capturedImage
        }).count == 2)
        #expect(try store.insertedBlock(at: 2).traceID == traceID)
    }

    @Test(arguments: [CameraAccess.denied, .unavailable])
    func addPhotoButtonAction_showsTheCameraErrorWhenAccessIsUnavailable(access: CameraAccess) throws {
        var currentAccess = CameraAccess.authorized
        let sut = makeSUT(cameraAccess: { currentAccess })
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        currentAccess = access

        try sut.tapButton(withId: TraceView.AccessibilityID.addPhotoButton)

        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessageOverTraceScreen() == cameraErrorMessage)
    }

    @Test
    func cameraAccessRefusedOnFirstRequest_keepsTraceScreenOpenWithoutError() throws {
        var currentAccess = CameraAccess.authorized
        var accessAnswers = [@MainActor (Bool) -> Void]()
        let sut = makeSUT(cameraAccess: { currentAccess }, requestCameraAccess: { accessAnswers.append($0) })
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try sut.usePhoto(anyImage())
        try sut.callTraceScreenOnAppear()
        currentAccess = .notDetermined
        try sut.tapButton(withId: TraceView.AccessibilityID.addPhotoButton)
        try #require(accessAnswers.count == 1)

        accessAnswers[0](false)

        expectTraceScreen(isShown: true, in: sut)
        expectCamera(isShown: false, in: sut)
        #expect(sut.cameraErrorMessageOverTraceScreen() == nil)
    }

    @Test
    func homeButtonAction_releasesTheTraceScreenModelAndCapturedImage() throws {
        weak var weakImage: UIImage?
        weak var weakViewModel: TraceViewModel<Image>?
        let sut = makeSUT()
        try sut.tapButton(withId: CaptureView.AccessibilityID.photoOption)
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

        try sut.tapButton(withId: TraceView.AccessibilityID.homeButton)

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
        backgroundWork: BackgroundWork = ImmediateBackgroundWork(),
        scheduler: TestScheduler = TestScheduler()
    ) -> CaptureRootView {
        CaptureViewComposer.composeCaptureView(
            save: save,
            loadDraft: loadDraft,
            saveDraft: saveDraft,
            discardDraft: discardDraft,
            cameraAccess: cameraAccess,
            requestCameraAccess: requestCameraAccess,
            scheduleAutosave: scheduler.schedule,
            currentTime: { scheduler.currentInstant },
            makeTraceScreen: { image, onClose in
                TraceViewComposer.composeTraceScreenHost(
                    capturedImage: image,
                    store: traceStore,
                    backgroundWork: backgroundWork,
                    cameraAccess: cameraAccess,
                    requestCameraAccess: requestCameraAccess,
                    scheduleAutosave: scheduler.schedule,
                    currentTime: { scheduler.currentInstant },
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
        let isFound = (try? sut.inspect().find(TraceView.self)) != nil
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
        try inspect().find(TraceView.self).vStack().callOnAppear()
    }

    func cameraErrorMessageOverTraceScreen() -> String? {
        try? inspect().find(TraceView.self).alert().title().string()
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

    func replacingText(with text: String) throws -> Trace {
        let block = try #require(blocks.first)
        let content = try #require(TextContent(text))
        let editedBlock = Block(id: block.id, createdAt: block.createdAt, content: .text(content))
        return try #require(Trace(id: id, createdAt: createdAt, blocks: [editedBlock]))
    }
}
