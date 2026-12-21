//
//  BlockStorageIntegrationTests.swift
//  TraceStorageIntegrationTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing
import TraceCore
import TraceStorage

final class BlockStorageIntegrationTests {

    private let temporaryStore: TemporaryStore

    init() throws {
        temporaryStore = try TemporaryStore()
    }

    @Test
    func removeBlock_deletesTheTraceOfAnAbandonedOnlyPhotoBlock() throws {
        let abandonedPhotoBlock = anyPhotoBlock()
        let traceToDelete = anyTrace(blocks: [abandonedPhotoBlock])
        let traceToKeep = anyTrace()
        try makeTraceLoader().saveTrace(trace: traceToDelete)
        try makeTraceLoader().saveTrace(trace: traceToKeep)

        try makeSUT().removeBlock(with: abandonedPhotoBlock.id)

        #expect(try makeTraceLoader().loadTraces() == [traceToKeep])
    }

    @Test
    func removeBlock_keepsTheOtherBlocksOfTheTraceOfAnAbandonedPhotoBlock() throws {
        let savedText = anyTextBlock()
        let abandonedPhotoBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [savedText, abandonedPhotoBlock])
        try makeTraceLoader().saveTrace(trace: trace)

        try makeSUT().removeBlock(with: abandonedPhotoBlock.id)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: [savedText])])
    }

    @Test
    func removeBlock_failureLeavesTheStoredTraceUnchanged() throws {
        let abandonedPhotoBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [anyTextBlock(), abandonedPhotoBlock])
        try makeTraceLoader().saveTrace(trace: trace)
        let sutThatCannotSave = BlockLoader(store: try temporaryStore.makeStore(allowsSave: false))

        #expect(throws: BlockLoader.RemoveError.failed) {
            try sutThatCannotSave.removeBlock(with: abandonedPhotoBlock.id)
        }

        #expect(try makeTraceLoader().loadTraces() == [trace])
    }

    // MARK: - Helpers

    private func makeSUT() throws -> BlockLoader {
        BlockLoader(store: try temporaryStore.makeStore())
    }

    private func makeTraceLoader() throws -> TraceLoader {
        TraceLoader(store: try temporaryStore.makeStore())
    }
}
