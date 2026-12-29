//
//  PreparedPhoto.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

import TraceCore

public nonisolated struct PreparedPhoto: Equatable, Sendable {
    public let mainImage: Photo
    public let thumbnail: Photo

    public init(mainImage: Photo, thumbnail: Photo) {
        self.mainImage = mainImage
        self.thumbnail = thumbnail
    }
}
