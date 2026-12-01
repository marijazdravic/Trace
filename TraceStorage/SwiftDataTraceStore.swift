//
//  SwiftDataTraceStore.swift
//  TraceStorage
//

import Foundation
import SwiftData
import TraceCore

public final class SwiftDataTraceStore: TraceStore {
    
    private struct DuplicateIDError: Error {}

    private let modelContainer: ModelContainer

    public init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, configurations: configuration)
    }
    
    public func retrieve() throws -> [LocalTrace] {
        let context = ModelContext(modelContainer)
        return try context.fetch(FetchDescriptor<TraceRecord>())
            .map {
                return LocalTrace(id: $0.id, photo: $0.photoData)
            }
    }

    public func insert(_ trace: LocalTrace) throws {
        let context = ModelContext(modelContainer)
        try checkIfIdExists(trace.id, in: context)
        context.insert(TraceRecord(id: trace.id, photoData: trace.photo))
        try context.save()
    }
    
    public func delete(traceWith id: UUID) throws {
        let context = ModelContext(modelContainer)
        let descriptor = FetchDescriptor<TraceRecord>(
            predicate: #Predicate { $0.id == id })
        try context.fetch(descriptor).forEach(context.delete)
        try context.save()
    }
    
    private func checkIfIdExists(_ traceId: UUID, in context: ModelContext) throws {
        let descriptor = FetchDescriptor<TraceRecord>(
            predicate: #Predicate { $0.id == traceId }
        )
        
        if try context.fetchCount(descriptor) > 0 {
            throw DuplicateIDError()
        }
    }
}
