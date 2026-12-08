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
        let (_, spy) = makeSUT()

        #expect(spy.messages.isEmpty)
    }

    @Test
    func done_savesTraceWithTypedText() throws {
        let (sut, spy) = makeSUT()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(spy.receivedTraces.count == 1)
        let content = spy.receivedTraces.first?.blocks.first?.content
        let expectedText = try #require(TextContent(anyText()))
        #expect(content == BlockContent.text(expectedText))
    }

    @Test
    func done_isDisabledForBlankText() throws {
        let (sut, _) = makeSUT()

        try sut.textEditorAddText("  \n ")

        let doneButton = try sut.doneButton()
        #expect(doneButton.isDisabled())
    }

    @Test
    func done_requestsCloseAfterSaving() throws {
        let (sut, spy) = makeSUT()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(spy.messages == [.save, .close])
    }

    @Test
    func done_doesNotRequestCloseOnSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.saveError = anyNSError()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        #expect(spy.messages == [.save])
    }

    @Test
    func done_showsErrorMessageOnSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.saveError = anyNSError()
        try sut.textEditorAddText(anyText())
        #expect(sut.errorMessage() == nil)

        try sut.tapDone()

        #expect(sut.errorMessage() == TextCaptureViewModel.saveErrorMessage)
    }

    @Test
    func done_keepsTypedTextOnSaveFailure() throws {
        let (sut, spy) = makeSUT()
        spy.saveError = anyNSError()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()

        let typedText = try sut.typedText()
        #expect(typedText == anyText())
    }

    @Test
    func done_retriesSavingSameTextAfterFailure() throws {
        let (sut, spy) = makeSUT()
        spy.saveError = anyNSError()
        try sut.textEditorAddText(anyText())

        try sut.tapDone()
        #expect(spy.savedTexts == [anyText()])

        spy.saveError = nil
        try sut.tapDone()
        #expect(spy.savedTexts == [anyText(), anyText()])
    }
    
    @Test
    func done_savesSameTraceOnRetry() throws {
        let (sut, spy) = makeSUT()
        spy.saveError = anyNSError()
        try sut.textEditorAddText(anyText())
        try sut.tapDone()

        spy.saveError = nil
        try sut.tapDone()

        #expect(spy.receivedTraces.count == 2)
        #expect(spy.receivedTraces.first == spy.receivedTraces.last)
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: TextCaptureView, spy: TextCaptureSpy) {
        let spy = TextCaptureSpy()
        let sut = TextCaptureUIComposer.composeTextCaptureView(save: spy.save, onClose: spy.close)
        return (sut, spy)
    }

    private final class TextCaptureSpy {
        enum Message: Equatable {
            case save
            case close
        }

        private(set) var messages = [Message]()
        private(set) var receivedTraces = [Trace]()
        
        var saveError: Error?

        var savedTexts: [String] {
            receivedTraces.flatMap(\.blocks).compactMap { block -> String? in
                guard case let .text(content) = block.content else { return nil }
                return content.text
            }
        }

        func save(_ trace: Trace) throws {
            messages.append(.save)
            receivedTraces.append(trace)
            if let saveError { throw saveError }
        }

        func close() {
            messages.append(.close)
        }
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
