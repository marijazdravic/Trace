//
//  SwiftDataTraceStore.swift
//  TraceStorage
//

import Foundation
import SwiftData
import TraceCore

public final class SwiftDataTraceStore: TraceStore {
    
    private struct DuplicateIDError: Swift.Error {}
    
    public enum Error: Swift.Error {
        case emptyTrace
    }

    private let modelContainer: ModelContainer

    public init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, BlockRecord.self, TextBlockRecord.self, PhotoBlockRecord.self, configurations: configuration)
    }
    
    public func retrieve() throws -> [LocalTrace] {
        let context = ModelContext(modelContainer)
        return try context.fetch(FetchDescriptor<TraceRecord>())
            .map {
                LocalTrace(id: $0.id, createdAt: $0.createdAt,
                           blocks: $0.localBlocks)
            }
    }

    public func insert(_ trace: LocalTrace) throws {
        let context = ModelContext(modelContainer)
        context.autosaveEnabled = false
        if trace.blocks.isEmpty {
            throw SwiftDataTraceStore.Error.emptyTrace
        }
        try rejectDuplicateID(trace.id, in: context)
        context.insert(TraceRecord(id: trace.id, createdAt: trace.createdAt, blocks: TraceRecord.blocksFrom(trace.blocks)))
        try context.save()
    }

    public func delete(traceWith id: UUID) throws {
        let context = ModelContext(modelContainer)
        context.autosaveEnabled = false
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
            throw DuplicateIDError()
        }
    }
}
