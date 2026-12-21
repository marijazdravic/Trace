//
//  SavePhotoUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import TraceCore
import Testing
import Foundation

struct SavePhotoUseCaseTests {
    @Test
    func savePhoto_requestsInsertionWithBlockIDMainImageAndThumbnail() throws {
        let blockID = UUID()
        let mainImage = try #require(Photo(data: Data([1])))
        let thumbnail = try #require(Photo(data: Data([2])))
        let (sut, store) = makeSUT()

        try sut.save(blockID: blockID, mainImage: mainImage, thumbnail: thumbnail)

        #expect(store.receivedMessages == [
            .insert(blockID: blockID, mainImage: mainImage.data, thumbnail: thumbnail.data)
        ])
    }

    @Test
    func savePhoto_failsOnStoreInsertionError() throws {
        let mainImage = try #require(Photo(data: Data([1])))
        let thumbnail = try #require(Photo(data: Data([2])))
        let (sut, store) = makeSUT()
        store.completeInsertion(with: anyNSError())

        #expect(throws: PhotoLoader.SaveError.failed) {
            try sut.save(blockID: UUID(), mainImage: mainImage, thumbnail: thumbnail)
        }
    }

    // - MARK: - Helpers

    private func makeSUT() -> (sut: PhotoLoader, store: PhotoStoreSpy) {
        let store = PhotoStoreSpy()
        let sut = PhotoLoader(store: store)
        return (sut, store)
    }
}

private final class PhotoStoreSpy: PhotoStore {
    enum Message: Equatable {
        case insert(blockID: UUID, mainImage: Data, thumbnail: Data)
    }

    private var insertionError: Error?

    private(set) var receivedMessages = [Message]()

    func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
        receivedMessages.append(.insert(blockID: blockID, mainImage: mainImage, thumbnail: thumbnail))
        if let insertionError {
            throw insertionError
        }
    }

    func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data? {
        nil
    }

    func completeInsertion(with error: Error) {
        insertionError = error
    }
}
