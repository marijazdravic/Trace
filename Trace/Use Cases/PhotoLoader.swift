//
//  PhotoLoader.swift
//  TraceCore
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation

public struct PhotoLoader {
    private let store: PhotoStore

    public init(store: PhotoStore) {
        self.store = store
    }

    public func save(blockID: UUID, mainImage: Photo, thumbnail: Photo) {
        store.insert(blockID: blockID, mainImage: mainImage, thumbnail: thumbnail)
    }
}
