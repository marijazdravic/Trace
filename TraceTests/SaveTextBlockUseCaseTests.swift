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

    // MARK: - Helpers

    private func makeSUT() -> (sut: BlockLoader, store: BlockStoreSpy) {
        let store = BlockStoreSpy()
        let sut = BlockLoader(store: store)
        return (sut, store)
    }
}
