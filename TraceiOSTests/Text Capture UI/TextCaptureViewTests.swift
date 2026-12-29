//
//  TextCaptureViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 07.12.2026..
//

import Testing
import TraceCore
import TraceiOS
import ViewInspector

struct TextCaptureViewTests {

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
    func doneButtonAction_savesTheTextThenClosesTheEditor() throws {
        let (sut, spy, _) = makeSUT()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(spy.messages == [.save(anyText()), .close])
    }

    @Test
    func doneButtonAction_keepsTheEditorOpenWhenSavingFails() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(spy.messages == [.save(anyText())])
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
    func doneButtonAction_savesTheSameTextWhenRetried() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError()), .success(())]
        try sut.textEditorAddText(anyText())
        try sut.tapDone()

        try sut.tapDone()

        #expect(spy.messages == [.save(anyText()), .save(anyText()), .close])
    }

    @Test
    func doneButtonAction_savesTheEditedTextWhenRetried() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError()), .success(())]
        let firstVersion = "a first version"
        let editedVersion = "an edited version"
        try sut.textEditorAddText(firstVersion)
        try sut.tapDone()

        try sut.textEditorAddText(editedVersion)
        try sut.tapDone()

        #expect(spy.messages == [.save(firstVersion), .save(editedVersion), .close])
    }

    // MARK: - Helpers

    func makeSUT(
        initialText: String = emptyText()
    ) -> (sut: TextCaptureView, spy: TextCaptureSpy, scheduler: TestScheduler) {
        let spy = TextCaptureSpy()
        let scheduler = TestScheduler()
        let autosave = TextAutosave(
            initialText: initialText,
            save: spy.saveDraft,
            discard: spy.discardDraft,
            schedule: scheduler.schedule,
            currentTime: { scheduler.currentInstant }
        )
        let sut = TextCaptureView(model: TextCaptureViewModel(
            saveTrace: spy.save,
            onClose: spy.close,
            autosave: autosave
        ))
        return (sut, spy, scheduler)
    }
}
