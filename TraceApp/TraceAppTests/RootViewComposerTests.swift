//
//  RootViewComposerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Foundation
import SwiftUI
import Testing
import TraceCore
import TraceiOS
import ViewInspector
@testable import TraceApp

struct RootViewComposerTests {

    @Test
    func compose_showsStorageErrorWhenOpeningStoreFails() throws {
        let sut = makeSUT(openStore: { throw anyNSError() })

        let message = try sut.text(withId: AccessibilityID.storageErrorMessage)

        #expect(message == RootViewComposer.storageErrorMessage)
    }

    @Test
    func compose_showsCaptureScreenWhenOpeningStoreSucceeds() throws {
        let sut = makeSUT(openStore: { StoreSpy() })

        #expect(throws: Never.self) {
            try sut.inspect().find(CaptureView.self)
        }
    }

    @Test
    func retry_showsCaptureScreenWhenOpeningStoreSucceeds() throws {
        var attempts = 0
        let sut = makeSUT(openStore: {
            attempts += 1
            if attempts == 1 { throw anyNSError() }
            return StoreSpy()
        })
        #expect(attempts == 1)

        try sut.tapButton(withId: AccessibilityID.retryButton)

        #expect(attempts == 2)
        #expect(throws: Never.self) {
            try sut.inspect().find(CaptureView.self)
        }
    }

    @Test
    func tapText_showsErrorInsteadOfEditorOnDraftLoadFailure() throws {
        let store = StoreSpy()
        store.draftResult = .failure(anyNSError())
        let sut = makeSUT(openStore: { store })
        let capture = try sut.inspect().find(CaptureRootView.self).actualView()

        try capture.tapButton(withId: AccessibilityID.textOption)

        #expect(store.messages == [.retrieveDraft])
        #expect(try capture.inspect().findAll(TextCaptureView.self).isEmpty)
        _ = try capture.inspect().find(text: "Could not load your draft.")
    }

    @Test
    func retry_displaysStoredDraftAfterLoadFailure() throws {
        let store = StoreSpy()
        store.draftResult = .failure(anyNSError())
        let sut = makeSUT(openStore: { store })
        let capture = try sut.inspect().find(CaptureRootView.self).actualView()
        try capture.tapButton(withId: AccessibilityID.textOption)
        let draft = "stored draft"
        store.draftResult = .success(draft)

        try capture.inspect().find(button: "Try again").tap()

        #expect(store.messages == [.retrieveDraft, .retrieveDraft])
        #expect(try capture.inspect().find(ViewType.TextEditor.self).input() == draft)
    }

    @Test
    func cancel_dismissesDraftLoadErrorWithoutRetrying() throws {
        let store = StoreSpy()
        store.draftResult = .failure(anyNSError())
        let sut = makeSUT(openStore: { store })
        let capture = try sut.inspect().find(CaptureRootView.self).actualView()
        try capture.tapButton(withId: AccessibilityID.textOption)

        try capture.inspect().find(button: "Cancel").tap()

        #expect(capture.navigation.route == nil)
        #expect(store.messages == [.retrieveDraft])
    }

    @Test
    func done_requestsTraceInsertionAndDraftDiscardWithEditedText() throws {
        let store = StoreSpy()
        let draft = "stored draft"
        let edit = "edited draft"
        store.draftResult = .success(draft)
        let sut = makeSUT(openStore: { store })
        let capture = try sut.inspect().find(CaptureRootView.self).actualView()
        try capture.tapButton(withId: AccessibilityID.textOption)
        let editor = try capture.inspect().find(ViewType.TextEditor.self)
        try #require(editor.input() == draft)
        try editor.setInput(edit)

        try capture.tapButton(withId: AccessibilityID.doneButton)

        #expect(store.messages == [.retrieveDraft, .insertTraceAndDiscardDraft([.text(edit)])])
    }

    @Test
    func clearText_discardsStoredDraft() throws {
        let store = StoreSpy()
        store.draftResult = .success("stored draft")
        let sut = makeSUT(openStore: { store })
        let capture = try sut.inspect().find(CaptureRootView.self).actualView()
        try capture.tapButton(withId: AccessibilityID.textOption)
        let editor = try capture.inspect().find(ViewType.TextEditor.self)
        try #require(editor.input() == "stored draft")

        try editor.setInput("")

        #expect(store.messages == [.retrieveDraft, .deleteDraft])
    }

    @Test
    func onDisappear_savesTypedTextInDraftStore() throws {
        let store = StoreSpy()
        let text = "  first idea\nsecond idea  "
        let sut = makeSUT(openStore: { store })
        let capture = try sut.inspect().find(CaptureRootView.self).actualView()
        try capture.tapButton(withId: AccessibilityID.textOption)
        let editor = try capture.inspect().find(ViewType.TextEditor.self)
        try #require(editor.input().isEmpty)
        try editor.setInput(text)

        try capture.inspect().find(TextCaptureView.self).actualView().body.inspect().callOnDisappear()

        #expect(store.messages == [.retrieveDraft, .insertDraft(text)])
    }

    // MARK: - Helpers

    private func makeSUT(openStore: @escaping () throws -> AppStore) -> some View {
        RootViewComposer.composeRootView(openStore: openStore)
    }

    private nonisolated final class StoreSpy: AppStore {
        enum Message: Equatable {
            case retrieveDraft
            case insertTraceAndDiscardDraft([LocalBlockContent])
            case insertDraft(String)
            case deleteDraft
        }

        private(set) var messages = [Message]()
        var draftResult: Result<String?, Error> = .success(nil)

        func retrieveDraft() throws -> String? {
            messages.append(.retrieveDraft)
            return try draftResult.get()
        }

        func insertDraft(_ text: String) throws {
            messages.append(.insertDraft(text))
        }

        func deleteDraft() throws {
            messages.append(.deleteDraft)
        }

        func insertTraceAndDiscardDraft(_ trace: LocalTrace) throws {
            messages.append(.insertTraceAndDiscardDraft(trace.blocks.map(\.content)))
        }
    }
}
