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
}
