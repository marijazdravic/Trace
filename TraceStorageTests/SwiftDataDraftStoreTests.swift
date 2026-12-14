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
        let sut = try makeSUT()

        #expect(try sut.retrieveDraft() == nil)
    }

    @Test
    func retrieveDraft_hasNoSideEffectsOnEmptyStore() throws {
        let sut = try makeSUT()

        #expect(try sut.retrieveDraft() == nil)
        #expect(try sut.retrieveDraft() == nil)
    }

    @Test
    func retrieveDraft_deliversStoredTextAfterSaving() throws {
        let sut = try makeSUT()
        let text = anyTextWithWhitespace()

        try sut.insertDraft(text)

        #expect(try sut.retrieveDraft() == text)
    }
    
    @Test
    func retrieveDraft_hasNoSideEffectsOnStoredDraft() throws {
        let sut = try makeSUT()
        let text = anyTextWithWhitespace()
        
        try sut.insertDraft(text)

        #expect(try sut.retrieveDraft() == text)
        #expect(try sut.retrieveDraft() == text)
    }

    @Test
    func insertDraft_replacesPreviouslyInsertedDraft() throws {
        let sut = try makeSUT()
        let text = anyTextWithWhitespace()
        let newText = anyText()
        
        try sut.insertDraft(text)
        try sut.insertDraft(newText)

        #expect(try sut.retrieveDraft() == newText)
    }

    @Test
    func deleteDraft_succeedsOnEmptyStore() throws {
        let sut = try makeSUT()

        try sut.deleteDraft()

        #expect(try sut.retrieveDraft() == nil)
    }

    @Test
    func deleteDraft_removesStoredDraft() throws {
        let sut = try makeSUT()
        try sut.insertDraft(anyTextWithWhitespace())

        try sut.deleteDraft()

        #expect(try sut.retrieveDraft() == nil)
    }

    @Test
    func deleteDraft_removesStoredDraftAfterReplacement() throws {
        let sut = try makeSUT()
        try sut.insertDraft(anyTextWithWhitespace())
        try sut.insertDraft(anyText())

        try sut.deleteDraft()

        #expect(try sut.retrieveDraft() == nil)
    }

    // MARK: - Helpers

    private func makeSUT() throws -> SwiftDataStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try SwiftDataStore(configuration: configuration)
    }
}
