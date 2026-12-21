//
//  PhotoStorageIntegrationTests.swift
//  TraceStorageIntegrationTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation
import SwiftData
import Testing
import TraceCore
@testable import TraceStorage

final class PhotoStorageIntegrationTests {
    @Test
    func insert_persistsBothVersionsForExistingPhotoBlockAfterReopening() throws {
        let temporaryStore = try TemporaryStore()
        let block = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        let trace = LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [block])
        let mainImage = Data([1, 2])
        let thumbnail = Data([3])

        do {
            let store = try temporaryStore.makeStore()
            try store.insert(trace)
            let sut: any PhotoStore = store
            try sut.insert(blockID: block.id, mainImage: mainImage, thumbnail: thumbnail)
        }

        let reopenedStore = try temporaryStore.makeStore()
        let context = reopenedStore.makeContext()
        let records = try context.fetch(FetchDescriptor<PhotoBlockRecord>())
        let record = try #require(records.first)
        #expect(record.id == block.id)
        #expect(record.mainImage == mainImage)
        #expect(record.thumbnail == thumbnail)
    }

    @Test(arguments: [false, true])
    func insert_rejectsIDWithoutPhotoBlock(hasTextBlock: Bool) throws {
        let temporaryStore = try TemporaryStore()
        let sut = try temporaryStore.makeStore()
        let blockID = UUID()
        if hasTextBlock {
            let block = LocalBlock(id: blockID, createdAt: anyDate(), content: .text("text"))
            try sut.insert(LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [block]))
        }

        #expect(throws: (any Error).self) {
            try sut.insert(blockID: blockID, mainImage: Data([1, 2]), thumbnail: Data([3]))
        }
    }

    @Test
    func retrieve_deliversOnlyTheRequestedVersionOfTheRequestedBlock() throws {
        let temporaryStore = try TemporaryStore()
        let store = try temporaryStore.makeStore()
        let firstBlock = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        let secondBlock = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        try store.insert(LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [firstBlock, secondBlock]))
        let sut: any PhotoStore = store
        try sut.insert(blockID: firstBlock.id, mainImage: Data([1, 2]), thumbnail: Data([3]))
        try sut.insert(blockID: secondBlock.id, mainImage: Data([4, 5]), thumbnail: Data([6]))

        #expect(try sut.retrieve(blockID: secondBlock.id, version: .mainImage) == Data([4, 5]))
        #expect(try sut.retrieve(blockID: secondBlock.id, version: .thumbnail) == Data([6]))
        #expect(try sut.retrieve(blockID: firstBlock.id, version: .mainImage) == Data([1, 2]))
        #expect(try sut.retrieve(blockID: firstBlock.id, version: .thumbnail) == Data([3]))
    }

    @Test
    func retrieve_distinguishesUnsavedPhotoFromUnknownBlock() throws {
        let temporaryStore = try TemporaryStore()
        let sut = try temporaryStore.makeStore()
        let block = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        try sut.insert(LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [block]))

        #expect(try sut.retrieve(blockID: block.id, version: .mainImage) == nil)
        #expect(try sut.retrieve(blockID: block.id, version: .thumbnail) == nil)
        #expect(throws: PhotoStoreError.photoBlockNotFound) {
            try sut.retrieve(blockID: UUID(), version: .mainImage)
        }
    }

    @Test
    func insert_preservesBothVersionsOnSaveFailureAndAllowsRetry() throws {
        let temporaryStore = try TemporaryStore()
        let block = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        let writer = try temporaryStore.makeStore()
        try writer.insert(LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [block]))
        try writer.insert(blockID: block.id, mainImage: Data([1, 2]), thumbnail: Data([3]))

        let readOnlyStore = try temporaryStore.makeStore(allowsSave: false)
        #expect(throws: (any Error).self) {
            try readOnlyStore.insert(blockID: block.id, mainImage: Data([4, 5]), thumbnail: Data([6]))
        }
        let reopenedStore = try temporaryStore.makeStore()
        #expect(try reopenedStore.retrieve(blockID: block.id, version: .mainImage) == Data([1, 2]))
        #expect(try reopenedStore.retrieve(blockID: block.id, version: .thumbnail) == Data([3]))

        try reopenedStore.insert(blockID: block.id, mainImage: Data([4, 5]), thumbnail: Data([6]))

        let retriedStore = try temporaryStore.makeStore()
        #expect(try retriedStore.retrieve(blockID: block.id, version: .mainImage) == Data([4, 5]))
        #expect(try retriedStore.retrieve(blockID: block.id, version: .thumbnail) == Data([6]))
    }

    @Test
    func delete_removesTheSavedPhotoWithItsTrace() throws {
        let temporaryStore = try TemporaryStore()
        let store = try temporaryStore.makeStore()
        let block = LocalBlock(id: UUID(), createdAt: anyDate(), content: .photo)
        let trace = LocalTrace(id: UUID(), createdAt: anyDate(), blocks: [block])
        try store.insert(trace)
        try store.insert(blockID: block.id, mainImage: Data([1, 2]), thumbnail: Data([3]))

        try store.delete(traceWith: trace.id)

        let reopenedStore = try temporaryStore.makeStore()
        let context = reopenedStore.makeContext()
        #expect(try context.fetchCount(FetchDescriptor<PhotoBlockRecord>()) == 0)
    }
}
