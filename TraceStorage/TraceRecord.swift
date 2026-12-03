//
//  TraceRecord.swift
//  TraceStorage
//

import Foundation
import SwiftData
import TraceCore

@Model
final class TraceRecord {
    var id: UUID
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \BlockRecord.trace)
    var blocks: [BlockRecord]
    
    init(id: UUID, createdAt: Date, blocks: [BlockRecord]) {
        self.id = id
        self.createdAt = createdAt
        self.blocks = blocks
    }
}

extension TraceRecord {
    
    static func blocksFrom(_ localBlocks: [LocalBlock]) -> [BlockRecord] {
        localBlocks.enumerated().map { position, localBlock -> BlockRecord in
            switch localBlock.content {
            case let .photo(data):
                return PhotoBlockRecord(id: localBlock.id, createdAt: localBlock.createdAt, position: position, data: data)
                
            case let .text(text):
                return TextBlockRecord(id: localBlock.id, createdAt: localBlock.createdAt, position: position, text: text)
            }
        }
    }
    
    var localBlocks: [LocalBlock] {
        blocks
            .sorted { $0.position < $1.position }
            .compactMap { block in
                switch block {
                case let photo as PhotoBlockRecord:
                    return LocalBlock(id: block.id, createdAt: block.createdAt, content: .photo(photo.data))
                case let text as TextBlockRecord:
                    return LocalBlock(id: block.id, createdAt: block.createdAt, content: .text(text.text))
                default:
                    return nil
                }
            }
    }
}

@Model
class BlockRecord {
    var id: UUID
    var createdAt: Date
    var position: Int
    var trace: TraceRecord?
    
    init(id: UUID, createdAt: Date, position: Int) {
        self.id = id
        self.createdAt = createdAt
        self.position = position
    }
}

@available(iOS 26, macOS 26, *)
@Model
final class PhotoBlockRecord: BlockRecord {
    @Attribute(.externalStorage) var data: Data
    
    init(id: UUID, createdAt: Date, position: Int, data: Data) {
        self.data = data
        super.init(id: id, createdAt: createdAt, position: position)
    }
}

@available(iOS 26, macOS 26, *)
@Model
final class TextBlockRecord: BlockRecord {
    var text: String
    
    init(id: UUID, createdAt: Date, position: Int, text: String) {
        self.text = text
        super.init(id: id, createdAt: createdAt, position: position)
    }
}
