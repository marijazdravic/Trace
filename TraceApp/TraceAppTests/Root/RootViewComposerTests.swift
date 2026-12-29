//
//  RootViewComposerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Foundation
import SwiftUI
import Synchronization
import Testing
import TraceCore
import TraceiOS
import UIKit
import ViewInspector
@testable import TraceApp

struct RootViewComposerTests {
    private let storedDraft = "stored draft"

    @Test
    func compose_showsStorageErrorWhenOpeningStoreFails() throws {
        let sut = makeSUT(openStore: { throw anyNSError() })

        let message = try sut.text(withId: StorageErrorView.AccessibilityID.storageErrorMessage)

        #expect(message == "Your saved data isn't available right now.")
    }

    @Test
    func openingStoreFailure_showsTryAgainButton() throws {
        let sut = makeSUT(openStore: { throw anyNSError() })

        let button = try sut.inspect().find(viewWithAccessibilityIdentifier: StorageErrorView.AccessibilityID.retryButton).button()

        let title = try button.labelView().text().string()

        #expect(title == tryAgainButtonTitle)
    }

    @Test
    func compose_showsCaptureScreenWhenOpeningStoreSucceeds() throws {
        let sut = makeSUT(openStore: { StoreSpy() })

        #expect(throws: Never.self) {
            try sut.inspect().find(CaptureView.self)
        }
    }

    @Test
    func tryAgainButtonAction_showsCaptureWhenTheStoreReopens() throws {
        var attempts = 0
        let sut = makeSUT(openStore: {
            attempts += 1
            if attempts == 1 { throw anyNSError() }
            return StoreSpy()
        })
        #expect(attempts == 1)

        try sut.tapButton(withId: StorageErrorView.AccessibilityID.retryButton)

        #expect(attempts == 2)
        #expect(throws: Never.self) {
            try sut.inspect().find(CaptureView.self)
        }
    }

    @Test
    func textButtonAction_showsErrorInsteadOfEditorOnDraftLoadFailure() throws {
        let store = StoreSpy()
        store.draftResult = .failure(anyNSError())
        let capture = try makeCaptureView(store: store)

        try capture.tapButton(withId: CaptureView.AccessibilityID.textOption)

        #expect(store.messages == [.retrieveDraft])
        #expect(try capture.inspect().findAll(TextCaptureView.self).isEmpty)
        _ = try capture.inspect().find(viewWithAccessibilityIdentifier: CaptureRootView.AccessibilityID.draftLoadErrorMessage)
    }

    @Test
    func doneButtonAction_savesTheEditedTextAsATraceAndClearsTheDraft() throws {
        let store = StoreSpy()
        let edit = "edited draft"
        store.draftResult = .success(storedDraft)
        let capture = try makeCaptureView(store: store)
        try capture.tapButton(withId: CaptureView.AccessibilityID.textOption)
        let editor = try capture.textEditor()
        try #require(editor.input() == storedDraft)
        try editor.setInput(edit)

        try capture.tapButton(withId: TextCaptureView.AccessibilityID.doneButton)

        #expect(store.messages == [.retrieveDraft, .insertTraceAndDiscardDraft(texts: [edit])])
    }

    @Test
    func clearText_discardsStoredDraft() throws {
        let store = StoreSpy()
        store.draftResult = .success(storedDraft)
        let capture = try makeCaptureView(store: store)
        try capture.tapButton(withId: CaptureView.AccessibilityID.textOption)
        let editor = try capture.textEditor()
        try #require(editor.input() == storedDraft)

        try editor.setInput(emptyText())

        #expect(store.messages == [.retrieveDraft, .deleteDraft])
    }

    @Test
    func onDisappear_savesTypedTextInDraftStore() throws {
        let store = StoreSpy()
        let textWithWhitespace = "  first idea\nsecond idea  "
        let capture = try makeCaptureView(store: store)
        try capture.tapButton(withId: CaptureView.AccessibilityID.textOption)
        let editor = try capture.textEditor()
        try #require(editor.input().isEmpty)
        try editor.setInput(textWithWhitespace)

        try capture.callTextCaptureOnDisappear()

        #expect(store.messages == [.retrieveDraft, .insertDraft(textWithWhitespace)])
    }

    @Test
    func usePhotoButtonAction_savesTheNewTraceAndItsPhoto() throws {
        let store = StoreSpy()
        let capture = try makeCaptureView(store: store)
        try capture.tapButton(withId: CaptureView.AccessibilityID.photoOption)

        try capture.inspect().find(CameraView.self).actualView().makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: anyImage()]
        )
        try capture.inspect().find(TraceView.self).vStack().callOnAppear()

        #expect(store.messages == [.insertTrace, .insertPhoto])
    }

    @Test
    func textChangedInTextEditor_savesDraftAfterTypingPause() throws {
        let scheduler = TestScheduler()
        let store = StoreSpy()
        let capture = try makeCaptureView(store: store, scheduler: scheduler)
        try capture.tapButton(withId: CaptureView.AccessibilityID.textOption)

        let text = "capture draft"
        try capture.textEditor().setInput(text)
        #expect(store.messages == [.retrieveDraft])

        scheduler.advance(by: .seconds(1))

        #expect(store.messages == [.retrieveDraft, .insertDraft(text)])
    }

    @Test
    func textChangedOnTraceScreen_savesTextBlockAfterTypingPause() throws {
        let scheduler = TestScheduler()
        let store = StoreSpy()
        let capture = try makeCaptureView(store: store, scheduler: scheduler)
        try capture.tapButton(withId: CaptureView.AccessibilityID.photoOption)
        try capture.inspect().find(CameraView.self).actualView().makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: anyImage()]
        )
        try capture.inspect().find(TraceView.self).vStack().callOnAppear()

        let text = "photo caption"
        try capture.textEditor().setInput(text)
        #expect(store.messages == [.insertTrace, .insertPhoto])

        scheduler.advance(by: .seconds(1))

        #expect(store.messages == [.insertTrace, .insertPhoto, .insertTextBlock(text)])
    }

    // MARK: - Helpers

    private func makeSUT(
        openStore: @escaping () throws -> CaptureStore,
        scheduler: TestScheduler = TestScheduler()
    ) -> some View {
        RootViewComposer.composeRootView(
            openStore: openStore,
            cameraAccess: { .authorized },
            requestCameraAccess: { _ in },
            backgroundWork: ImmediateBackgroundWork(),
            scheduleAutosave: scheduler.schedule,
            currentTime: { scheduler.currentInstant }
        )
    }

    private func makeCaptureView(store: CaptureStore, scheduler: TestScheduler = TestScheduler()) throws -> CaptureRootView {
        try makeSUT(openStore: { store }, scheduler: scheduler).inspect().find(CaptureRootView.self).actualView()
    }

    private nonisolated final class StoreSpy: CaptureStore {
        enum Message: Equatable, Sendable {
            case retrieveDraft
            case insertTraceAndDiscardDraft(texts: [String?])
            case insertDraft(String)
            case deleteDraft
            case insertTrace
            case insertPhoto
            case insertTextBlock(String)
        }

        private let recorded = Mutex<[Message]>([])
        private let draftResultStub = Mutex<Result<String?, Error>>(.success(nil))

        var messages: [Message] {
            recorded.withLock { $0 }
        }

        var draftResult: Result<String?, Error> {
            get { draftResultStub.withLock { $0 } }
            set { draftResultStub.withLock { $0 = newValue } }
        }

        func retrieveDraft() throws -> String? {
            recorded.withLock { $0.append(.retrieveDraft) }
            return try draftResult.get()
        }

        func insertDraft(_ text: String) throws {
            recorded.withLock { $0.append(.insertDraft(text)) }
        }

        func deleteDraft() throws {
            recorded.withLock { $0.append(.deleteDraft) }
        }

        func insertTraceAndDiscardDraft(_ trace: LocalTrace) throws {
            let message = Message.insertTraceAndDiscardDraft(texts: trace.blocks.map(Self.text))
            recorded.withLock { $0.append(message) }
        }

        func insert(_ trace: LocalTrace) throws {
            recorded.withLock { $0.append(.insertTrace) }
        }

        func retrieve(traceWith id: UUID) throws -> LocalTrace? {
            messages.contains(.insertTrace) ? LocalTrace(id: id, createdAt: Date(), blocks: []) : nil
        }

        func retrieve() throws -> [LocalTrace] {
            []
        }

        func delete(traceWith id: UUID) throws {}

        func delete(blockWith id: UUID) throws {}

        func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
            if let text = Self.text(of: block) {
                recorded.withLock { $0.append(.insertTextBlock(text)) }
            }
        }

        func updateText(_ text: String, ofBlockWith blockID: UUID) throws {}

        func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
            recorded.withLock { $0.append(.insertPhoto) }
        }

        func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data? {
            nil
        }

        private static func text(of block: LocalBlock) -> String? {
            guard case let .text(text) = block.content else { return nil }
            return text
        }
    }
}
