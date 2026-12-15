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
    func textChange_doesNotRequestDraftSaveBeforeDelay() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyText() + " edit"

        try sut.textEditorAddText(edit)
        
        #expect(spy.messages.isEmpty)
    }

    @Test
    func textChange_requestsDraftSaveAfterDelay() async throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyText() + " edit"

        try sut.textEditorAddText(edit)
        try await Task.sleep(for: .seconds(1.1))
        
        #expect(spy.messages == [.saveDraft(edit)])
    }
}
