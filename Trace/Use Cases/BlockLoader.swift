//
//  BlockLoader.swift
//  TraceCore
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation

public struct BlockLoader {
    private let store: BlockStore

    public init(store: BlockStore) {
        self.store = store
    }

    public func removeBlock(with id: UUID) throws {
        guard let trace = try store.retrieveTrace(containingBlockWith: id) else { return }
        try store.delete(traceWith: trace.id)
    }
}
