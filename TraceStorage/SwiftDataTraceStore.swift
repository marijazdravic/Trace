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
    private let context: ModelContext

    public init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, configurations: configuration)
        context = ModelContext(modelContainer)
    }

    public func retrieve() throws -> [LocalTrace] {
        try context.fetch(saveRecords)
            .map {
                return LocalTrace(id: $0.id, photo: $0.photoData)
            }
    }

    public func insert(_ trace: LocalTrace) throws {
        try checkIfIdExists(trace.id)
        context.insert(TraceRecord(id: trace.id, photoData: trace.photo))
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
    
    private var saveRecords: FetchDescriptor<TraceRecord> {
        var descriptor = FetchDescriptor<TraceRecord>()
        descriptor.includePendingChanges = false
        return descriptor
    }
    
    private func checkIfIdExists(_ traceId: UUID) throws {
        let descriptor = FetchDescriptor<TraceRecord>(
            predicate: #Predicate { $0.id == traceId }
        )
        
        if try context.fetchCount(descriptor) > 0 {
            throw DuplicateIDError()
        }
    }
}
