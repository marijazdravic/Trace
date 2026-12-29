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
    func removeBlock_preservesBothTracesAndPhotoWhenTheBlockBelongsToAnotherTrace() throws {
        let photoBlock = anyPhotoBlock()
        let owner = anyTrace(blocks: [photoBlock])
        let other = anyTrace()
        let mainImage = try #require(Photo(data: Data([1, 2])))
        let thumbnail = try #require(Photo(data: Data([3])))
        try makeTraceLoader().saveTrace(trace: owner)
        try makeTraceLoader().saveTrace(trace: other)
        try makePhotoLoader().save(blockID: photoBlock.id, mainImage: mainImage, thumbnail: thumbnail)

        try makeSUT().removeBlock(with: photoBlock.id, fromTraceWith: other.id)

        let traces = try makeTraceLoader().loadTraces()
        #expect(traces.count == 2)
        #expect(traces.contains(owner))
        #expect(traces.contains(other))
        let store: PhotoStore = try temporaryStore.makeStore()
        #expect(try store.retrieve(blockID: photoBlock.id, version: .mainImage) == mainImage.data)
        #expect(try store.retrieve(blockID: photoBlock.id, version: .thumbnail) == thumbnail.data)
    }

    @Test
    func removeBlock_deletesTheTraceOfAnAbandonedOnlyPhotoBlock() throws {
        let abandonedPhotoBlock = anyPhotoBlock()
        let traceToDelete = anyTrace(blocks: [abandonedPhotoBlock])
        let traceToKeep = anyTrace()
        try makeTraceLoader().saveTrace(trace: traceToDelete)
        try makeTraceLoader().saveTrace(trace: traceToKeep)

        try makeSUT().removeBlock(with: abandonedPhotoBlock.id, fromTraceWith: traceToDelete.id)

        #expect(try makeTraceLoader().loadTraces() == [traceToKeep])
    }

    @Test
    func removeBlock_keepsTheOtherBlocksOfTheTraceOfAnAbandonedPhotoBlock() throws {
        let savedText = anyTextBlock()
        let abandonedPhotoBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [savedText, abandonedPhotoBlock])
        try makeTraceLoader().saveTrace(trace: trace)

        try makeSUT().removeBlock(with: abandonedPhotoBlock.id, fromTraceWith: trace.id)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: [savedText])])
    }

    @Test
    func removeBlock_failureLeavesTheStoredTraceUnchanged() throws {
        let abandonedPhotoBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [anyTextBlock(), abandonedPhotoBlock])
        try makeTraceLoader().saveTrace(trace: trace)
        let sutThatCannotSave = TraceLoader(store: try temporaryStore.makeStore(allowsSave: false))

        #expect(throws: TraceLoader.RemoveError.failed) {
            try sutThatCannotSave.removeBlock(with: abandonedPhotoBlock.id, fromTraceWith: trace.id)
        }

        #expect(try makeTraceLoader().loadTraces() == [trace])
    }

    @Test
    func removeBlock_removesTheSavedPhotoOfTheRemovedBlock() throws {
        let photoBlock = anyPhotoBlock()
        let mainImage = try #require(Photo(data: Data([1, 2])))
        let thumbnail = try #require(Photo(data: Data([3])))
        let trace = anyTrace(blocks: [anyTextBlock(), photoBlock])
        try makeTraceLoader().saveTrace(trace: trace)
        try makePhotoLoader().save(blockID: photoBlock.id, mainImage: mainImage, thumbnail: thumbnail)

        try makeSUT().removeBlock(with: photoBlock.id, fromTraceWith: trace.id)

        let photoStore: PhotoStore = try temporaryStore.makeStore()
        #expect(throws: PhotoStoreError.photoBlockNotFound) {
            try photoStore.retrieve(blockID: photoBlock.id, version: .thumbnail)
        }
    }

    @Test
    func appendPhotoBlock_addsTheBlockAtTheEndWithoutRewritingSavedBlocks() throws {
        let savedBlocks = [anyPhotoBlock(), anyTextBlock()]
        let trace = anyTrace(blocks: savedBlocks)
        let newPhotoBlock = anyPhotoBlock()
        try makeTraceLoader().saveTrace(trace: trace)

        try makeSUT().appendPhotoBlock(id: newPhotoBlock.id, createdAt: newPhotoBlock.createdAt, toTraceWith: trace.id)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: savedBlocks + [newPhotoBlock])])
    }

    @Test
    func appendPhotoBlock_failureChangesNothingAndRetryWithTheSameIDAppendsOnce() throws {
        let savedBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [savedBlock])
        let newPhotoBlock = anyPhotoBlock()
        try makeTraceLoader().saveTrace(trace: trace)
        let sutThatCannotSave = TraceLoader(store: try temporaryStore.makeStore(allowsSave: false))

        #expect(throws: TraceLoader.SaveError.failed) {
            try sutThatCannotSave.appendPhotoBlock(id: newPhotoBlock.id, createdAt: newPhotoBlock.createdAt, toTraceWith: trace.id)
        }
        #expect(try makeTraceLoader().loadTraces() == [trace])

        try makeSUT().appendPhotoBlock(id: newPhotoBlock.id, createdAt: newPhotoBlock.createdAt, toTraceWith: trace.id)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: [savedBlock, newPhotoBlock])])
    }

    @Test
    func saveTextBlock_addsTheTextAfterThePhotoOfTheTrace() throws {
        let photoBlock = anyPhotoBlock()
        let trace = anyTrace(blocks: [photoBlock])
        let text = "a note on the photo"
        let textBlock = anyTextBlock(text: text)
        try makeTraceLoader().saveTrace(trace: trace)

        try makeSUT().saveTextBlock(id: textBlock.id, createdAt: textBlock.createdAt, text: anyTextContent(text), toTraceWith: trace.id)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: [photoBlock, textBlock])])
    }

    @Test
    func saveTextBlock_createsTheTraceThatTheNextPhotoIsAddedTo() throws {
        let traceID = UUID()
        let textBlock = anyTextBlock(text: anyText())
        let photoBlock = anyPhotoBlock()

        try makeSUT().saveTextBlock(id: textBlock.id, createdAt: textBlock.createdAt, text: anyTextContent(), toTraceWith: traceID)
        try makeSUT().appendPhotoBlock(id: photoBlock.id, createdAt: photoBlock.createdAt, toTraceWith: traceID)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: traceID, createdAt: textBlock.createdAt, blocks: [textBlock, photoBlock])])
    }

    @Test
    func saveTextBlock_replacesTheTextKeepingTheBlockIDDateAndOrderAndThePhoto() throws {
        let photoBlock = anyPhotoBlock()
        let textBlock = anyTextBlock(text: "first draft")
        let newText = "final words"
        let trace = anyTrace(blocks: [photoBlock, textBlock])
        try makeTraceLoader().saveTrace(trace: trace)

        try makeSUT().saveTextBlock(id: textBlock.id, createdAt: .distantFuture, text: anyTextContent(newText), toTraceWith: trace.id)

        let replacedTextBlock = anyTextBlock(id: textBlock.id, text: newText, createdAt: textBlock.createdAt)
        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: [photoBlock, replacedTextBlock])])
    }

    @Test
    func saveTextBlock_failureLeavesTheSavedTextUnchanged() throws {
        let textBlock = anyTextBlock(text: "saved text")
        let trace = anyTrace(blocks: [anyPhotoBlock(), textBlock])
        try makeTraceLoader().saveTrace(trace: trace)
        let sutThatCannotSave = TraceLoader(store: try temporaryStore.makeStore(allowsSave: false))

        #expect(throws: TraceLoader.SaveError.failed) {
            try sutThatCannotSave.saveTextBlock(id: textBlock.id, createdAt: textBlock.createdAt, text: anyTextContent("unsaved text"), toTraceWith: trace.id)
        }

        #expect(try makeTraceLoader().loadTraces() == [trace])
    }

    @Test
    func removeBlock_removesAClearedTextBlockAndKeepsThePhoto() throws {
        let photoBlock = anyPhotoBlock()
        let clearedTextBlock = anyTextBlock()
        let trace = anyTrace(blocks: [photoBlock, clearedTextBlock])
        try makeTraceLoader().saveTrace(trace: trace)

        try makeSUT().removeBlock(with: clearedTextBlock.id, fromTraceWith: trace.id)

        #expect(try makeTraceLoader().loadTraces() == [anyTrace(id: trace.id, createdAt: trace.createdAt, blocks: [photoBlock])])
    }

    @Test
    func removeBlock_deletesATraceWhoseOnlyBlockIsTheClearedText() throws {
        let clearedTextBlock = anyTextBlock()
        let traceToDelete = anyTrace(blocks: [clearedTextBlock])
        let traceToKeep = anyTrace()
        try makeTraceLoader().saveTrace(trace: traceToDelete)
        try makeTraceLoader().saveTrace(trace: traceToKeep)

        try makeSUT().removeBlock(with: clearedTextBlock.id, fromTraceWith: traceToDelete.id)

        #expect(try makeTraceLoader().loadTraces() == [traceToKeep])
    }

    // MARK: - Helpers

    private func makeSUT() throws -> TraceLoader {
        TraceLoader(store: try temporaryStore.makeStore())
    }

    private func makePhotoLoader() throws -> PhotoLoader {
        PhotoLoader(store: try temporaryStore.makeStore())
    }

    private func makeTraceLoader() throws -> TraceLoader {
        TraceLoader(store: try temporaryStore.makeStore())
    }
}
