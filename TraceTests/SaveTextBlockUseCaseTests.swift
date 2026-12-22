//
//  SaveTextBlockUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing
import TraceCore

struct SaveTextBlockUseCaseTests {
    @Test
    func addTextBlock_requestsInsertionOfATextBlockIntoTheTrace() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()

        try sut.addTextBlock(id: blockID, createdAt: anyDate(), text: anyTextContent(), toTraceWith: traceID)

        #expect(store.receivedMessages == [
            .insert(anyLocalTextBlock(id: blockID, text: anyText(), createdAt: anyDate()), intoTraceWith: traceID)
        ])
    }

    @Test
    func addTextBlock_failsOnInsertionError() {
        let (sut, store) = makeSUT()
        store.completeInsertion(with: anyNSError())

        #expect(throws: BlockLoader.SaveError.failed) {
            try sut.addTextBlock(id: UUID(), createdAt: anyDate(), text: anyTextContent(), toTraceWith: UUID())
        }
    }

    @Test
    func replaceText_requestsTheTextUpdateOfTheBlock() throws {
        let blockID = UUID()
        let (sut, store) = makeSUT()

        try sut.replaceText(with: anyTextContent("new text"), ofBlockWith: blockID)

        #expect(store.receivedMessages == [.updateText("new text", ofBlockWith: blockID)])
    }

    @Test
    func replaceText_failsOnUpdateError() {
        let (sut, store) = makeSUT()
        store.completeTextUpdate(with: anyNSError())

        #expect(throws: BlockLoader.SaveError.failed) {
            try sut.replaceText(with: anyTextContent(), ofBlockWith: UUID())
        }
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: BlockLoader, store: BlockStoreSpy) {
        let store = BlockStoreSpy()
        let sut = BlockLoader(store: store)
        return (sut, store)
    }
}
