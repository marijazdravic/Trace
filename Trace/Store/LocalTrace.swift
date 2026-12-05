//
//  LocalTrace.swift
//  Trace
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Foundation

public struct LocalTrace: Equatable {
    public let id: UUID
    public let createdAt: Date
    public let blocks: [LocalBlock]

    public init(id: UUID, createdAt: Date, blocks: [LocalBlock]) {
        self.id = id
        self.createdAt = createdAt
        self.blocks = blocks
    }
}
