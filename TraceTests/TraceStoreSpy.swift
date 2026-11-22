//
//  TraceStoreSpy.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import TraceCore

final class TraceStoreSpy: TraceStore {
    enum Message: Equatable {
        case insert(Trace)
        case retrieve
    }
    
    private(set)var insertionError: Error?
    private var retrievalError: Error?
    private var traces = [Trace]()
    
    var receivedMessages = [Message]()
    
    func insert(_ trace: Trace) throws {
        receivedMessages.append(.insert(trace))
        if let error = insertionError {
            throw error
        }
    }
    
    func retrieve() throws -> [Trace] {
        receivedMessages.append(.retrieve)
        
        if let retrievalError = retrievalError {
            throw retrievalError
        }
        
        return traces
    }
    
    func completeInsertion(with storeError: Error) {
        insertionError = storeError
    }
    
    func completeRetrieval(with storeError: Error) {
        retrievalError = storeError
    }

    func completeRetrievals(with traces: [Trace]) {
        self.traces = traces
    }
}
