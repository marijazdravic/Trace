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

    @Test
    func init_doesNotRequestSave() throws {
        var savedTraces = [Trace]()

        _ = makeSUT(save: { savedTraces.append($0) })

        #expect(savedTraces.isEmpty)
    }

    @Test
    func done_savesTraceWithTypedText() throws {
        var savedTraces = [Trace]()
        let sut = makeSUT(save: { savedTraces.append($0) })
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(savedTraces.count == 1)
        let content = savedTraces.first?.blocks.first?.content
        let expectedText = try #require(TextContent(anyText()))
        #expect(content == BlockContent.text(expectedText))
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
            onClose: { messages.append("close") },
            save: { _ in messages.append("save") })
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(messages == ["save", "close"])
    }

    @Test
    func done_doesNotRequestCloseOnSaveFailure() throws {
        var closeRequests = 0
        let sut = makeSUT(
            onClose: { closeRequests += 1 },
            save: { _ in throw anyNSError() })
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(closeRequests == 0)
    }

    @Test
    func done_showsErrorMessageOnSaveFailure() throws {
        let sut = makeSUT(save: { _ in throw anyNSError() })
        try sut.textEditorAddText(anyText())
        #expect(sut.errorMessage() == nil)

        try sut.tapDone()

        #expect(sut.errorMessage() == TextCaptureViewModel.saveErrorMessage)
    }

    @Test
    func done_keepsTypedTextOnSaveFailure() throws {
        let sut = makeSUT(save: { _ in throw anyNSError() })
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let typedText = try sut.typedText()
        #expect(typedText == anyText())
    }
    @Test
    func done_retriesSavingSameTextAfterFailure() throws {
        var savedContents = [BlockContent?]()
        let sut = makeSUT(save: {
            savedContents.append($0.blocks.first?.content)
            if savedContents.count == 1 { throw anyNSError() }
        })
        try sut.textEditorAddText(anyText())
        let expectedText = try #require(TextContent(anyText()))
        let expected = BlockContent.text(expectedText)

        try sut.tapDone()
        #expect(savedContents == [expected])

        try sut.tapDone()
        #expect(savedContents == [expected, expected])
    }
    // MARK: - Helpers

    private func makeSUT(
        onSave : @escaping (String) throws -> Void = { _ in },
        onClose: @escaping () -> Void = {},
        save: @escaping (Trace) throws -> Void = { _ in }
    ) -> TextCaptureView {
        TextCaptureUIComposer
            .composeTextCaptureView(onSave: onSave, save: save, onClose: onClose)
    }

    private func anyNSError() -> NSError {
        NSError(domain: "any error", code: 0)
    }
    
    private func anyText() -> String {
        "any text"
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
