//
//  Trace.swift
//  Trace
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Foundation

public struct Trace: Equatable {
    public let id: UUID
    public let createdAt: Date
    public let blocks: [Block]

    public init?(id: UUID, createdAt: Date, blocks: [Block]) {
        guard !blocks.isEmpty else { return nil }
        guard blocks.hasNonUniqueIDs else { return nil }
        self.id = id
        self.createdAt = createdAt
        self.blocks = blocks
    }
}

private extension Array where Element == Block {
    var hasNonUniqueIDs: Bool {
        Set(map(\.id)).count == count
    }
}


