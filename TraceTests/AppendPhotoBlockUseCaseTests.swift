//
//  AppendPhotoBlockUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing
import TraceCore

struct AppendPhotoBlockUseCaseTests {
    @Test
    func appendPhotoBlock_requestsInsertionOfAPhotoBlockIntoTheTrace() throws {
        let traceID = UUID()
        let blockID = UUID()
        let (sut, store) = makeSUT()

        try sut.appendPhotoBlock(id: blockID, createdAt: anyDate(), toTraceWith: traceID)

        #expect(store.receivedMessages == [
            .insert(anyLocalPhotoBlock(id: blockID, createdAt: anyDate()), intoTraceWith: traceID)
        ])
    }

    @Test
    func appendPhotoBlock_failsOnInsertionError() {
        let (sut, store) = makeSUT()
        store.completeInsertion(with: anyNSError())

        #expect(throws: BlockLoader.SaveError.failed) {
            try sut.appendPhotoBlock(id: UUID(), createdAt: anyDate(), toTraceWith: UUID())
        }
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: BlockLoader, store: BlockStoreSpy) {
        let store = BlockStoreSpy()
        let sut = BlockLoader(store: store)
        return (sut, store)
    }
}
