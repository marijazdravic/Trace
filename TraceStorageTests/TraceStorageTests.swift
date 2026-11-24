//
//  TraceStorageTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Testing
import TraceCore
import Foundation

class SwiftDataTraceStore {
    func retrieve() throws -> [Trace] {
        return []
    }
}

struct TraceStorageTests {
    
    @Test
    func retrieve_deliversEmptyOnEptyCache() throws {
        let sut = SwiftDataTraceStore()
        
        #expect(try sut.retrieve() == [])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnEmptyStore() throws {
        let sut = SwiftDataTraceStore()
        
        #expect(try sut.retrieve() == [])
        #expect(try sut.retrieve() == [])
    }
}
