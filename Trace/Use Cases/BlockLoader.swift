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

    public enum SaveError: Error {
        case failed
    }

    public init(store: BlockStore) {
        self.store = store
    }

    public func removeBlock(with id: UUID) throws {
        do {
            let trace = try retrieveTrace(containingBlockWith: id)
            if let removal = trace?.removal(ofBlockWith: id) {
                try execute(removal)
            }
        } catch {
            throw RemoveError.failed
        }
    }

    public func appendPhotoBlock(id: UUID, createdAt: Date, toTraceWith traceID: UUID) throws {
        do {
            try store.insert(LocalBlock(id: id, createdAt: createdAt, content: .photo), intoTraceWith: traceID)
        } catch {
            throw SaveError.failed
        }
    }

    public func addTextBlock(id: UUID, createdAt: Date, text: TextContent, toTraceWith traceID: UUID) throws {
        try store.insert(LocalBlock(id: id, createdAt: createdAt, content: .text(text.text)), intoTraceWith: traceID)
    }

    private func retrieveTrace(containingBlockWith id: UUID) throws -> Trace? {
        guard let localTrace = try store.retrieveTrace(containingBlockWith: id) else { return nil }
        guard let trace = localTrace.toModel() else { throw RemoveError.failed }
        return trace
    }

    private func execute(_ removal: BlockRemoval) throws {
        switch removal {
        case let .deleteTrace(traceID):
            try store.delete(traceWith: traceID)
        case let .removeBlock(blockID):
            try store.delete(blockWith: blockID)
        }
    }
}
