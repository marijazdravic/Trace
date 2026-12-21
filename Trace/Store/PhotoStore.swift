//
//  PhotoStore.swift
//  TraceCore
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation

public protocol PhotoStore {
    func insert(blockID: UUID, mainImage: Photo, thumbnail: Photo) throws
}
