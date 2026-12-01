//
//  DeleteTraceUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 01.12.2026..
//

import Testing
import TraceCore
import Foundation

struct DeleteTraceUseCaseTests {

    @Test func deleteTrace_requestsTraceDeletion() throws {
        let (sut, store) = makeSUT()
        let trace = anyTrace()
        
        try sut.deleteTrace(with: trace.id)
        
        #expect(store.receivedMessages == [.delete(trace.id)])
    }
    
    // - MARK: -Helpers
    
    func makeSUT() -> (sut: TraceLoader, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceLoader(store: store)
        return (sut, store)
    }
}
