//
//  PhotoStore.swift
//  TraceCore
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation

public protocol PhotoStore {
    func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws
    func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data?
}

public enum PhotoStoreError: Error {
    case photoBlockNotFound
}

public enum PhotoVersion {
    case mainImage
    case thumbnail
}
