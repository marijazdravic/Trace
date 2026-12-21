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
        let store = PhotoStoreSpy()
        let sut = PhotoLoader(store: store)

        sut.save(blockID: blockID, mainImage: mainImage, thumbnail: thumbnail)

        #expect(store.receivedMessages == [
            .insert(blockID: blockID, mainImage: mainImage, thumbnail: thumbnail)
        ])
    }
}

private final class PhotoStoreSpy: PhotoStore {
    enum Message: Equatable {
        case insert(blockID: UUID, mainImage: Photo, thumbnail: Photo)
    }

    private(set) var receivedMessages = [Message]()

    func insert(blockID: UUID, mainImage: Photo, thumbnail: Photo) {
        receivedMessages.append(.insert(blockID: blockID, mainImage: mainImage, thumbnail: thumbnail))
    }
}
