//
//  TextCaptureViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 07.12.2026..
//

import Foundation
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
        let (_, spy, _) = makeSUT()

        #expect(spy.messages.isEmpty)
    }

    @Test
    func done_isDisabledForBlankText() throws {
        let (sut, _, _) = makeSUT()

        try sut.textEditorAddText("  \n ")

        let doneButton = try sut.doneButton()
        #expect(doneButton.isDisabled())
    }

    @Test
    func doneButtonAction_savesTheTraceThenClosesTheEditor() throws {
        let (sut, spy, _) = makeSUT()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected), .close])
    }

    @Test
    func doneButtonAction_keepsTheEditorOpenWhenSavingFails() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected)])
    }

    @Test
    func doneButtonAction_showsAnErrorWhenSavingFails() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())
        #expect(sut.errorMessage() == nil)

        try sut.tapDone()

        #expect(sut.errorMessage() == "Could not save. Try again.")
    }

    @Test
    func doneButtonAction_keepsTypedTextWhenSavingFails() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let typedText = try sut.typedText()
        #expect(typedText == anyText())
    }

    @Test
    func doneButtonAction_savesTheSameTraceWhenRetried() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError()), .success(())]
        try sut.textEditorAddText(anyText())
        try sut.tapDone()

        try sut.tapDone()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected), .save(expected), .close])
    }

    @Test
    func doneButtonAction_savesEditedTextInTheSameTraceWhenRetried() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError()), .success(())]
        let firstVersion = "a first version"
        let editedVersion = "an edited version"
        try sut.textEditorAddText(firstVersion)
        try sut.tapDone()

        try sut.textEditorAddText(editedVersion)
        try sut.tapDone()

        let first = try makeTrace(with: firstVersion)
        let edited = try makeTrace(with: editedVersion)
        #expect(spy.messages == [.save(first), .save(edited), .close])
    }

    // MARK: - Helpers

    func makeSUT(
        initialText: String = ""
    ) -> (sut: TextCaptureView, spy: TextCaptureSpy, scheduler: TestScheduler) {
        let spy = TextCaptureSpy()
        let scheduler = TestScheduler()
        let sut = TextCaptureUIComposer.composeTextCaptureView(
            save: spy.save,
            onClose: spy.close,
            onSaveDraft: spy.saveDraft,
            onDiscardDraft: spy.discardDraft,
            schedule: scheduler.schedule,
            currentTime: { scheduler.currentInstant },
            initialText: initialText,
            traceID: traceID,
            blockID: blockID,
            createdAt: createdAt
        )
        return (sut, spy, scheduler)
    }

    func makeTrace(with text: String) throws -> Trace {
        let content = try #require(TextContent(text))
        let block = Block(id: blockID, createdAt: createdAt, content: .text(content))
        return try #require(Trace(id: traceID, createdAt: createdAt, blocks: [block]))
    }
}
