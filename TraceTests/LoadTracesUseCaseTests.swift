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
        try store.completeInsertion(with: error)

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
        let trace1 = Trace(id: UUID(), photo: anyPhoto())
        let trace2 = Trace(id: UUID(), photo: anyPhoto())
        let (sut, store) = makeSUT()

        try store.completeRetrievals(with: [trace1, trace2])

        let traces = try sut.loadTraces()

        #expect(traces == [trace1, trace2])
    }

    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }
}




