//
//  BlockContent.swift
//  TraceCore
//
//  Created by Marija Zdravic on 02.12.2026..
//

import Foundation

public enum BlockContent: Equatable {
    case photo(Photo)
    case text(TextContent)
    case unreadable(Category)
}


public struct TextContent: Equatable {
    public let text: String

    public init?(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        self.text = text
    }
}

public enum Category: Equatable {
    case photo
    case text
}
