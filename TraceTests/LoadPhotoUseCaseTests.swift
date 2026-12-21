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
}

private final class PhotoStoreSpy: PhotoStore {
    struct Request: Equatable {
        let blockID: UUID
        let version: PhotoVersion
    }

    var data: Data?
    private(set) var requests = [Request]()

    func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data? {
        requests.append(Request(blockID: blockID, version: version))
        return data
    }

    func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
        Issue.record("Unexpected insertion")
    }
}
