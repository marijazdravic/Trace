//
//  TraceModelTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 03.12.2026..
//

import Foundation
import Testing
import TraceCore

struct TraceModelTests {

    @Test
    func init_failsWithoutBlocks() {
        let trace = Trace(id: UUID(), createdAt: anyDate(), blocks: [])

        #expect(trace == nil)
    }
}
