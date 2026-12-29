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

    public func retrieve(traceWith id: UUID) throws -> LocalTrace? {
        let context = makeContext()
        return try context.fetch(traceDescriptor(for: id)).first?.toLocalTrace()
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
        guard !trace.blocks.isEmpty else { throw TraceStoreError.emptyTrace }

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
            throw TraceStoreError.duplicateID
        }
    }

    func rejectDuplicateBlockIDs(of blocks: [LocalBlock], in context: ModelContext) throws {
        let blockIDs = blocks.map(\.id)
        guard Set(blockIDs).count == blockIDs.count else {
            throw TraceStoreError.duplicateBlockID
        }

        let descriptor = FetchDescriptor<BlockRecord>(predicate: #Predicate { blockIDs.contains($0.id) })
        if try context.fetchCount(descriptor) > 0 {
            throw TraceStoreError.duplicateBlockID
        }
    }

    func traceDescriptor(for id: UUID) -> FetchDescriptor<TraceRecord> {
        FetchDescriptor(predicate: #Predicate { $0.id == id })
    }

    public func delete(blockWith id: UUID) throws {
        let context = makeContext()
        guard let block = try block(with: id, in: context) else { return }
        context.delete(block)
        try context.save()
    }

    public func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
        let context = makeContext()
        guard let trace = try context.fetch(traceDescriptor(for: traceID)).first else {
            throw TraceStoreError.traceNotFound
        }
        try rejectDuplicateBlockIDs(of: [block], in: context)
        let nextPosition = trace.blocks.map(\.position).max().map { $0 + 1 } ?? 0
        trace.blocks.append(block.toRecord(at: nextPosition))
        try context.save()
    }

    public func updateText(_ text: String, ofBlockWith blockID: UUID) throws {
        let context = makeContext()
        guard let textBlock = try block(with: blockID, in: context) as? TextBlockRecord else {
            throw TraceStoreError.textBlockNotFound
        }
        textBlock.text = text
        try context.save()
    }

    private func block(with id: UUID, in context: ModelContext) throws -> BlockRecord? {
        let descriptor = FetchDescriptor<BlockRecord>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }
}
