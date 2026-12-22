//
//  TextBlockOperations.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 22.12.2026..
//

import TraceCore

public final class TextBlockOperations {
    private let addText: (TextContent) throws -> Void
    private let replaceText: (TextContent) throws -> Void
    private let removeText: () throws -> Void
    private var isTextBlockSaved = false

    public init(addText: @escaping (TextContent) throws -> Void,
         replaceText: @escaping (TextContent) throws -> Void,
         removeText: @escaping () throws -> Void) {
        self.addText = addText
        self.replaceText = replaceText
        self.removeText = removeText
    }

    public func save(_ text: TextContent) throws {
        if isTextBlockSaved {
            try replaceText(text)
        } else {
            try addText(text)
            isTextBlockSaved = true
        }
    }

    public func remove() throws {
        if isTextBlockSaved {
            try removeText()
            isTextBlockSaved = false
        }
    }
}
