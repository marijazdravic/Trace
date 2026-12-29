//
//  TraceStorageIntegrationTests.swift
//  TraceStorageIntegrationTests
//
//  Created by Marija Zdravic on 01.12.2026..
//

import Testing
import Foundation
import SwiftData
import Synchronization
import TraceCore
@testable import TraceStorage

final class TraceStorageIntegrationTests {

    private let temporaryStore: TemporaryStore

    init() throws {
        temporaryStore = try TemporaryStore()
    }
    
    @Test
    func load_deliversNoTracesOnEmptyStore() throws {
        let sut = try makeSUT()

        #expect(try sut.loadTraces() == [])
    }

    @Test
    func load_deliversTraceSavedOnASeparateInstance() throws {
        let sutToSave = try makeSUT()
        let sutToLoad = try makeSUT()
        let trace = anyTrace()

        try sutToSave.saveTrace(trace: trace)

        #expect(try sutToLoad.loadTraces() == [trace])
    }

    @Test
    func load_deliversMixedBlocksSavedOnASeparateInstance() throws {
        let sutToSave = try makeSUT()
        let sutToLoad = try makeSUT()
        let trace = traceWithMixedBlocks()

        try sutToSave.saveTrace(trace: trace)

        #expect(try sutToLoad.loadTraces() == [trace])
    }

    @Test
    func load_deliversPhotoBlockSavedBeforeItsPhoto() throws {
        let sutToSave = try makeSUT()
        let sutToLoad = try makeSUT()
        let photoBlock = Block(id: UUID(), createdAt: anyDate(), content: .photo)
        let trace = anyTrace(blocks: [photoBlock])

        try sutToSave.saveTrace(trace: trace)

        #expect(try sutToLoad.loadTraces() == [trace])
    }

    @Test
    func save_preservesTracesSavedOnASeparateInstance() throws {
        let sutToSaveFirst = try makeSUT()
        let sutToSaveSecond = try makeSUT()
        let sutToLoad = try makeSUT()
        let firstTrace = anyTrace()
        let secondTrace = anyTrace()
        try sutToSaveFirst.saveTrace(trace: firstTrace)

        try sutToSaveSecond.saveTrace(trace: secondTrace)
        let loaded = try sutToLoad.loadTraces()

        #expect(loaded.count == 2)
        #expect(loaded.contains(firstTrace))
        #expect(loaded.contains(secondTrace))
    }

    @Test
    func delete_removesTraceSavedOnASeparateInstance() throws {
        let sutToSave = try makeSUT()
        let sutToDelete = try makeSUT()
        let sutToLoad = try makeSUT()
        let trace = anyTrace()
        try sutToSave.saveTrace(trace: trace)

        try sutToDelete.deleteTrace(with: trace.id)

        #expect(try sutToLoad.loadTraces() == [])
    }

    @Test
    func delete_removesBlocksOfDeletedTrace() throws {
        let sut = try makeSUT()
        let trace = anyTrace(blocks: [anyPhotoBlock(), anyTextBlock()])
        try sut.saveTrace(trace: trace)
        let containerBeforeDeletion = try makeContainer()
        let blocksBeforeDeletion = try ModelContext(containerBeforeDeletion).fetch(FetchDescriptor<BlockRecord>())
        #expect(blocksBeforeDeletion.count == 2)

        try sut.deleteTrace(with: trace.id)

        let containerAfterDeletion = try makeContainer()
        let contextAfterDeletion = ModelContext(containerAfterDeletion)
        #expect(try contextAfterDeletion.fetch(FetchDescriptor<TraceRecord>()).isEmpty)
        #expect(try contextAfterDeletion.fetch(FetchDescriptor<BlockRecord>()).isEmpty)
    }

    @Test
    func load_deliversSavedTraceAfterReopeningStore() throws {
        let trace = anyTrace()
        do {
            let sutToSave = try makeSUT()
            try sutToSave.saveTrace(trace: trace)
        }

        let sutToLoad = try makeSUT()

        #expect(try sutToLoad.loadTraces() == [trace])
    }

    @Test
    func load_deliversSavedMixedBlocksAfterReopeningStore() throws {
        let trace = traceWithMixedBlocks()
        do {
            let sutToSave = try makeSUT()
            try sutToSave.saveTrace(trace: trace)
        }

        let sutToLoad = try makeSUT()

        #expect(try sutToLoad.loadTraces() == [trace])
    }

    @Test
    func delete_persistsDeletionAfterReopeningStore() throws {
        let trace = anyTrace()
        do {
            let sutToDelete = try makeSUT()
            try sutToDelete.saveTrace(trace: trace)
            try sutToDelete.deleteTrace(with: trace.id)
        }

        let sutToLoad = try makeSUT()

        #expect(try sutToLoad.loadTraces() == [])
    }

    @Test
    func save_rejectsDuplicateIDSavedOnASeparateInstance() throws {
        let sutToSave = try makeSUT()
        let sutToDuplicate = try makeSUT()
        let sutToLoad = try makeSUT()
        let trace = anyTrace()
        let duplicate = anyTrace(id: trace.id, blocks: [anyPhotoBlock()])
        try sutToSave.saveTrace(trace: trace)

        #expect(throws: TraceLoader.SaveError.failed) {
            try sutToDuplicate.saveTrace(trace: duplicate)
        }

        #expect(try sutToLoad.loadTraces() == [trace])
    }

    @Test
    func delete_preservesOtherTracesSavedOnASeparateInstance() throws {
        let sutToSave = try makeSUT()
        let sutToDelete = try makeSUT()
        let sutToLoad = try makeSUT()
        let traceToDelete = anyTrace()
        let traceToKeep = anyTrace()
        try sutToSave.saveTrace(trace: traceToDelete)
        try sutToSave.saveTrace(trace: traceToKeep)

        try sutToDelete.deleteTrace(with: traceToDelete.id)

        #expect(try sutToLoad.loadTraces() == [traceToKeep])
    }

    // MARK: - Helpers

    private func makeSUT() throws -> TraceLoader {
        TraceLoader(store: try temporaryStore.makeStore())
    }

    private func makeContainer() throws -> ModelContainer {
        try storeCreation.withLock { _ in
            try ModelContainer(
                for: TraceRecord.self, BlockRecord.self, TextBlockRecord.self, PhotoBlockRecord.self,
                configurations: ModelConfiguration(url: temporaryStore.storeURL)
            )
        }
    }
}
