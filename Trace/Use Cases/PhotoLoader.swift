//
//  PhotoLoader.swift
//  TraceCore
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation

public struct PhotoLoader {
    private let store: PhotoStore

    public enum SaveError: Error {
        case failed
    }

    public enum LoadError: Error {
        case notFound
        case failed
    }

    public init(store: PhotoStore) {
        self.store = store
    }

    public func load(blockID: UUID, version: PhotoVersion) throws(LoadError) -> Photo {
        let data: Data?
        do {
            data = try store.retrieve(blockID: blockID, version: version)
        } catch {
            throw .failed
        }
        guard let data else { throw .notFound }
        guard let photo = Photo(data: data) else { throw .failed }
        return photo
    }

    public func save(blockID: UUID, mainImage: Photo, thumbnail: Photo) throws {
        do {
            try store.insert(blockID: blockID, mainImage: mainImage.data, thumbnail: thumbnail.data)
        } catch {
            throw SaveError.failed
        }
    }
}
