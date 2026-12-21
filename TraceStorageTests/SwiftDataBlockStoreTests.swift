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

    // MARK: - Helpers

    private func makeSUT() throws -> SwiftDataStore {
        try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}
