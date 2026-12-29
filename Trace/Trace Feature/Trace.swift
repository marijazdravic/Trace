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
        guard blocks.hasUniqueIDs else { return nil }
        self.id = id
        self.createdAt = createdAt
        self.blocks = blocks
    }

    public func removalDecision(forBlockWith blockID: UUID) -> BlockRemoval? {
        guard blocks.contains(where: { $0.id == blockID }) else { return nil }
        return blocks.count == 1 ? .deleteTrace(id) : .removeBlock(blockID)
    }
}

private extension Array where Element == Block {
    var hasUniqueIDs: Bool {
        Set(map(\.id)).count == count
    }
}


