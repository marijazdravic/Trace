//
//  TextCaptureViewTests+Autosave.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Testing

extension TextCaptureViewTests {

    @Test
    func init_showsInitialText() throws {
        let (sut, _) = makeSUT(initialText: anyText())

        #expect(try sut.typedText() == anyText())
    }

    @Test
    func init_withInitialText_doesNotRequestDraftSave() {
        let (_, spy) = makeSUT(initialText: anyText())
        
        spy.waitForTimer()

        #expect(spy.messages.isEmpty)
    }

    @Test
    func textChange_doesNotRequestDraftSaveBeforeDelay() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyText() + " edit"

        try sut.textEditorAddText(edit)
        
        #expect(spy.messages.isEmpty)
    }

    @Test
    func textChange_requestsDraftSaveAfterDelay() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyText() + " edit"

        try sut.textEditorAddText(edit)
        spy.waitForTimer()
        
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func textChange_restartsDraftSaveDelayOnNextEdit() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let firstEdit = anyText() + " first edit"
        let secondEdit = anyText() + " second edit"
        try sut.textEditorAddText(firstEdit)
        
        try sut.textEditorAddText(secondEdit)
        spy.waitForTimer()

        #expect(spy.messages == [.saveDraft(secondEdit)])
    }

    @Test
    func textCleared_requestsDraftDiscardImmediately() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = ""
        
        try sut.textEditorAddText(edit)
        spy.waitForTimer()

        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func blankText_requestsDraftDiscardImmediately() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = "  "
        
        try sut.textEditorAddText(edit)
        spy.waitForTimer()

        #expect(spy.messages == [.discardDraft])
    }
}
