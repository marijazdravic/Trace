//
//  SwiftDataTraceStoreTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Testing
import TraceCore
import Foundation
import TraceStorage

@Suite(.serialized)
struct SwiftDataTraceStoreTests {

    @Test
    func retrieveTrace_deliversOnlyTheTraceWithTheRequestedID() throws {
        let sut = try makeSUT()
        let first = anyLocalTrace()
        let second = anyLocalTrace(blocks: [anyLocalTextBlock(), anyLocalPhotoBlock()])
        try sut.insert(first)
        try sut.insert(second)

        #expect(try sut.retrieve(traceWith: second.id) == second)
        #expect(try sut.retrieve(traceWith: first.id) == first)
        #expect(try sut.retrieve(traceWith: UUID()) == nil)
    }

    @Test
    func retrieveTrace_deliversNilForAnUnknownTrace() throws {
        let sut = try makeSUT()

        #expect(try sut.retrieve(traceWith: UUID()) == nil)
    }

    @Test
    func retrieve_deliversEmptyOnEmptyStore() throws {
        let sut = try makeSUT()

        expect(sut, toRetrieve: [])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnEmptyStore() throws {
        let sut = try makeSUT()
        
        expect(sut, toRetrieveTwice: [])
    }
    
    @Test
    func retrieve_deliversStoredValuesAfterInsertion() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        
        try sut.insert(trace)
        
        expect(sut, toRetrieve: [trace])
    }
    
    @Test
    func retrieve_deliversMixedBlocksInStoredOrderAfterInsertion() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace(blocks: [
            anyLocalTextBlock(text: firstText(), createdAt: Date(timeIntervalSince1970: 1_700_000_003)),
            anyLocalPhotoBlock(createdAt: Date(timeIntervalSince1970: 1_700_000_001)),
            anyLocalTextBlock(text: secondText(), createdAt: Date(timeIntervalSince1970: 1_700_000_004)),
            anyLocalPhotoBlock(createdAt: Date(timeIntervalSince1970: 1_700_000_002))
        ])

        try sut.insert(trace)

