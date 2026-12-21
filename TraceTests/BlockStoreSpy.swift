//
//  BlockStoreSpy.swift
//  TraceTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import TraceCore

final class BlockStoreSpy: BlockStore {
    enum Message: Equatable {
        case retrieveTrace(containingBlockWith: UUID)
        case deleteTrace(UUID)
        case deleteBlock(UUID)
        case insert(LocalBlock, intoTraceWith: UUID)
        case updateText(String, ofBlockWith: UUID)
    }

    private var retrievalResult: Result<LocalTrace?, Error> = .success(nil)
    private var traceDeletionError: Error?
    private var insertionError: Error?

    private(set) var receivedMessages = [Message]()

    func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace? {
        receivedMessages.append(.retrieveTrace(containingBlockWith: blockID))
        return try retrievalResult.get()
    }

    func delete(traceWith id: UUID) throws {
        receivedMessages.append(.deleteTrace(id))
        if let traceDeletionError {
            throw traceDeletionError
        }
    }

    func delete(blockWith id: UUID) throws {
        receivedMessages.append(.deleteBlock(id))
    }

    func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
        receivedMessages.append(.insert(block, intoTraceWith: traceID))
        if let insertionError {
            throw insertionError
        }
    }

    func updateText(_ text: String, ofBlockWith blockID: UUID) throws {
        receivedMessages.append(.updateText(text, ofBlockWith: blockID))
    }

    func completeRetrieval(with trace: LocalTrace) {
        retrievalResult = .success(trace)
    }

    func completeRetrieval(with error: Error) {
        retrievalResult = .failure(error)
    }

    func completeTraceDeletion(with error: Error) {
        traceDeletionError = error
    }

    func completeInsertion(with error: Error) {
        insertionError = error
    }
}
