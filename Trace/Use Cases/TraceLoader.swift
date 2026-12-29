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

    public enum RemoveError: Error {
        case failed
    }

    public func removeBlock(with id: UUID, fromTraceWith traceID: UUID) throws {
        do {
            let trace = try retrieveTrace(with: traceID)
            if let removal = trace?.removal(ofBlockWith: id) {
                try execute(removal)
            }
        } catch {
            throw RemoveError.failed
        }
    }

    public func appendPhotoBlock(id: UUID, createdAt: Date, toTraceWith traceID: UUID) throws {
        try add(LocalBlock(id: id, createdAt: createdAt, content: .photo), toTraceWith: traceID)
    }

    public func addTextBlock(id: UUID, createdAt: Date, text: TextContent, toTraceWith traceID: UUID) throws {
        try add(LocalBlock(id: id, createdAt: createdAt, content: .text(text.text)), toTraceWith: traceID)
    }

    public func replaceText(with text: TextContent, ofBlockWith id: UUID) throws {
        do {
            try store.updateText(text.text, ofBlockWith: id)
        } catch {
            throw SaveError.failed
        }
    }

    private func add(_ block: LocalBlock, toTraceWith traceID: UUID) throws {
        do {
            guard try store.retrieve(traceWith: traceID) != nil else {
                return try store.insert(LocalTrace(id: traceID, createdAt: block.createdAt, blocks: [block]))
            }
            try store.insert(block, intoTraceWith: traceID)
        } catch {
            throw SaveError.failed
        }
    }

    private func retrieveTrace(with id: UUID) throws -> Trace? {
        guard let localTrace = try store.retrieve(traceWith: id) else { return nil }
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
