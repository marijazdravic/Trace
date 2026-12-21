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

    @Test
    func removeBlock_deletesTheTraceOfItsOnlyBlock() throws {
        let onlyBlock = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [onlyBlock])
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: trace)

        try sut.removeBlock(with: onlyBlock.id)

        #expect(store.receivedMessages == [
            .retrieveTrace(containingBlockWith: onlyBlock.id),
            .deleteTrace(trace.id)
        ])
    }

    @Test
    func removeBlock_deletesOnlyTheBlockWhenItsTraceHasOtherBlocks() throws {
        let blockToRemove = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock(), blockToRemove])
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: trace)

        try sut.removeBlock(with: blockToRemove.id)

        #expect(store.receivedMessages == [
            .retrieveTrace(containingBlockWith: blockToRemove.id),
            .deleteBlock(blockToRemove.id)
        ])
    }

    @Test
    func removeBlock_failsWithoutDeletingWhenTheStoredTraceIsInvalid() {
        let duplicateID = UUID()
        let invalidTrace = anyLocalTrace(blocks: [
            anyLocalPhotoBlock(id: duplicateID),
            anyLocalTextBlock(id: duplicateID)
        ])
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: invalidTrace)

        #expect(throws: BlockLoader.RemoveError.failed) {
            try sut.removeBlock(with: duplicateID)
        }
        #expect(store.receivedMessages == [.retrieveTrace(containingBlockWith: duplicateID)])
    }

    @Test
    func removeBlock_failsOnRetrievalError() {
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyNSError())

        #expect(throws: BlockLoader.RemoveError.failed) {
            try sut.removeBlock(with: UUID())
        }
    }

    @Test
    func removeBlock_failsOnTraceDeletionError() {
        let onlyBlock = anyLocalPhotoBlock()
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyLocalTrace(blocks: [onlyBlock]))
        store.completeTraceDeletion(with: anyNSError())

        #expect(throws: BlockLoader.RemoveError.failed) {
            try sut.removeBlock(with: onlyBlock.id)
        }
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
        case deleteTrace(UUID)
        case deleteBlock(UUID)
    }

    private var retrievalResult: Result<LocalTrace?, Error> = .success(nil)
    private var traceDeletionError: Error?

    private(set) var receivedMessages = [Message]()

    func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace? {
        receivedMessages.append(.retrieveTrace(containingBlockWith: blockID))
        return try retrievalResult.get()
    }

    func delete(traceWith id: UUID) throws {
        receivedMessages.append(.deleteTrace(id))
        if let traceDeletionError {
            throw traceDeletionError
        }
    }

    func delete(blockWith id: UUID) throws {
        receivedMessages.append(.deleteBlock(id))
    }

    func completeRetrieval(with trace: LocalTrace) {
        retrievalResult = .success(trace)
    }

    func completeRetrieval(with error: Error) {
        retrievalResult = .failure(error)
    }

    func completeTraceDeletion(with error: Error) {
        traceDeletionError = error
    }
}
