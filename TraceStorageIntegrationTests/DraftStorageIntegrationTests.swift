//
//  DraftStorageIntegrationTests.swift
//  TraceStorageIntegrationTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Testing
import Foundation
import SwiftData
import TraceCore
import TraceStorage

final class DraftStorageIntegrationTests {

    private let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

    init() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    @Test
    func loadDraft_deliversDraftSavedOnASeparateInstance() throws {
        let sutToSave = try makeSUT()
        let sutToLoad = try makeSUT()
        let draft = anyTextContent()
        
        try sutToSave.saveDraft(draft)
        
        #expect(try sutToLoad.loadDraft() == draft)
    }

    @Test
    func saveDraft_replacesDraftSavedOnASeparateInstance() throws {
        let sutToSaveDraft = try makeSUT()
        let sutToSaveEdit = try makeSUT()
        let sutToLoad = try makeSUT()
        let draft = anyTextContent()
        let edit = anyTextContent(anyTextWithWhitespace())
        
        try sutToSaveDraft.saveDraft(draft)
        try sutToSaveEdit.saveDraft(edit)
        
        #expect(try sutToLoad.loadDraft() == edit)
    }

    @Test
    func loadDraft_deliversLatestDraftAfterReopeningStore() throws {
        let draft = anyTextContent()
        let edit = anyTextContent(anyTextWithWhitespace())
        
        do {
            let sutToSave = try makeSUT()
            try sutToSave.saveDraft(draft)
            let sutToEdit = try makeSUT()
            try sutToEdit.saveDraft(edit)
        }
        
        let sutToLoad = try makeSUT()
        #expect(try sutToLoad.loadDraft() == edit)
    }

    @Test
    func discardDraft_persistsDeletionAfterReopeningStore() throws {
        let draft = anyTextContent()
        
        do {
            let sutToSave = try makeSUT()
            try sutToSave.saveDraft(draft)
            let sutToDelete = try makeSUT()
            try sutToDelete.discardDraft()
        }
        
        let sutToLoad = try makeSUT()
        #expect(try sutToLoad.loadDraft() == nil)
    }

    @Test
    func discardDraft_hasNoSideEffectsOnStoredDraftOnDeletionError() throws {
        let sut = try makeSUT()
        let draft = anyTextContent()
        try sut.saveDraft(draft)
        let readOnlySUT = try makeSUT(allowsSave: false)

        #expect(throws: DraftLoader.Error.deletionFailure) {
            try readOnlySUT.discardDraft()
        }
        
        let sutToLoad = try makeSUT()
        #expect(try sutToLoad.loadDraft() == draft)
    }

    @Test
    func saveDraft_hasNoSideEffectsOnStoredDraftOnSaveError() throws {
        let sut = try makeSUT()
        let draft = anyTextContent()
        let edit = anyTextContent("another")
        try sut.saveDraft(draft)
        let sutToFailSave = try makeSUT(allowsSave: false)

        #expect(throws: DraftLoader.Error.saveFailure) {
            try sutToFailSave.saveDraft(edit)
        }
        
        let sutToLoad = try makeSUT()
        #expect(try sutToLoad.loadDraft() == draft)
    }

    @Test
    func saveDraft_hasNoSideEffectsOnEmptyStoreOnSaveError() throws {
        let sut = try makeSUT()
        let onlyReadSUT = try makeSUT(allowsSave: false)
        let draft = anyTextContent()
        
        #expect(throws: DraftLoader.Error.saveFailure) {
            try onlyReadSUT.saveDraft(draft)
        }
        
        #expect(try sut.loadDraft() == nil)
    }

    // MARK: - Helpers

    private func makeSUT(allowsSave: Bool = true) throws -> DraftLoader {
        let configuration = ModelConfiguration(
            url: directory.appendingPathComponent("trace.store"),
            allowsSave: allowsSave
        )
        return DraftLoader(store: try SwiftDataStore(configuration: configuration))
    }
}
