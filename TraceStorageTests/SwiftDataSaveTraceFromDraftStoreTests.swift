//
//  SwiftDataSaveTraceFromDraftStoreTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Testing
import SwiftData
import TraceCore
import TraceStorage

struct SwiftDataSaveTraceFromDraftStoreTests {

    @Test
    func insertTraceAndDiscardDraft_insertsTrace() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()

        try sut.insertTraceAndDiscardDraft(trace)

        #expect(try sut.retrieve() == [trace])
    }

    @Test
    func insertTraceAndDiscardDraft_removesStoredDraft() throws {
        let sut = try makeSUT()
        try sut.insertDraft(anyText())

        try sut.insertTraceAndDiscardDraft(anyLocalTrace())

        #expect(try sut.retrieveDraft() == nil)
    }

    @Test
    func insertTraceAndDiscardDraft_hasNoSideEffectsOnStoredTraceAndDraftOnDuplicateID() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        let draft = anyText()
        try sut.insertTraceAndDiscardDraft(trace)
        try sut.insertDraft(draft)

        #expect(throws: SwiftDataStore.Error.duplicateID) {
            try sut.insertTraceAndDiscardDraft(anyLocalTrace(id: trace.id))
        }

        #expect(try sut.retrieve() == [trace])
        #expect(try sut.retrieveDraft() == draft)
    }

    // MARK: - Helpers

    private func makeSUT() throws -> SwiftDataStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try SwiftDataStore(configuration: configuration)
    }
}
