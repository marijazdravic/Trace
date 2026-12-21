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
        let descriptor = FetchDescriptor<BlockRecord>(predicate: #Predicate { $0.id == blockID })
        return try context.fetch(descriptor).first?.trace?.toLocalTrace()
    }

    public func delete(blockWith id: UUID) throws {}
}
