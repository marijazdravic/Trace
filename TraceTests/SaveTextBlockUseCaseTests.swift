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
    func saveTextBlock_requestsInsertionOfATextBlockIntoTheTrace() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyLocalTrace(id: traceID))

        try sut.saveTextBlock(id: blockID, createdAt: anyDate(), text: anyTextContent(), toTraceWith: traceID)

        #expect(store.receivedMessages == [
            .retrieveTrace(with: traceID),
            .insert(anyLocalTextBlock(id: blockID, text: anyText(), createdAt: anyDate()), intoTraceWith: traceID)
        ])
    }

    @Test
    func saveTextBlock_createsTheTraceWhenItDoesNotExist() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()

        try sut.saveTextBlock(id: blockID, createdAt: anyDate(), text: anyTextContent(), toTraceWith: traceID)

        let textBlock = anyLocalTextBlock(id: blockID, text: anyText(), createdAt: anyDate())
        #expect(store.receivedMessages == [
            .retrieveTrace(with: traceID),
            .insert(anyLocalTrace(id: traceID, createdAt: anyDate(), blocks: [textBlock]))
        ])
    }

    @Test
    func saveTextBlock_updatesTheTextOfABlockThatTheTraceAlreadyHas() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()
        let savedBlock = anyLocalTextBlock(id: blockID, text: "saved text", createdAt: anyDate())
        store.completeRetrieval(with: anyLocalTrace(id: traceID, blocks: [savedBlock]))

        try sut.saveTextBlock(id: blockID, createdAt: anyDate(), text: anyTextContent(), toTraceWith: traceID)

        #expect(store.receivedMessages == [
            .retrieveTrace(with: traceID),
            .updateText(anyText(), ofBlockWith: blockID)
        ])
    }

    @Test
    func saveTextBlock_addsABlockWhenTheTraceHasOnlyAnotherTextBlock() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyLocalTrace(id: traceID, blocks: [anyLocalTextBlock()]))

        try sut.saveTextBlock(id: blockID, createdAt: anyDate(), text: anyTextContent(), toTraceWith: traceID)

        #expect(store.receivedMessages == [
            .retrieveTrace(with: traceID),
            .insert(anyLocalTextBlock(id: blockID, text: anyText(), createdAt: anyDate()), intoTraceWith: traceID)
        ])
    }

    @Test
    func saveTextBlock_failsOnRetrievalError() {
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyNSError())

        #expect(throws: TraceLoader.SaveError.failed) {
            try sut.saveTextBlock(id: UUID(), createdAt: anyDate(), text: anyTextContent(), toTraceWith: UUID())
        }
    }

    @Test
    func saveTextBlock_failsOnInsertionError() {
        let (sut, store) = makeSUT()
        store.completeInsertion(with: anyNSError())

        #expect(throws: TraceLoader.SaveError.failed) {
            try sut.saveTextBlock(id: UUID(), createdAt: anyDate(), text: anyTextContent(), toTraceWith: UUID())
        }
    }

    @Test
    func saveTextBlock_failsOnUpdateError() {
        let blockID = UUID()
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyLocalTrace(blocks: [anyLocalTextBlock(id: blockID, text: anyText(), createdAt: anyDate())]))
        store.completeTextUpdate(with: anyNSError())

        #expect(throws: TraceLoader.SaveError.failed) {
            try sut.saveTextBlock(id: blockID, createdAt: anyDate(), text: anyTextContent(), toTraceWith: UUID())
        }
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: TraceLoader, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceLoader(store: store)
        return (sut, store)
    }
}
