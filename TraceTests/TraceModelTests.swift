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

    @Test
    func init_failsOnDuplicateBlockIDs() {
        let blockID = UUID()
        let blocks = [anyPhotoBlock(id: blockID), anyTextBlock(id: blockID)]

        let trace = Trace(id: UUID(), createdAt: anyDate(), blocks: blocks)

        #expect(trace == nil)
    }

    @Test
    func removal_deletesTheTraceOfItsOnlyBlock() {
        let onlyBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [onlyBlock])

        #expect(trace.removal(ofBlockWith: onlyBlock.id) == .deleteTrace(trace.id))
    }

    @Test
    func removal_removesOnlyTheBlockWhenTheTraceHasOtherBlocks() {
        let blockToRemove = anyPhotoBlock()
        let trace = anyTrace(blocks: [anyTextBlock(), blockToRemove])

        #expect(trace.removal(ofBlockWith: blockToRemove.id) == .removeBlock(blockToRemove.id))
    }

    @Test
    func removal_removesNothingForABlockOfAnotherTrace() {
        let trace = anyTrace(blocks: [anyPhotoBlock()])

        #expect(trace.removal(ofBlockWith: UUID()) == nil)
    }
}
