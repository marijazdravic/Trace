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
    func loadTraces_requestsTracesRetrieval() throws {
        let (sut, store) = makeSUT()
       
        _ = try sut.loadTraces()
        
        #expect(store.receivedMessages == [.retrieve])
    }
    
    @Test
    func loadTraces_failsOnRetrievalError() throws {
        let (sut, store) = makeSUT()
        let error = NSError(domain: "Test", code: 0)
        store.completeRetrieval(with: error)

        #expect(throws: error) {
            _ = try sut.loadTraces()
        }
    }
    
    @Test
    func loadTraces_deliversNoTracesOnEmptyStore() throws {
        let (sut, _) = makeSUT()

        let traces = try sut.loadTraces()

        #expect(traces.isEmpty)
    }

    @Test
    func loadTraces_deliversTracesOnNonEmptyStore() throws {
        let (sut, store) = makeSUT()
        let (traces, local) = uniqueTraces()

        store.completeRetrieval(with: local)

        let loaded = try sut.loadTraces()

        #expect(loaded == traces)
    }

    @Test
    func loadTraces_failsOnInvalidStoredData() throws {
        let (sut, store) = makeSUT()

        store.completeRetrieval(with: [LocalTrace(id: UUID(), photo: Data())])

        #expect(throws: (any Error).self) {
            try sut.loadTraces()
        }
    }

    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }
    
    private func uniqueTraces() -> (traces: [Trace], local: [LocalTrace]){
        let trace1 = Trace(id: UUID(), photo: anyPhoto())
        let trace2 = Trace(id: UUID(), photo: anyPhoto())
        let local1 = LocalTrace(id: trace1.id, photo: trace1.photo.data)
        let local2 = LocalTrace(id: trace2.id, photo: trace2.photo.data)
        let traces = [trace1, trace2]
        let localTraces = [local1, local2]
        
        return (traces, localTraces)
    }
}




