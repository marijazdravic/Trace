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
        let block = LocalBlock(id: id, createdAt: createdAt, content: .photo)
        do {
            let trace = try store.retrieve(traceWith: traceID)
            try add(block, to: trace, orToNewTraceWith: traceID)
        } catch {
            throw SaveError.failed
        }
    }

    public func saveTextBlock(id: UUID, createdAt: Date, text: TextContent, toTraceWith traceID: UUID) throws {
        let block = LocalBlock(id: id, createdAt: createdAt, content: .text(text.text))
        do {
            let trace = try store.retrieve(traceWith: traceID)
            guard trace?.blocks.contains(where: { $0.id == id }) == true else {
                return try add(block, to: trace, orToNewTraceWith: traceID)
            }
            try store.updateText(text.text, ofBlockWith: id)
        } catch {
            throw SaveError.failed
        }
    }

    public func replaceText(with text: TextContent, ofBlockWith id: UUID) throws {
        do {
            try store.updateText(text.text, ofBlockWith: id)
        } catch {
            throw SaveError.failed
        }
    }

    private func add(_ block: LocalBlock, to trace: LocalTrace?, orToNewTraceWith traceID: UUID) throws {
        guard trace != nil else {
            return try store.insert(LocalTrace(id: traceID, createdAt: block.createdAt, blocks: [block]))
        }
        try store.insert(block, intoTraceWith: traceID)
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
