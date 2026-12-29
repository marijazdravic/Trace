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
        case retrieveTrace(with: UUID)
        case deleteBlock(UUID)
        case insert(LocalBlock, intoTraceWith: UUID)
        case updateText(String, ofBlockWith: UUID)
    }
    
    private var traceRetrievalResult: Result<LocalTrace?, Error> = .success(nil)
    private var blockDeletionError: Error?
    private var textUpdateError: Error?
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
    
    func retrieve(traceWith id: UUID) throws -> LocalTrace? {
        receivedMessages.append(.retrieveTrace(with: id))
        return try traceRetrievalResult.get()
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
        traceRetrievalResult = .failure(storeError)
    }

    func completeRetrieval(with traces: [LocalTrace]) {
        retrievalResult = .success(traces)
    }
    
    func completeDeletion(with storeError: Error) {
        deletionError = storeError
    }

    func delete(blockWith id: UUID) throws {
        receivedMessages.append(.deleteBlock(id))
        if let blockDeletionError {
            throw blockDeletionError
        }
    }

    func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
        receivedMessages.append(.insert(block, intoTraceWith: traceID))
        if let insertionError {
            throw insertionError
        }
    }

    func updateText(_ text: String, ofBlockWith blockID: UUID) throws {
        receivedMessages.append(.updateText(text, ofBlockWith: blockID))
        if let textUpdateError {
            throw textUpdateError
        }
    }

    func completeRetrieval(with trace: LocalTrace) {
        traceRetrievalResult = .success(trace)
    }

    func completeBlockDeletion(with error: Error) {
        blockDeletionError = error
    }

    func completeTextUpdate(with error: Error) {
        textUpdateError = error
    }
}
