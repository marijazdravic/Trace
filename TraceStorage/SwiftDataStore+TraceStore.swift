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
        case duplicateBlockID
    }

    public func retrieve() throws -> [LocalTrace] {
        let context = makeContext()
        return try context.fetch(FetchDescriptor<TraceRecord>())
            .map { $0.toLocalTrace() }
    }

    public func insert(_ trace: LocalTrace) throws {
        let context = makeContext()
        try insert(trace, in: context)
        try context.save()
    }

    func insert(_ trace: LocalTrace, in context: ModelContext) throws {
        guard !trace.blocks.isEmpty else { throw Error.emptyTrace }

        try rejectDuplicateID(trace.id, in: context)
        try rejectDuplicateBlockIDs(of: trace.blocks, in: context)
        context.insert(TraceRecord(trace))
    }

    public func delete(traceWith id: UUID) throws {
        let context = makeContext()
        let records = try context.fetch(traceDescriptor(for: id))
        records.forEach(context.delete)
        try context.save()
    }

    private func rejectDuplicateID(_ traceId: UUID, in context: ModelContext) throws {
        if try context.fetchCount(traceDescriptor(for: traceId)) > 0 {
            throw Error.duplicateID
        }
    }

    private func rejectDuplicateBlockIDs(of blocks: [LocalBlock], in context: ModelContext) throws {
        let blockIDs = blocks.map(\.id)
        guard Set(blockIDs).count == blockIDs.count else {
            throw Error.duplicateBlockID
        }

        let descriptor = FetchDescriptor<BlockRecord>(predicate: #Predicate { blockIDs.contains($0.id) })
        if try context.fetchCount(descriptor) > 0 {
            throw Error.duplicateBlockID
        }
    }

    private func traceDescriptor(for id: UUID) -> FetchDescriptor<TraceRecord> {
        FetchDescriptor(predicate: #Predicate { $0.id == id })
    }
}
