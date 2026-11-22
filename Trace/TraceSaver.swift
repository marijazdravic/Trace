//
//  TraceSaver.swift
//  Trace
//
//  Created by Marija Zdravic on 22.11.2026..
//

public final class TraceSaver {
    private let store: TraceStore

    public enum SaveError: Error {
        case failed
    }

    public init(store: TraceStore) {
        self.store = store
    }

    public func saveTrace(trace: Trace) throws {
        do {
            try store.insert(trace)
        } catch {
            throw SaveError.failed
        }
    }
    
    public func loadTraces() throws -> [Trace] {
        try store.retrieve()
    }
}
