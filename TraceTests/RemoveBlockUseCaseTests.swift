//
//  RemoveBlockUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing
import TraceCore

struct RemoveBlockUseCaseTests {
    @Test
    func removeBlock_deletesNothingForAnUnknownBlock() throws {
        let unknownBlockID = UUID()
        let (sut, store) = makeSUT()

        try sut.removeBlock(with: unknownBlockID)

        #expect(store.receivedMessages == [.retrieveTrace(containingBlockWith: unknownBlockID)])
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: BlockLoader, store: BlockStoreSpy) {
        let store = BlockStoreSpy()
        let sut = BlockLoader(store: store)
        return (sut, store)
    }
}

private final class BlockStoreSpy: BlockStore {
    enum Message: Equatable {
        case retrieveTrace(containingBlockWith: UUID)
    }

    private(set) var receivedMessages = [Message]()

    func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace? {
        receivedMessages.append(.retrieveTrace(containingBlockWith: blockID))
        return nil
    }
}
