//
//  TraceStore.swift
//  Trace
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation

public protocol TraceStore {
    func insert(_ trace: LocalTrace) throws
    func retrieve() throws -> [LocalTrace]
    func delete(traceWith id: UUID) throws
}
