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
            let trace = try store.retrieveTrace(containingBlockWith: id)
            guard let removal = trace?.toModel()?.removal(ofBlockWith: id) else { return }
            switch removal {
            case let .deleteTrace(traceID):
                try store.delete(traceWith: traceID)
            case let .removeBlock(blockID):
                try store.delete(blockWith: blockID)
            }
        } catch {
            throw RemoveError.failed
        }
    }
}
