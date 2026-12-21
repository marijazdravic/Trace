//
//  BlockLoader.swift
//  TraceCore
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation

public struct BlockLoader {
    private let store: BlockStore

    public enum RemoveError: Error {
        case failed
    }

    public init(store: BlockStore) {
        self.store = store
    }

    public func removeBlock(with id: UUID) throws {
        do {
            guard let localTrace = try store.retrieveTrace(containingBlockWith: id) else { return }
            guard let trace = localTrace.toModel() else { throw RemoveError.failed }
            switch trace.removal(ofBlockWith: id) {
            case let .deleteTrace(traceID)?:
                try store.delete(traceWith: traceID)
            case let .removeBlock(blockID)?:
                try store.delete(blockWith: blockID)
            case nil:
                return
            }
        } catch {
            throw RemoveError.failed
        }
    }
}
