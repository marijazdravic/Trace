//
//  CapturePhotoUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Testing
import Foundation

protocol TraceStore {
    func insert(_ trace: Trace)
}
  
struct Trace {
    let id: UUID
    let photo: Data
}

final class TraceSaver {
    private let store: TraceStore
    
    init(store: TraceStore) {
        self.store = store
    }
    
    func saveTrace(trace: Trace) {
        store.insert(trace)
    }
}

struct CapturePhotoUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()

        #expect(store.receivedMessages.isEmpty)
    }
    
    @Test
    func saveTrace_requestsTraceInsertion() {
        let trace = Trace(id: UUID(), photo: Data("any".utf8))
        let (sut, store) = makeSUT()
        
        sut.saveTrace(trace: trace)
        
        #expect(store.receivedMessages == [.insert])
    }
        

    private func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }

    private final class TraceStoreSpy: TraceStore {
        enum Message {
            case insert
        }
        
        var receivedMessages = [Message]()
        
        func insert(_ trace: Trace) {
            receivedMessages.append(.insert)
        }
    }
}
