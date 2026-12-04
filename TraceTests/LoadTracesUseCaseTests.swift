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
    func load_deliversNoTracesOnEmptyStore() throws {
        let (sut, _) = makeSUT()

        let traces = try sut.loadTraces()

        #expect(traces.isEmpty)
    }

    @Test
    func load_deliversTracesOnNonEmptyStore() throws {
        let (sut, store) = makeSUT()
        let (traces, local) = uniqueTraces()
        store.completeRetrieval(with: local)

        let loaded = try sut.loadTraces()

        #expect(loaded == traces)
    }

    @Test
    func load_deliversTraceWithUnreadableBlocksWhenAllStoredBlocksAreInvalid() throws {
        let (sut, store) = makeSUT()
        let invalidPhotoBlockID = UUID()
        let invalidTextBlockID = UUID()
        let storedTrace = anyLocalTrace(blocks: [
            anyInvalidLocalPhotoBlock(id: invalidPhotoBlockID),
            anyLocalTextBlock(id: invalidTextBlockID, text: "")
        ])
        store.completeRetrieval(with: [storedTrace])

        let loaded = try sut.loadTraces()

        let expectedBlocks = [
            Block(id: invalidPhotoBlockID, createdAt: anyDate(), content: .unreadable(.photo)),
            Block(id: invalidTextBlockID, createdAt: anyDate(), content: .unreadable(.text))
        ]
        let expectedTrace = anyTrace(id: storedTrace.id, createdAt: storedTrace.createdAt, blocks: expectedBlocks)

        #expect(loaded == [expectedTrace])
    }
    
    @Test
    func load_deliversValidTracesWhenSomeStoredDataIsInvalid() throws {
        let (sut, store) = makeSUT()
        let invalidBlockID = UUID()
        let invalidBlockCreatedAt = Date()
        let textBlockID = UUID()
        let blocks = [anyLocalTextBlock(id: textBlockID), anyInvalidLocalPhotoBlock(id: invalidBlockID, createdAt: invalidBlockCreatedAt)]
        let partiallyValidTrace = anyLocalTrace(blocks: blocks)
        store.completeRetrieval(with: [partiallyValidTrace])

        let loaded = try sut.loadTraces()
        
        let expectedBlocks = [
            anyTextBlock(id: textBlockID),
            Block(id: invalidBlockID, createdAt: invalidBlockCreatedAt, content: .unreadable(.photo))
        ]
        let expectedTrace = anyTrace(id: partiallyValidTrace.id, createdAt: partiallyValidTrace.createdAt, blocks: expectedBlocks)
        
        #expect(loaded == [expectedTrace])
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
            let loadedTraces = try sut.loadTraces()
            #expect(loadedTraces == expectedTraces,
                    "Expected only the valid traces",
                    sourceLocation: sourceLocation)
        } catch {
            Issue.record("Expected to load the valid traces, got \(error) instead",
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




