//
//  LoadPhotoUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation
import Testing
import TraceCore

struct LoadPhotoUseCaseTests {
    @Test
    func load_deliversRequestedVersionForBlockID() throws {
        for version in [PhotoVersion.mainImage, .thumbnail] {
            let blockID = UUID()
            let photo = try #require(Photo(data: Data([1, 2])))
            let store = PhotoStoreSpy()
            store.data = photo.data
            let sut = PhotoLoader(store: store)

            let loaded = try sut.load(blockID: blockID, version: version)

            #expect(loaded == photo)
            #expect(store.requests == [.init(blockID: blockID, version: version)])
        }
    }

    @Test
    func load_deliversNotFoundWhenTheVersionIsMissing() {
        let sut = PhotoLoader(store: PhotoStoreSpy())

        #expect(throws: PhotoLoader.LoadError.notFound) {
            try sut.load(blockID: UUID(), version: .thumbnail)
        }
    }

    @Test
    func load_failsOnAnyStoreError() {
        for error in [PhotoStoreError.photoBlockNotFound, anyNSError()] as [any Error] {
            let store = PhotoStoreSpy()
            store.error = error
            let sut = PhotoLoader(store: store)

            #expect(throws: PhotoLoader.LoadError.failed) {
                try sut.load(blockID: UUID(), version: .mainImage)
            }
        }
    }

    @Test
    func load_failsOnEmptySavedData() {
        let store = PhotoStoreSpy()
        store.data = Data()
        let sut = PhotoLoader(store: store)

        #expect(throws: PhotoLoader.LoadError.failed) {
            try sut.load(blockID: UUID(), version: .mainImage)
        }
    }
}

private final class PhotoStoreSpy: PhotoStore {
    struct Request: Equatable {
        let blockID: UUID
        let version: PhotoVersion
    }

    var data: Data?
    var error: Error?
    private(set) var requests = [Request]()

    func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data? {
        requests.append(Request(blockID: blockID, version: version))
        if let error { throw error }
        return data
    }

    func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
        Issue.record("Unexpected insertion")
    }
}
