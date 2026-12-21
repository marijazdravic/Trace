//
//  SwiftDataBlockStoreTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import SwiftData
import Testing
import TraceCore
import TraceStorage

@Suite(.serialized)
struct SwiftDataBlockStoreTests {
    @Test
    func retrieveTrace_deliversNothingForAnUnknownBlock() throws {
        let sut = try makeSUT()
        try sut.insert(anyLocalTrace())

        #expect(try sut.retrieveTrace(containingBlockWith: UUID()) == nil)
    }

    @Test
    func retrieveTrace_deliversTheTraceContainingTheBlock() throws {
        let sut = try makeSUT()
        let block = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock(), block])
        try sut.insert(anyLocalTrace())
        try sut.insert(trace)

        #expect(try sut.retrieveTrace(containingBlockWith: block.id) == trace)
    }

    @Test
    func deleteBlock_changesNothingForAnUnknownBlock() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        try sut.delete(blockWith: UUID())

        #expect(try sut.retrieve() == [trace])
    }

    @Test
    func deleteBlock_removesOnlyThatBlockAndKeepsTheOrderOfTheRest() throws {
        let sut = try makeSUT()
        let first = anyLocalTextBlock(text: "first")
        let blockToDelete = anyLocalPhotoBlock()
        let last = anyLocalTextBlock(text: "last")
        let trace = anyLocalTrace(blocks: [first, blockToDelete, last])
        let otherTrace = anyLocalTrace()
        try sut.insert(trace)
        try sut.insert(otherTrace)

        try sut.delete(blockWith: blockToDelete.id)

        let retrieved = try sut.retrieve()
        #expect(retrieved.count == 2)
        #expect(retrieved.contains(anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [first, last])))
        #expect(retrieved.contains(otherTrace))
    }

    @Test
    func blockOperations_deliverTheFetchError() throws {
        let sut = try makeSUT()
        let block = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock(), block])
        try sut.insert(trace)

        withFailingFetch {
            #expect(throws: anyNSError()) {
                try sut.retrieveTrace(containingBlockWith: block.id)
            }
            #expect(throws: anyNSError()) {
                try sut.delete(blockWith: block.id)
            }
            #expect(throws: anyNSError()) {
                try sut.insert(anyLocalPhotoBlock(), intoTraceWith: trace.id)
            }
            #expect(throws: anyNSError()) {
                try sut.updateText("new text", ofBlockWith: trace.blocks[0].id)
            }
        }
    }

    @Test
    func deleteBlock_changesNothingOnSaveErrorAndAllowsRetry() throws {
        let sut = try makeSUT()
        let remainingBlock = anyLocalTextBlock()
        let blockToDelete = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [remainingBlock, blockToDelete])
        try sut.insert(trace)

        withFailingSave {
            #expect(throws: anyNSError()) {
                try sut.delete(blockWith: blockToDelete.id)
            }
        }
        #expect(try sut.retrieve() == [trace])

        try sut.delete(blockWith: blockToDelete.id)

        #expect(try sut.retrieve() == [anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [remainingBlock])])
    }

    @Test
    func insert_deliversTraceNotFoundForAnUnknownTraceAndChangesNothing() throws {
        let sut = try makeSUT()
        let storedTrace = anyLocalTrace()
        try sut.insert(storedTrace)

        #expect(throws: BlockStoreError.traceNotFound) {
            try sut.insert(anyLocalPhotoBlock(), intoTraceWith: UUID())
        }
        #expect(try sut.retrieve() == [storedTrace])
    }

    @Test
    func insert_appendsTheBlockAtTheEndOfItsTrace() throws {
        let sut = try makeSUT()
        let savedBlock = anyLocalTextBlock()
        let trace = anyLocalTrace(blocks: [savedBlock])
        let otherTrace = anyLocalTrace()
        let newBlock = anyLocalPhotoBlock()
        try sut.insert(trace)
        try sut.insert(otherTrace)

        try sut.insert(newBlock, intoTraceWith: trace.id)

        let retrieved = try sut.retrieve()
        #expect(retrieved.count == 2)
        #expect(retrieved.contains(anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [savedBlock, newBlock])))
        #expect(retrieved.contains(otherTrace))
    }

    @Test
    func insert_appendsAfterTheLastBlockWhenEarlierBlocksWereDeleted() throws {
        let sut = try makeSUT()
        let first = anyLocalTextBlock(text: "first")
        let second = anyLocalPhotoBlock()
        let last = anyLocalTextBlock(text: "last")
        let trace = anyLocalTrace(blocks: [first, second, last])
        let newBlock = anyLocalPhotoBlock()
        try sut.insert(trace)
        try sut.delete(blockWith: first.id)
        try sut.delete(blockWith: second.id)

        try sut.insert(newBlock, intoTraceWith: trace.id)

        #expect(try sut.retrieve() == [anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [last, newBlock])])
    }

    @Test
    func insert_rejectsABlockIDUsedInAnyTraceAndChangesNothing() throws {
        let sut = try makeSUT()
        let blockInOtherTrace = anyLocalPhotoBlock()
        let otherTrace = anyLocalTrace(blocks: [blockInOtherTrace])
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock()])
        try sut.insert(otherTrace)
        try sut.insert(trace)

        #expect(throws: SwiftDataStore.Error.duplicateBlockID) {
            try sut.insert(anyLocalPhotoBlock(id: blockInOtherTrace.id), intoTraceWith: trace.id)
        }
        let retrieved = try sut.retrieve()
        #expect(retrieved.count == 2)
        #expect(retrieved.contains(otherTrace))
        #expect(retrieved.contains(trace))
    }

    @Test
    func insert_changesNothingOnSaveErrorAndAllowsRetry() throws {
        let sut = try makeSUT()
        let savedBlock = anyLocalTextBlock()
        let trace = anyLocalTrace(blocks: [savedBlock])
        let newBlock = anyLocalPhotoBlock()
        try sut.insert(trace)

        withFailingSave {
            #expect(throws: anyNSError()) {
                try sut.insert(newBlock, intoTraceWith: trace.id)
            }
        }
        #expect(try sut.retrieve() == [trace])

        try sut.insert(newBlock, intoTraceWith: trace.id)

        #expect(try sut.retrieve() == [anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [savedBlock, newBlock])])
    }

    @Test
    func updateText_deliversTextBlockNotFoundForAnUnknownBlock() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock()])
        try sut.insert(trace)

        #expect(throws: BlockStoreError.textBlockNotFound) {
            try sut.updateText("new text", ofBlockWith: UUID())
        }
        #expect(try sut.retrieve() == [trace])
    }

    @Test
    func updateText_deliversTextBlockNotFoundForAPhotoBlockAndChangesNothing() throws {
        let sut = try makeSUT()
        let photoBlock = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [photoBlock])
        try sut.insert(trace)

        #expect(throws: BlockStoreError.textBlockNotFound) {
            try sut.updateText("new text", ofBlockWith: photoBlock.id)
        }
        #expect(try sut.retrieve() == [trace])
    }

    @Test
    func updateText_replacesTheTextAndKeepsIDDateAndOrder() throws {
        let sut = try makeSUT()
        let first = anyLocalPhotoBlock()
        let textBlock = anyLocalTextBlock(text: "old text", createdAt: Date(timeIntervalSince1970: 1_700_000_005))
        let last = anyLocalTextBlock(text: "last")
        let trace = anyLocalTrace(blocks: [first, textBlock, last])
        try sut.insert(trace)

        try sut.updateText("new text", ofBlockWith: textBlock.id)

        let updatedTextBlock = anyLocalTextBlock(id: textBlock.id, text: "new text", createdAt: textBlock.createdAt)
        #expect(try sut.retrieve() == [anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [first, updatedTextBlock, last])])
    }

    @Test
    func updateText_changesNothingOnSaveErrorAndAllowsRetry() throws {
        let sut = try makeSUT()
        let textBlock = anyLocalTextBlock(text: "old text")
        let trace = anyLocalTrace(blocks: [textBlock])
        try sut.insert(trace)

        withFailingSave {
            #expect(throws: anyNSError()) {
                try sut.updateText("new text", ofBlockWith: textBlock.id)
            }
        }
        #expect(try sut.retrieve() == [trace])

        try sut.updateText("new text", ofBlockWith: textBlock.id)

        let updatedTextBlock = anyLocalTextBlock(id: textBlock.id, text: "new text", createdAt: textBlock.createdAt)
        #expect(try sut.retrieve() == [anyLocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: [updatedTextBlock])])
    }

    // MARK: - Helpers

    private func makeSUT() throws -> BlockStore & TraceStore {
        try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}
