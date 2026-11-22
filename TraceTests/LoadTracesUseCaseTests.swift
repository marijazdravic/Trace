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
    
    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }
}




