//
//  TextCaptureViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 07.12.2026..
//

import Foundation
import SwiftUI
import Testing
import TraceiOS
import ViewInspector
import TraceCore

struct TextCaptureViewTests {

    private let traceID = UUID()
    private let blockID = UUID()
    private let createdAt = Date()

    @Test
    func init_doesNotRequestSave() throws {
        let (_, spy) = makeSUT()

        #expect(spy.messages.isEmpty)
    }

    @Test
    func done_isDisabledForBlankText() throws {
        let (sut, _) = makeSUT()

        try sut.textEditorAddText("  \n ")

        let doneButton = try sut.doneButton()
        #expect(doneButton.isDisabled())
    }

    @Test
    func done_savesTraceThenRequestsClose() throws {
        let (sut, spy) = makeSUT()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected), .close])
    }

    @Test
    func done_doesNotRequestCloseOnSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected)])
    }

    @Test
    func done_showsErrorMessageOnSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())
        #expect(sut.errorMessage() == nil)

        try sut.tapDone()

        #expect(sut.errorMessage() == "Could not save. Try again.")
    }

    @Test
    func done_keepsTypedTextOnSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let typedText = try sut.typedText()
        #expect(typedText == anyText())
    }

    @Test
    func done_savesSameTraceOnRetry() throws {
        let (sut, spy) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError()), .success(())]
        try sut.textEditorAddText(anyText())
        try sut.tapDone()

        try sut.tapDone()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected), .save(expected), .close])
    }

    @Test
    func done_savesEditedTextWithSameIdentityOnRetry() throws {
        let (sut, spy) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError()), .success(())]
        try sut.textEditorAddText("a first version")
        try sut.tapDone()

        try sut.textEditorAddText("an edited version")
        try sut.tapDone()

        let first = try makeTrace(with: "a first version")
        let edited = try makeTrace(with: "an edited version")
        #expect(spy.messages == [.save(first), .save(edited), .close])
    }

    // MARK: - Helpers

    func makeSUT(initialText: String = "") -> (sut: TextCaptureView, spy: TextCaptureSpy) {
        let spy = TextCaptureSpy()
        let sut = TextCaptureUIComposer.composeTextCaptureView(
            save: spy.save,
            onClose: spy.close,
            onSaveDraft: spy.saveDraft,
            onDiscardDraft: spy.discardDraft,
            schedule: spy.schedule,
            initialText: initialText,
            traceID: traceID,
            blockID: blockID,
            createdAt: createdAt
        )
        return (sut, spy)
    }

    func makeTrace(with text: String) throws -> Trace {
        let content = try #require(TextContent(text))
        let block = Block(id: blockID, createdAt: createdAt, content: .text(content))
        return try #require(Trace(id: traceID, createdAt: createdAt, blocks: [block]))
    }

    final class TextCaptureSpy {
        enum Message: Equatable {
            case save(Trace)
            case close
            case saveDraft(String)
            case discardDraft
        }

        private(set) var messages = [Message]()
        var traceSaveResults: [Result<Void, Error>] = []
        var draftSaveResults: [Result<Void, Error>] = []
        var draftDiscardResults: [Result<Void, Error>] = []
        private var scheduled: [(() -> Void)?] = []

        func save(_ trace: Trace) throws {
            messages.append(.save(trace))
            try consumeNextResult(&traceSaveResults)
        }

        func close() {
            messages.append(.close)
        }

        func discardDraft() throws {
            messages.append(.discardDraft)
            try consumeNextResult(&draftDiscardResults)
        }
        
        func saveDraft(_ draft: String) throws {
            messages.append(.saveDraft(draft))
            try consumeNextResult(&draftSaveResults)
        }

        private func consumeNextResult(_ results: inout [Result<Void, Error>]) throws {
            guard !results.isEmpty else { return }
            try results.removeFirst().get()
        }
        
        func schedule(_ action: @escaping () -> Void) -> () -> Void {
            let index = scheduled.count
            scheduled.append(action)
            return { self.scheduled[index] = nil }
        }

        func fireTimer(at index: Int) {
            guard scheduled.indices.contains(index) else {
                Issue.record("No timer scheduled at index \(index)")
                return
            }

            let action = scheduled[index]
            scheduled[index] = nil
            action?()
        }

        func fireAllTimers() {
            scheduled.indices.forEach { fireTimer(at: $0) }
        }
    }

    func anyNSError() -> NSError {
        NSError(domain: "any error", code: 0)
    }

    func anyText() -> String {
        "any text"
    }
}

extension TextCaptureView {
    func textEditorAddText(_ text: String) throws {
        try textEditor().setInput(text)
    }

    func typedText() throws -> String {
        try textEditor().input()
    }

    func tapDone() throws {
        try doneButton().tap()
    }

    func callOnDisappear() throws {
        try inspect().vStack().callOnDisappear()
    }

    func callScenePhaseChange(to phase: ScenePhase) throws {
        try inspect().vStack().callOnChange(oldValue: ScenePhase.active, newValue: phase)
    }

    func doneButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: AccessibilityID.doneButton)
    }

    func errorMessage() -> String? {
        try? view(ViewType.Text.self, withId: AccessibilityID.errorMessage).string()
    }

    private func textEditor() throws -> InspectableView<ViewType.TextEditor> {
        try view(ViewType.TextEditor.self, withId: AccessibilityID.textEditor)
    }

    private func view<T: BaseViewType>(_ type: T.Type, withId identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
    }
}
