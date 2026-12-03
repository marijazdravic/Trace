//
//  LocalBlock.swift
//  Trace
//
//  Created by Marija Zdravic on 02.12.2026..
//

import Foundation

public struct LocalBlock: Equatable {
    public let id: UUID
    public let createdAt: Date
    public let content: LocalBlockContent

    public init(id: UUID, createdAt: Date, content: LocalBlockContent) {
        self.id = id
        self.createdAt = createdAt
        self.content = content
    }
}

public enum LocalBlockContent: Equatable {
    case photo(Data)
    case text(String)
}
