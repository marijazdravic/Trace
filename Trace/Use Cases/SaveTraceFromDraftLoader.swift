//
//  SaveTraceFromDraftLoader.swift
//  TraceCore
//
//  Created by Marija Zdravic on 14.12.2026..
//

public final class SaveTraceFromDraftLoader {
    public enum Error: Swift.Error {
        case saveFailure
    }

    private let store: SaveTraceFromDraftStore

    public init(store: SaveTraceFromDraftStore) {
        self.store = store
    }

    public func saveTrace(trace: Trace) throws {
        guard let localTrace = trace.toLocal() else { throw Error.saveFailure }

        do {
            try store.insertTraceAndDiscardDraft(localTrace)
        } catch {
            throw Error.saveFailure
        }
    }
}
