//
//  Block.swift
//  TraceCore
//
//  Created by Marija Zdravic on 02.12.2026..
//

import Foundation

public struct Block: Equatable {
    public let id: UUID
    public let createdAt: Date
    public let content: BlockContent
    
    public init(id: UUID, createdAt: Date, content: BlockContent) {
        self.id = id
        self.createdAt = createdAt
        self.content = content
    }
}
