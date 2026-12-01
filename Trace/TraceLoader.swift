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
        do {
            try store.insert(localTrace(trace: trace))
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
    
    private func localTrace(trace: Trace) -> LocalTrace {
        return LocalTrace(id: trace.id, photo: trace.photo.data)
    }
}

private extension Array where Element == LocalTrace {
    func toModels() -> [Trace] {
        compactMap { local in
            guard let photo = Photo(data: local.photo) else { return nil }
            return Trace(id: local.id, photo: photo)
        }
    }
}
