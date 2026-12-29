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
    func removeBlock_deletesNothingForAnUnknownTrace() throws {
        let unknownBlockID = UUID()
        let traceID = UUID()
        let (sut, store) = makeSUT()

        try sut.removeBlock(with: unknownBlockID, fromTraceWith: traceID)

        #expect(store.receivedMessages == [.retrieveTrace(with: traceID)])
    }

    @Test
    func removeBlock_deletesTheTraceOfItsOnlyBlock() throws {
        let onlyBlock = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [onlyBlock])
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: trace)

        try sut.removeBlock(with: onlyBlock.id, fromTraceWith: trace.id)

        #expect(store.receivedMessages == [
            .retrieveTrace(with: trace.id),
            .delete(trace.id)
        ])
    }

    @Test
    func removeBlock_deletesOnlyTheBlockWhenItsTraceHasOtherBlocks() throws {
        let blockToRemove = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock(), blockToRemove])
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: trace)

        try sut.removeBlock(with: blockToRemove.id, fromTraceWith: trace.id)

        #expect(store.receivedMessages == [
            .retrieveTrace(with: trace.id),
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

        #expect(throws: TraceLoader.RemoveError.failed) {
            try sut.removeBlock(with: duplicateID, fromTraceWith: invalidTrace.id)
        }
        #expect(store.receivedMessages == [.retrieveTrace(with: invalidTrace.id)])
    }

    @Test
    func removeBlock_failsOnRetrievalError() {
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: anyNSError())

        #expect(throws: TraceLoader.RemoveError.failed) {
            try sut.removeBlock(with: UUID(), fromTraceWith: UUID())
        }
    }

    @Test
    func removeBlock_failsOnTraceDeletionError() {
        let onlyBlock = anyLocalPhotoBlock()
        let (sut, store) = makeSUT()
        let trace = anyLocalTrace(blocks: [onlyBlock])
        store.completeRetrieval(with: trace)
        store.completeDeletion(with: anyNSError())

        #expect(throws: TraceLoader.RemoveError.failed) {
            try sut.removeBlock(with: onlyBlock.id, fromTraceWith: trace.id)
        }
    }

    @Test
    func removeBlock_failsOnBlockDeletionError() {
        let blockToRemove = anyLocalPhotoBlock()
        let (sut, store) = makeSUT()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock(), blockToRemove])
        store.completeRetrieval(with: trace)
        store.completeBlockDeletion(with: anyNSError())

        #expect(throws: TraceLoader.RemoveError.failed) {
            try sut.removeBlock(with: blockToRemove.id, fromTraceWith: trace.id)
        }
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: TraceLoader, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceLoader(store: store)
        return (sut, store)
    }
}
