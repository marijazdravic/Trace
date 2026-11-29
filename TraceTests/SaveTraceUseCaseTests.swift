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
        let trace = Trace(id: UUID(), photo: anyPhoto())
        let (sut, store) = makeSUT()
        
        try? sut.saveTrace(trace: trace)
        
        #expect(store.receivedMessages == [.insert(LocalTrace(id: trace.id, photo: trace.photo.data))])
    }
    
    @Test
    func saveTrace_failsOnStoreInsertionError() throws {
        let trace = Trace(id: UUID(), photo: anyPhoto())
        let (sut, store) = makeSUT()
        let error = NSError(domain: "Test", code: 0)
        
        store.completeInsertion(with: error)
        
        #expect(throws: TraceSaver.SaveError.failed) {
            try sut.saveTrace(trace: trace)
        }
    }
    
    @Test
    func saveTrace_succeedsOnStoreInsertionSuccess() throws {
        let trace = Trace(id: UUID(), photo: anyPhoto())
        let (sut, _) = makeSUT()
        
        #expect(throws: Never.self) {
            try sut.saveTrace(trace: trace)
        }
    }
    
    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }
}
