//
//  TraceStore.swift
//  Trace
//
//  Created by Marija Zdravic on 22.11.2026..
//

public protocol TraceStore {
    func insert(_ trace: Trace) throws
    func retrieve() throws -> [Trace]
}
