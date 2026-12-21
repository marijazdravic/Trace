//
//  BlockStore.swift
//  TraceCore
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation

public protocol BlockStore {
    func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace?
    func delete(traceWith id: UUID) throws
    func delete(blockWith id: UUID) throws
    func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws
    func updateText(_ text: String, ofBlockWith blockID: UUID) throws
}

public enum BlockStoreError: Error {
    case traceNotFound
    case textBlockNotFound
}
