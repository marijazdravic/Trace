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
    
    private var insertionError: Error?
    
    private var retrievalResult: Result<[Trace], Error> = .success([])
    
    var receivedMessages = [Message]()
    
    func insert(_ trace: Trace) throws {
        receivedMessages.append(.insert(trace))
        if let error = insertionError {
            throw error
        }
    }
    
    func retrieve() throws -> [Trace] {
        receivedMessages.append(.retrieve)
        
       return try retrievalResult.get()
    }
    
    func completeInsertion(with storeError: Error) {
        insertionError = storeError
    }
    
    func completeRetrieval(with storeError: Error) {
        retrievalResult = .failure(storeError)
    }

    func completeRetrieval(with traces: [Trace]) {
        retrievalResult = .success(traces)
    }
}
