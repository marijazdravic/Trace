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

        _ = makeSUT(onSave: { savedTexts.append($0) })

        #expect(savedTexts.isEmpty)
    }

    @Test
    func done_savesTypedText() throws {
        let text = "an idea"
        var savedTexts = [String]()
        let sut = makeSUT(onSave: { savedTexts.append($0) })
        try sut.textEditorAddText(text)

        try sut.tapDone()

        #expect(savedTexts == [text])
    }

    @Test
    func done_isDisabledForBlankText() throws {
        let sut = makeSUT()

        try sut.textEditorAddText("  \n ")

        let doneButton = try sut.doneButton()
        #expect(doneButton.isDisabled())
    }

    @Test
    func done_requestsCloseAfterSaving() throws {
        var messages = [String]()
        let sut = makeSUT(
            onSave: { _ in messages.append("save") },
            onClose: { messages.append("close") })
        try sut.textEditorAddText("an idea")

        try sut.tapDone()

        #expect(messages == ["save", "close"])
    }

    @Test
    func done_doesNotRequestCloseOnSaveFailure() throws {
        var closeRequests = 0
        let error = anyNSError()
        let sut = makeSUT(
            onSave: { _ in throw error },
            onClose: { closeRequests += 1 })
        try sut.textEditorAddText("an idea")

        try sut.tapDone()

        #expect(closeRequests == 0)
    }

    @Test
    func done_showsErrorMessageOnSaveFailure() throws {
        let error = anyNSError()
        let sut = makeSUT(onSave: { _ in throw error })
        try sut.textEditorAddText("an unfinished idea")
        #expect(sut.errorMessage() == nil)

        try sut.tapDone()

        #expect(sut.errorMessage() == TextCaptureView.saveErrorMessage)
    }

    @Test
    func done_keepsTypedTextOnSaveFailure() throws {
        let text = "an unfinished idea"
        let error = anyNSError()
        let sut = makeSUT(onSave: { _ in throw error })
        try sut.textEditorAddText(text)

        try sut.tapDone()

        let typedText = try sut.typedText()
        #expect(typedText == text)
    }

    // MARK: - Helpers

    private func makeSUT(
        onSave: @escaping (String) throws -> Void = { _ in },
        onClose: @escaping () -> Void = {}
    ) -> TextCaptureView {
        TextCaptureView(onSave: onSave, onClose: onClose)
    }

    private func anyNSError() -> NSError {
        NSError(domain: "any error", code: 0)
    }
}

private extension TextCaptureView {
    func textEditorAddText(_ text: String) throws {
        try textEditor().setInput(text)
    }

    func typedText() throws -> String {
        try textEditor().input()
    }

    func tapDone() throws {
        try doneButton().tap()
    }

    func doneButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: "doneButton")
    }

    func errorMessage() -> String? {
        try? view(ViewType.Text.self, withId: "errorMessage").string()
    }

    private func textEditor() throws -> InspectableView<ViewType.TextEditor> {
        try view(ViewType.TextEditor.self, withId: "textEditor")
    }

    private func view<T: BaseViewType>(_ type: T.Type, withId identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
    }
}
