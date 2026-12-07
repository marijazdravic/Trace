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

struct TextCaptureViewTests {
    
    @Test
    func init_doesNotRequestSave() throws {
        var savedTexts = [String]()
        
        _ = TextCaptureView(onSave: { savedTexts.append($0)}, onClose: {})
        
        #expect(savedTexts.isEmpty)
    }
    
    @Test
    func done_savesTypedText() throws {
        var savedTexts = [String]()
        let sut = TextCaptureView(onSave: { savedTexts.append($0)}, onClose: {})
        
        try sut.textEditorAddText("an idea")
        try sut.doneButton().tap()
        
        #expect(savedTexts == ["an idea"])
    }
    
    @Test
    func done_isDisabledForBlankText() throws {
        let sut = TextCaptureView(onSave: { _ in }, onClose: {})
        
        try sut.textEditorAddText("  \n ")
        
        let doneButton = try sut.doneButton()
        #expect(doneButton.isDisabled())
    }
    
    @Test
    func done_requestsCloseAfterSaving() throws {
        var messages = [String]()
        let sut = makeSUT(
            onSave: { _ in messages.append("save")},
            onClose: { messages.append("close")})
        try sut.textEditorAddText("an idea")
        
        try sut.doneButton().tap()
        
        #expect(messages == ["save", "close"])
    }
    
    @Test
    func done_doesNotRequestCloseOnSaveFailure() throws {
        var closeRequests = 0
        let anyNSError = NSError(domain: "any", code: 0)
        let sut = makeSUT(
            onSave: { _ in throw anyNSError },
            onClose: { closeRequests += 1})
    
        try sut.textEditorAddText("an idea")
        try sut.doneButton().tap()
        
        #expect(closeRequests == 0)
    }
    
    @Test
    func done_showsErrorMessageOnSaveFailure() throws {
        let error = NSError(domain: "any error", code: 0)
        let expectedMessage = TextCaptureView.saveErrorMessage
        let sut = makeSUT(onSave: { _ in throw error})
        try sut.textEditorAddText("an unfinished idea")
        #expect(sut.errorMessage() == nil)

        try sut.doneButton().tap()

        #expect(sut.errorMessage() == expectedMessage)
    }

    @Test
    func done_keepsTypedTextOnSaveFailure() throws {
        let error = NSError(domain: "any error", code: 0)
        let sut = makeSUT(onSave: { _ in throw error })
        try sut.textEditorAddText("an unfinished idea")

        try sut.doneButton().tap()

        let typedText = try sut.typedText()
        #expect(typedText == "an unfinished idea")
    }

    // MARK: - Helpers
    
    private func makeSUT(
        onSave: @escaping (String) throws -> Void = { _ in },
        onClose: @escaping () -> Void = {}
    ) -> TextCaptureView {
        TextCaptureView(onSave: onSave, onClose: onClose)
    }
}

private extension TextCaptureView {
    @discardableResult
    func view<T: BaseViewType>(_ type: T.Type, withId identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
        }
    
    func textEditorAddText(_ text: String) throws {
        try view(ViewType.TextEditor.self, withId: "textEditor").setInput(text)
    }
    
    func doneButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: "doneButton")
    }
    
    func typedText() throws -> String {
        try view(ViewType.TextEditor.self, withId: "textEditor").input()
    }

    func errorMessage() -> String? {
        try? view(ViewType.Text.self, withId: "errorMessage").string()
    }
}
