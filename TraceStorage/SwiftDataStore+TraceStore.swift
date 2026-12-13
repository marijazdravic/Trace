//
//  SwiftDataStore+TraceStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 13.12.2026..
//

import Foundation
import SwiftData
import TraceCore

extension SwiftDataStore: TraceStore {

    public enum Error: Swift.Error {
        case emptyTrace
        case duplicateID
    }

    public func retrieve() throws -> [LocalTrace] {
        let context = makeContext()
        return try context.fetch(FetchDescriptor<TraceRecord>())
            .map {
                LocalTrace(id: $0.id, createdAt: $0.createdAt,
                           blocks: $0.localBlocks)
            }
    }

    public func insert(_ trace: LocalTrace) throws {
        let context = makeContext()
        try validate(trace)
        try rejectDuplicateID(trace.id, in: context)
        context.insert(TraceRecord(trace))
        try context.save()
    }

    public func delete(traceWith id: UUID) throws {
        let context = makeContext()
        let descriptor = FetchDescriptor<TraceRecord>(
            predicate: #Predicate { $0.id == id })
        try context.fetch(descriptor).forEach(context.delete)
        try context.save()
    }

    private func rejectDuplicateID(_ traceId: UUID, in context: ModelContext) throws {
        let descriptor = FetchDescriptor<TraceRecord>(
            predicate: #Predicate { $0.id == traceId }
        )

        if try context.fetchCount(descriptor) > 0 {
            throw SwiftDataStore.Error.duplicateID
        }
    }
    
    private func makeContext() -> ModelContext {
        let context = ModelContext(modelContainer)
        context.autosaveEnabled = false
        return context
    }
    
    private func validate(_ trace: LocalTrace) throws {
        if trace.blocks.isEmpty {
            throw SwiftDataStore.Error.emptyTrace
        }
    }
}
