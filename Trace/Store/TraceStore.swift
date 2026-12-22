//
//  TraceStore.swift
//  Trace
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation

public protocol TraceStore {
    func insert(_ trace: LocalTrace) throws
    func retrieve(traceWith id: UUID) throws -> LocalTrace?
    func retrieve() throws -> [LocalTrace]
    func delete(traceWith id: UUID) throws

    func delete(blockWith id: UUID) throws
    func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws
    func updateText(_ text: String, ofBlockWith blockID: UUID) throws
}

public enum TraceStoreError: Error {
    case emptyTrace
    case duplicateID
    case duplicateBlockID
    case traceNotFound
    case textBlockNotFound
}
