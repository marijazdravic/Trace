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
        case insert(LocalTrace)
        case retrieve
        case delete(UUID)
    }
    
    private var insertionError: Error?
    private var deletionError: Error?
    
    private var retrievalResult: Result<[LocalTrace], Error> = .success([])
    
    private(set) var receivedMessages = [Message]()
    
    func insert(_ trace: LocalTrace) throws {
        receivedMessages.append(.insert(trace))
        if let error = insertionError {
            throw error
        }
    }
    
    func retrieve() throws -> [LocalTrace] {
        receivedMessages.append(.retrieve)
        
       return try retrievalResult.get()
    }
    
    func delete(traceWith id: UUID) throws {
        receivedMessages.append(.delete(id))
        if let error = deletionError {
            throw error
        }
    }
    
    func completeInsertion(with storeError: Error) {
        insertionError = storeError
    }
    
    func completeRetrieval(with storeError: Error) {
        retrievalResult = .failure(storeError)
    }

    func completeRetrieval(with traces: [LocalTrace]) {
        retrievalResult = .success(traces)
    }
    
    func completeDeletion(with storeError: Error) {
        deletionError = storeError
    }
}
