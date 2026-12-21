//
//  SwiftDataStore+BlockStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import SwiftData
import TraceCore

extension SwiftDataStore: BlockStore {
    public func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace? {
        let context = makeContext()
        return try block(with: blockID, in: context)?.trace?.toLocalTrace()
    }

    public func delete(blockWith id: UUID) throws {
        let context = makeContext()
        guard let block = try block(with: id, in: context) else { return }
        context.delete(block)
        try context.save()
    }

    public func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
        throw BlockStoreError.traceNotFound
    }

    private func block(with id: UUID, in context: ModelContext) throws -> BlockRecord? {
        let descriptor = FetchDescriptor<BlockRecord>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }
}
