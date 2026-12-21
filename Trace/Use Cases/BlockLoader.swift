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
        _ = try store.retrieveTrace(containingBlockWith: id)
    }
}
