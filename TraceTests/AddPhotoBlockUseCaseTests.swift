//
//  AddPhotoBlockUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing
import TraceCore

struct AddPhotoBlockUseCaseTests {
    @Test
    func addPhotoBlock_requestsInsertionOfAPhotoBlockIntoTheTrace() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyLocalTrace(id: traceID))

        try sut.addPhotoBlock(id: blockID, createdAt: anyDate(), toTraceWith: traceID)

        #expect(store.receivedMessages == [
            .retrieveTrace(with: traceID),
            .insert(anyLocalPhotoBlock(id: blockID, createdAt: anyDate()), intoTraceWith: traceID)
        ])
    }

    @Test
    func addPhotoBlock_createsTheTraceWhenItDoesNotExist() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()

        try sut.addPhotoBlock(id: blockID, createdAt: anyDate(), toTraceWith: traceID)

        let photoBlock = anyLocalPhotoBlock(id: blockID, createdAt: anyDate())
        #expect(store.receivedMessages == [
            .retrieveTrace(with: traceID),
            .insert(anyLocalTrace(id: traceID, createdAt: anyDate(), blocks: [photoBlock]))
        ])
    }

    @Test
    func addPhotoBlock_failsOnInsertionError() {
        let (sut, store) = makeSUT()
        store.completeInsertion(with: anyNSError())

        #expect(throws: TraceLoader.SaveError.failed) {
            try sut.addPhotoBlock(id: UUID(), createdAt: anyDate(), toTraceWith: UUID())
        }
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: TraceLoader, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceLoader(store: store)
        return (sut, store)
    }
}
