//
//  SaveTraceUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 21.11.2026..
//

import TraceCore
import Testing
import Foundation

struct SaveTraceUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()
        
        #expect(store.receivedMessages.isEmpty)
    }
    
    @Test
    func saveTrace_requestsTraceInsertion() {
        let (trace, local) = uniqueTrace()
        let (sut, store) = makeSUT()
        
        try? sut.saveTrace(trace: trace)
        
        #expect(store.receivedMessages == [.insert(local)])
    }
    
    @Test
    func saveTrace_failsOnStoreInsertionError() throws {
        let trace = anyTrace()
        let (sut, store) = makeSUT()
        let error = NSError(domain: "Test", code: 0)
        store.completeInsertion(with: error)
        
        #expect(throws: TraceLoader.SaveError.failed) {
            try sut.saveTrace(trace: trace)
        }
    }
    
    @Test
    func saveTrace_succeedsOnStoreInsertionSuccess() throws {
        let trace = anyTrace()
        let (sut, _) = makeSUT()
        
        #expect(throws: Never.self) {
            try sut.saveTrace(trace: trace)
        }
    }

    @Test
    func saveTrace_failsWithoutRequestingInsertionOnUnreadableBlock() {
        let trace = traceWithUnreadableBlock()
        let (sut, store) = makeSUT()

        #expect(throws: TraceLoader.SaveError.failed) {
            try sut.saveTrace(trace: trace)
        }

        #expect(store.receivedMessages.isEmpty)
    }

    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceLoader, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceLoader(store: store)
        return (sut, store)
    }
}
