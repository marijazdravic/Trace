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
