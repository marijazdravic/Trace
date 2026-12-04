//
//  LoadTracesUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import Testing
import TraceCore

struct LoadTracesUseCaseTests {
    @Test
    func load_requestsTracesRetrieval() throws {
        let (sut, store) = makeSUT()
       
        _ = try sut.loadTraces()
        
        #expect(store.receivedMessages == [.retrieve])
    }
    
    @Test
    func load_failsOnRetrievalError() throws {
        let (sut, store) = makeSUT()
        let error = anyNSError()
        store.completeRetrieval(with: error)

        #expect(throws: error) {
            _ = try sut.loadTraces()
        }
    }
    
    @Test
    func load_deliversNoTracesOnEmptyStore() {
        let (sut, _) = makeSUT()

        expect(sut, toLoad: [])
    }

    @Test
    func load_deliversTracesOnNonEmptyStore() {
        let (sut, store) = makeSUT()
        let (traces, local) = uniqueTraces()
        store.completeRetrieval(with: local)

        expect(sut, toLoad: traces)
    }

    @Test
    func load_skipsTraceWithNoBlocks() {
        let (sut, store) = makeSUT()
        let invalidLocalTrace = anyLocalTrace(blocks: [])
        let (expectedTrace, validLocalTrace) = uniqueTrace()
        store.completeRetrieval(with: [invalidLocalTrace, validLocalTrace])

        expect(sut, toLoad: [expectedTrace])

        #expect(store.receivedMessages == [.retrieve])
    }

    @Test
    func load_skipsTraceWithDuplicateBlockIDs() {
        let (sut, store) = makeSUT()
        let duplicateID = UUID()
        let invalidLocalTrace = anyLocalTrace(blocks: [
            anyLocalPhotoBlock(id: duplicateID),
            anyLocalTextBlock(id: duplicateID)
        ])
        let (expectedTrace, validLocalTrace) = uniqueTrace()
        store.completeRetrieval(with: [invalidLocalTrace, validLocalTrace])

        expect(sut, toLoad: [expectedTrace])

        #expect(store.receivedMessages == [.retrieve])
    }

    @Test
    func load_deliversTraceWithUnreadableBlocksWhenAllStoredBlocksAreInvalid() {
        let (sut, store) = makeSUT()
        let invalidPhoto = anyInvalidLocalPhotoBlock()
        let invalidText = anyLocalTextBlock(text: "")
        let storedTrace = anyLocalTrace(blocks: [invalidPhoto, invalidText])
        store.completeRetrieval(with: [storedTrace])

        let expectedTrace = anyTrace(matching: storedTrace, blocks: [
            unreadableBlock(.photo, from: invalidPhoto),
            unreadableBlock(.text, from: invalidText)
        ])

        expect(sut, toLoad: [expectedTrace])
    }

    @Test
    func load_deliversValidTracesWhenSomeStoredBlocksAreInvalid() {
        let (sut, store) = makeSUT()
        let validText = anyLocalTextBlock()
        let invalidPhoto = anyInvalidLocalPhotoBlock(createdAt: Date())
        let partiallyValidTrace = anyLocalTrace(blocks: [validText, invalidPhoto])
        store.completeRetrieval(with: [partiallyValidTrace])

        let expectedTrace = anyTrace(matching: partiallyValidTrace, blocks: [
            anyTextBlock(id: validText.id),
            unreadableBlock(.photo, from: invalidPhoto)
        ])

        expect(sut, toLoad: [expectedTrace])
    }

    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceLoader, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceLoader(store: store)
        return (sut, store)
    }
    
    private func expect(_ sut: TraceLoader, toLoad expectedTraces: [Trace],
                        sourceLocation: SourceLocation = #_sourceLocation) {
        do {
            let loaded = try sut.loadTraces()
            #expect(loaded.count == expectedTraces.count,
                    "Number of Traces",
                    sourceLocation: sourceLocation)

            for (index, (loadedTrace, expectedTrace)) in zip(loaded, expectedTraces).enumerated() {
                #expect(loadedTrace.id == expectedTrace.id,
                        "Trace \(index): id",
                        sourceLocation: sourceLocation)
                #expect(loadedTrace.createdAt == expectedTrace.createdAt,
                        "Trace \(index): createdAt",
                        sourceLocation: sourceLocation)
                #expect(loadedTrace.blocks.count == expectedTrace.blocks.count,
                        "Trace \(index): number of blocks",
                        sourceLocation: sourceLocation)

                for (blockIndex, (loadedBlock, expectedBlock)) in zip(loadedTrace.blocks, expectedTrace.blocks).enumerated() {
                    #expect(loadedBlock.id == expectedBlock.id,
                            "Trace \(index), block \(blockIndex): id",
                            sourceLocation: sourceLocation)
                    #expect(loadedBlock.createdAt == expectedBlock.createdAt,
                            "Trace \(index), block \(blockIndex): createdAt",
                            sourceLocation: sourceLocation)
                    #expect(loadedBlock.content == expectedBlock.content,
                            "Trace \(index), block \(blockIndex): content",
                            sourceLocation: sourceLocation)
                }
            }
        } catch {
            Issue.record("Expected to load \(expectedTraces.count) traces, got \(error) instead",
                         sourceLocation: sourceLocation)
        }
    }

    private func uniqueTraces() -> (traces: [Trace], local: [LocalTrace]){
        let (trace1, local1) = uniqueTrace()
        let (trace2, local2) = uniqueTrace()
        let traces = [trace1, trace2]
        let localTraces = [local1, local2]
        
        return (traces, localTraces)
    }
}




