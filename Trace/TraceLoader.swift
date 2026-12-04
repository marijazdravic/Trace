//
//  TraceLoader.swift
//  Trace
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation

public final class TraceLoader {
    private let store: TraceStore

    public enum SaveError: Error {
        case failed
    }

    public init(store: TraceStore) {
        self.store = store
    }

    public func saveTrace(trace: Trace) throws {
        guard let localTrace = trace.toLocal() else {
            throw SaveError.failed
        }

        do {
            try store.insert(localTrace)
        } catch {
            throw SaveError.failed
        }
    }

    public func loadTraces() throws -> [Trace] {
        try store.retrieve().toModels()
    }

    public func deleteTrace(with id: UUID) throws {
        try store.delete(traceWith: id)
    }
}

private extension Trace {
    func toLocal() -> LocalTrace? {
        let localBlocks = blocks.compactMap { $0.toLocal() }
        guard localBlocks.count == blocks.count else { return nil }
        return LocalTrace(id: id, createdAt: createdAt, blocks: localBlocks)
    }
}

private extension Block {
    func toLocal() -> LocalBlock? {
        guard let localContent = content.toLocal() else { return nil }
        return LocalBlock(id: id, createdAt: createdAt, content: localContent)
    }
}

private extension BlockContent {
    func toLocal() -> LocalBlockContent? {
        switch self {
        case let .photo(photo): return .photo(photo.data)
        case let .text(textContent): return .text(textContent.text)
        case .unreadable: return nil
        }
    }
}

private extension Array where Element == LocalTrace {
    func toModels() -> [Trace] {
        compactMap { $0.toModel() }
    }
}

public extension LocalTrace {
    func toModel() -> Trace? {
        let models = blocks.compactMap { $0.toModel() }
        guard models.count == blocks.count else { return nil }
        return Trace(id: id, createdAt: createdAt, blocks: models)
    }
}

public extension LocalBlock {
    func toModel() -> Block? {
        guard let blockContent = content.toModel() else { return nil }
        return Block(id: id, createdAt: createdAt, content: blockContent)
    }
}

public extension LocalBlockContent {
    func toModel() -> BlockContent? {
        switch self {
        case let .photo(data):
            return Photo(data: data).map(BlockContent.photo) ?? .unreadable(.photo)
        case let .text(text):
            return TextContent(text).map(BlockContent.text) ?? .unreadable(.text)
        }
    }
}
