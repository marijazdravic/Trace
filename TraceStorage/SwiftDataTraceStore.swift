//
//  SwiftDataTraceStore.swift
//  TraceStorage
//

import Foundation
import SwiftData
import TraceCore

public final class SwiftDataTraceStore: TraceStore {

    private struct InvalidData: Error {}

    private let modelContainer: ModelContainer
    private let context: ModelContext

    public init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, configurations: configuration)
        context = ModelContext(modelContainer)
    }

    public func retrieve() throws -> [Trace] {
        try context.fetch(FetchDescriptor<TraceRecord>())
            .map {
                guard let photo = Photo(data: $0.photoData) else {
                    throw InvalidData()
                }
                return Trace(id: $0.id, photo: photo)
            }
    }

    public func insert(_ trace: Trace) throws {
        context.insert(TraceRecord(id: trace.id, photoData: trace.photo.data))
        try context.save()
    }
}
