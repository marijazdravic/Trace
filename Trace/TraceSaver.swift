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
            try store.insert(localTrace(trace: trace))
        } catch {
            throw SaveError.failed
        }
    }
    
    public func loadTraces() throws -> [Trace] {
        try store.retrieve().toModels()
    }
    
    private func localTrace(trace: Trace) -> LocalTrace {
        return LocalTrace(id: trace.id, photo: trace.photo.data)
    }
}

private struct InvalidData: Error {}

private extension Array where Element == LocalTrace {
    func toModels() throws -> [Trace] {
        try map { local in
            guard let photo = Photo(data: local.photo) else {
                throw InvalidData()
            }
            return Trace(id: local.id, photo: photo)
        }
    }
}
