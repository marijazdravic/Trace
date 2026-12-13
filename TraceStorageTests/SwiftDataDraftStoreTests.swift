//
//  SwiftDataDraftStoreTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 13.12.2026..
//

import Testing
import TraceCore
import SwiftData
import TraceStorage

struct SwiftDataDraftStoreTests {

    @Test
    func retrieveDraft_deliversNoDraftOnEmptyStore() throws {
        let sut = try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
        #expect(try sut.retrieveDraft() == nil)
    }
}
