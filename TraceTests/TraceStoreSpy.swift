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
    
    private(set)var error: Error?
    private var retrievalError: Error?
    
    var receivedMessages = [Message]()
    
    func insert(_ trace: Trace) throws {
        receivedMessages.append(.insert(trace))
        if let error = error {
            throw error
        }
    }
    
    func retrieve() throws -> [Trace] {
        receivedMessages.append(.retrieve)
        
        if let retrievalError = retrievalError {
            throw retrievalError
        }
        
        return []
    }
    
    func completeInsertion(with storeError: Error) throws {
        retrievalError = storeError
    }
}