        expect(sut, toRetrieve: [trace])
    }

    @Test
    func retrieve_deliversCorruptedBlocksUnchanged() throws {
        let sut = try makeSUT()
        let corruptedTextBlock = anyLocalTextBlock(text: emptyText())
        let traceWithCorruptedBlocks = anyLocalTrace(blocks: [corruptedTextBlock])
        try sut.insert(traceWithCorruptedBlocks)

        expect(sut, toRetrieve: [traceWithCorruptedBlocks])
    }

    @Test
    func retrieve_hasNoSideEffectsOnNonEmptyStore() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        
        try sut.insert(trace)
        
        expect(sut, toRetrieveTwice: [trace])
    }
    
    @Test
    func retrieve_deliversFailureOnRetrievalError() throws {
        let sut = try makeSUT()

        withFailingFetch { expectRetrievalFailure(sut) }
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnFailure() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        withFailingFetch { expectRetrievalFailureTwice(sut) }

        expect(sut, toRetrieve: [trace])
    }
    
    @Test
    func insert_deliversNoErrorOnEmptyStore() throws {
        let sut = try makeSUT()
        let localTrace = anyLocalTrace()
        
        #expect(throws: Never.self) {
            try sut.insert(localTrace)
        }
    }
    
    @Test
    func insert_preservesPreviouslyStoredTraces() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        try sut.insert(firstTrace)

        try sut.insert(secondTrace)

        let retrieved = try sut.retrieve()
        #expect(retrieved.count == 2)
        #expect(retrieved.contains(firstTrace))
        #expect(retrieved.contains(secondTrace))
    }

    @Test
    func insert_deliversFailureOnDuplicateID() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(id: firstTrace.id, blocks: [anyLocalPhotoBlock()])
        try sut.insert(firstTrace)
        
        #expect(throws: TraceStoreError.duplicateID) {
            try sut.insert(secondTrace)
        }
    }
    
    @Test
    func insert_hasNoSideEffectsOnDuplicateID() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(id: firstTrace.id, blocks: [anyLocalPhotoBlock()])
        try sut.insert(firstTrace)
        
        try? sut.insert(secondTrace)

        expect(sut, toRetrieve: [firstTrace])
    }

    @Test
    func insert_rejectsDuplicateBlockIDsWithinTheSameTraceWithoutChangingTheStore() throws {
        let sut = try makeSUT()
        let storedTrace = anyLocalTrace()
        try sut.insert(storedTrace)
        let photoBlock = anyLocalPhotoBlock()
        let textBlock = anyLocalTextBlock(id: photoBlock.id)
        let traceWithDuplicate = anyLocalTrace(blocks: [photoBlock, textBlock])

        #expect(throws: TraceStoreError.duplicateBlockID) {
            try sut.insert(traceWithDuplicate)
        }

        expect(sut, toRetrieve: [storedTrace])
    }

    @Test
    func insert_deliversFailureOnBlockIDUsedInAnotherTrace() throws {
        let sut = try makeSUT()
        let block = anyLocalPhotoBlock()
        let firstTrace = anyLocalTrace(blocks: [block])
        let secondTrace = anyLocalTrace(blocks: [block])
        try sut.insert(firstTrace)

        #expect(throws: TraceStoreError.duplicateBlockID) {
            try sut.insert(secondTrace)
        }
    }

    @Test
    func insert_hasNoSideEffectsOnBlockIDUsedInAnotherTrace() throws {
        let sut = try makeSUT()
        let block = anyLocalPhotoBlock()
        let firstTrace = anyLocalTrace(blocks: [block])
        let secondTrace = anyLocalTrace(blocks: [block])
        try sut.insert(firstTrace)

        try? sut.insert(secondTrace)

        expect(sut, toRetrieve: [firstTrace])
    }

    @Test
    func insert_hasNoSideEffectsOnRejectingTraceWithEmptyBlocks() throws {
        let sut = try makeSUT()
        let storedTrace = anyLocalTrace()
        try sut.insert(storedTrace)
        let emptyTrace = anyLocalTrace(blocks: [])

        try? sut.insert(emptyTrace)

        expect(sut, toRetrieve: [storedTrace])
    }
    
    @Test
    func insert_deliversFailureOnInsertionError() throws {
        let sut = try makeSUT()

        withFailingSave {
            #expect(throws: (any Error).self) {
                try sut.insert(anyLocalTrace())
            }
        }
    }
    
    @Test
    func insert_deliversErrorOnEmptyBlocks() throws {
        let sut = try makeSUT()
        
        #expect(throws: TraceStoreError.emptyTrace) {
            try sut.insert(anyLocalTrace(blocks: []))
        }
    }
    
    @Test
    func insert_hasNoSideEffectsOnInsertionError() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        try sut.insert(firstTrace)
        
        withFailingSave { try? sut.insert(secondTrace) }

        expect(sut, toRetrieve: [firstTrace])
    }
    
    @Test
    func insert_succeedsAfterPreviousInsertionError() throws {
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        let sut = try makeSUT()
        withFailingSave { try? sut.insert(firstTrace) }

        try sut.insert(secondTrace)
        
        expect(sut, toRetrieve: [secondTrace])
    }
    
    @Test
    func insert_succeedsOnRetryAfterInsertionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        withFailingSave { try? sut.insert(trace) }

        try sut.insert(trace)

        expect(sut, toRetrieve: [trace])
    }

    @Test
    func delete_deliversNoErrorOnEmptyStore() throws {
        let sut = try makeSUT()

        #expect(throws: Never.self) {
            try sut.delete(traceWith: UUID())
        }
    }

    @Test
    func delete_hasNoSideEffectsOnEmptyStore() throws {
        let sut = try makeSUT()

        try? sut.delete(traceWith: UUID())

        expect(sut, toRetrieve: [])
    }

    @Test
    func delete_removesTraceWithExistingID() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        try sut.insert(firstTrace)
        try sut.insert(secondTrace)

        try sut.delete(traceWith: firstTrace.id)

        expect(sut, toRetrieve: [secondTrace])
    }

    @Test
    func delete_deliversNoErrorOnNonExistingID() throws {
        let sut = try makeSUT()
        try sut.insert(anyLocalTrace())

        #expect(throws: Never.self) {
            try sut.delete(traceWith: UUID())
        }
    }

    @Test
    func delete_hasNoSideEffectsOnNonExistingID() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        try? sut.delete(traceWith: UUID())

        expect(sut, toRetrieve: [trace])
    }
    
    
    @Test
    func delete_deliversFailureOnFetchError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        withFailingFetch {
            #expect(throws: (any Error).self) {
                try sut.delete(traceWith: trace.id)
            }
        }
    }

    @Test
    func delete_deliversFailureOnDeletionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        withFailingSave {
            #expect(throws: (any Error).self) {
                try sut.delete(traceWith: trace.id)
            }
        }
    }

    @Test
    func delete_hasNoSideEffectsOnDeletionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        withFailingSave { try? sut.delete(traceWith: trace.id) }

        expect(sut, toRetrieve: [trace])
    }

    @Test
    func delete_succeedsOnRetryAfterDeletionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)
        
        withFailingSave {
            #expect(throws: (any Error).self) {
                try sut.delete(traceWith: trace.id)
            }
        }

        try sut.delete(traceWith: trace.id)

        expect(sut, toRetrieve: [])
    }

    @Test
    func delete_doesNotApplyFailedDeletionLater() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        try sut.insert(firstTrace)
        withFailingSave { try? sut.delete(traceWith: firstTrace.id) }

        try sut.insert(secondTrace)

        let retrieved = try sut.retrieve()
        #expect(retrieved.count == 2)
        #expect(retrieved.contains(firstTrace))
        #expect(retrieved.contains(secondTrace))
    }

    @Test @MainActor
    func store_canBeUsedFromABackgroundTaskAndTheMainActor() async throws {
        let sut = try makeInMemoryStore()

        let backgroundTraceCount = try await Task.detached {
            try sut.retrieve().count
        }.value

        #expect(try backgroundTraceCount == sut.retrieve().count)
    }

    //MARK: - Helpers
    
    @Test
    func photoOperations_deliverTheFetchError() throws {
        let sut = try makeInMemoryStore()
        let block = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        try sut.insert(LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [block]))

        withFailingFetch {
            #expect(throws: anyNSError()) {
                try sut.insert(blockID: block.id, mainImage: Data([1, 2]), thumbnail: Data([3]))
            }
            #expect(throws: anyNSError()) {
                try sut.retrieve(blockID: block.id, version: .thumbnail)
            }
        }
    }

    private func makeSUT() throws -> TraceStore {
        try makeInMemoryStore()
    }
    
    private func expect(_ sut: TraceStore, toRetrieve expectedTraces: [LocalTrace],
                        sourceLocation: SourceLocation = #_sourceLocation) {
        do {
            let retrieved = try sut.retrieve()
            #expect(retrieved.count == expectedTraces.count,
                    "Number of Traces",
                    sourceLocation: sourceLocation)

            for (index, (retrievedTrace, expectedTrace)) in zip(retrieved, expectedTraces).enumerated() {
                expect(retrievedTrace, toMatch: expectedTrace, at: index, sourceLocation: sourceLocation)
            }
        } catch {
            Issue.record("Expected to retrieve \(expectedTraces.count) traces, got \(error) instead",
                         sourceLocation: sourceLocation)
        }
    }

    private func expect(_ retrievedTrace: LocalTrace, toMatch expectedTrace: LocalTrace, at index: Int,
                        sourceLocation: SourceLocation) {
        #expect(retrievedTrace.id == expectedTrace.id,
                "Trace \(index): id",
                sourceLocation: sourceLocation)
        #expect(retrievedTrace.createdAt == expectedTrace.createdAt,
                "Trace \(index): createdAt",
                sourceLocation: sourceLocation)
        #expect(retrievedTrace.blocks.count == expectedTrace.blocks.count,
                "Trace \(index): number of blocks",
                sourceLocation: sourceLocation)

        for (blockIndex, (retrievedBlock, expectedBlock)) in zip(retrievedTrace.blocks, expectedTrace.blocks).enumerated() {
            #expect(retrievedBlock.id == expectedBlock.id,
                    "Trace \(index), block \(blockIndex): id",
                    sourceLocation: sourceLocation)
            #expect(retrievedBlock.createdAt == expectedBlock.createdAt,
                    "Trace \(index), block \(blockIndex): createdAt",
                    sourceLocation: sourceLocation)
            #expect(retrievedBlock.content == expectedBlock.content,
                    "Trace \(index), block \(blockIndex): content",
                    sourceLocation: sourceLocation)
        }
    }
    
    private func expect(_ sut: TraceStore, toRetrieveTwice expectedTraces: [LocalTrace],
                        sourceLocation: SourceLocation = #_sourceLocation) {
        expect(sut, toRetrieve: expectedTraces, sourceLocation: sourceLocation)
        expect(sut, toRetrieve: expectedTraces, sourceLocation: sourceLocation)
    }
    
    private func expectRetrievalFailure(_ sut: TraceStore, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(throws: (any Error).self, sourceLocation: sourceLocation) {
            try sut.retrieve()
        }
    }
    
    private func expectRetrievalFailureTwice(_ sut: TraceStore, sourceLocation: SourceLocation = #_sourceLocation) {
        expectRetrievalFailure(sut, sourceLocation: sourceLocation)
        expectRetrievalFailure(sut, sourceLocation: sourceLocation)
    }
}
