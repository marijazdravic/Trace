//
//  TraceMapping.swift
//  Trace
//
//  Created by Marija Zdravic on 04.12.2026..
//

import Foundation

extension Trace {
    func toLocal() -> LocalTrace? {
        let localBlocks = blocks.compactMap { $0.toLocal() }
        guard localBlocks.count == blocks.count else { return nil }
        return LocalTrace(id: id, createdAt: createdAt, blocks: localBlocks)
    }
}

extension Block {
    fileprivate func toLocal() -> LocalBlock? {
        guard let localContent = content.toLocal() else { return nil }
        return LocalBlock(id: id, createdAt: createdAt, content: localContent)
    }
}

extension BlockContent {
    fileprivate func toLocal() -> LocalBlockContent? {
        switch self {
        case let .photo(photo): return .photo(photo.data)
        case let .text(textContent): return .text(textContent.text)
        case .unreadable: return nil
        }
    }
}

extension Array where Element == LocalTrace {
    func toModels() -> [Trace] {
        compactMap { $0.toModel() }
    }
}

extension LocalTrace {
    fileprivate func toModel() -> Trace? {
        let models = blocks.map { $0.toModel() }
        return Trace(id: id, createdAt: createdAt, blocks: models)
    }
}

extension LocalBlock {
    fileprivate func toModel() -> Block {
        let blockContent = content.toModel()
        return Block(id: id, createdAt: createdAt, content: blockContent)
    }
}

extension LocalBlockContent {
    fileprivate func toModel() -> BlockContent {
        switch self {
        case let .photo(data):
            return Photo(data: data).map(BlockContent.photo) ?? .unreadable(.photo)
        case let .text(text):
            return TextContent(text).map(BlockContent.text) ?? .unreadable(.text)
        }
    }
}
