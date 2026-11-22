//
//  SaveTraceUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Testing
import Foundation

protocol TraceStore {
    func insert(_ trace: Trace) throws
}

struct Trace: Equatable {
    let id: UUID
    let photo: Data
}

final class TraceSaver {
    private let store: TraceStore
    
    enum SaveError: Error {
        case failed
    }
    
    init(store: TraceStore) {
        self.store = store
    }
    
    func saveTrace(trace: Trace) throws {
        do {
            try store.insert(trace)
        } catch {
            throw SaveError.failed
        }
    }
}

struct SaveTraceUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()
        
        #expect(store.receivedMessages.isEmpty)
    }
    
    @Test
    func saveTrace_requestsTraceInsertion() throws {
        let trace = Trace(id: UUID(), photo: anyData())
        let (sut, store) = makeSUT()
        
        try sut.saveTrace(trace: trace)
        
        #expect(store.receivedMessages == [.insert(trace)])
    }
    
    @Test
    func saveTrace_failsOnStoreInsertionError() throws {
        let trace = Trace(id: UUID(), photo: anyData())
        let (sut, store) = makeSUT()
        let error = NSError(domain: "Test", code: 0)
        
        try store.completeInsertionWith(error)
        
        #expect(throws: TraceSaver.SaveError.failed) {
            try sut.saveTrace(trace: trace)
        }
    }
    
    @Test
    func saveTrace_succeedsOnStoreInsertionSuccess() throws {
        let trace = Trace(id: UUID(), photo: anyData())
        let (sut, _) = makeSUT()
        
        #expect(throws: Never.self) {
            try sut.saveTrace(trace: trace)
        }
    }
    
    private func anyData() -> Data {
        Data("any".utf8)
    }

    private func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }
    
    private final class TraceStoreSpy: TraceStore {
        enum Message: Equatable {
            case insert(Trace)
        }
        
        private(set)var error: Error?
        
        var receivedMessages = [Message]()
        
        func insert(_ trace: Trace) throws {
            receivedMessages.append(.insert(trace))
            if let error = error {
                throw error
            }
        }
        
        func completeInsertionWith(_ storeError: Error) throws {
            error = storeError
        }
    }
}
