//
//  LocalTrace.swift
//  Trace
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Foundation

public struct LocalTrace: Equatable {
    public let id: UUID
    public let photo: Data

    public init(id: UUID, photo: Data) {
        self.id = id
        self.photo = photo
    }
}
