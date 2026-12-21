//
//  SwiftDataBlockStoreTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import SwiftData
import Testing
import TraceCore
import TraceStorage

@Suite(.serialized)
struct SwiftDataBlockStoreTests {
    @Test
    func retrieveTrace_deliversNothingForAnUnknownBlock() throws {
        let sut = try makeSUT()
        try sut.insert(anyLocalTrace())

        #expect(try sut.retrieveTrace(containingBlockWith: UUID()) == nil)
    }

    @Test
    func retrieveTrace_deliversTheTraceContainingTheBlock() throws {
        let sut = try makeSUT()
        let block = anyLocalPhotoBlock()
        let trace = anyLocalTrace(blocks: [anyLocalTextBlock(), block])
        try sut.insert(anyLocalTrace())
        try sut.insert(trace)

        #expect(try sut.retrieveTrace(containingBlockWith: block.id) == trace)
    }

    @Test
    func deleteBlock_changesNothingForAnUnknownBlock() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        try sut.delete(blockWith: UUID())

        #expect(try sut.retrieve() == [trace])
    }

    // MARK: - Helpers

    private func makeSUT() throws -> BlockStore & TraceStore {
        try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}
