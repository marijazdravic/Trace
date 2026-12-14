//
//  SaveTraceFromDraftStorageIntegrationTests.swift
//  TraceStorageIntegrationTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Testing
import TraceCore

final class SaveTraceFromDraftStorageIntegrationTests {

    private let temporaryStore: TemporaryStore

    init() throws {
        temporaryStore = try TemporaryStore()
    }

    @Test
    func saveTrace_persistsTraceAndDraftRemovalAfterReopeningStore() throws {
        let trace = anyTrace()
        do {
            let draftLoader = DraftLoader(store: try temporaryStore.makeStore())
            try draftLoader.saveDraft(anyTextContent())
            let sut = SaveTraceFromDraftLoader(store: try temporaryStore.makeStore())
            try sut.saveTrace(trace: trace)
        }

        let traceLoader = TraceLoader(store: try temporaryStore.makeStore())
        let draftLoader = DraftLoader(store: try temporaryStore.makeStore())
        #expect(try traceLoader.loadTraces() == [trace])
        #expect(try draftLoader.loadDraft() == nil)
    }

    @Test
    func saveTrace_hasNoSideEffectsOnTracesAndStoredDraftOnSaveError() throws {
        let draft = anyTextContent()
        try DraftLoader(store: try temporaryStore.makeStore()).saveDraft(draft)
        let readOnlySUT = SaveTraceFromDraftLoader(store: try temporaryStore.makeStore(allowsSave: false))

        #expect(throws: SaveTraceFromDraftLoader.Error.saveFailure) {
            try readOnlySUT.saveTrace(trace: anyTrace())
        }

        let traceLoader = TraceLoader(store: try temporaryStore.makeStore())
        let draftLoader = DraftLoader(store: try temporaryStore.makeStore())
        #expect(try traceLoader.loadTraces().isEmpty)
        #expect(try draftLoader.loadDraft() == draft)
    }
}
