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
    convenience init(_ trace: LocalTrace) {
        self.init(
            id: trace.id,
            createdAt: trace.createdAt,
            blocks: Self.makeBlocksFrom(trace.blocks)
        )
    }
}

extension TraceRecord {
    private static func makeBlocksFrom(_ blocks: [LocalBlock]) -> [BlockRecord] {
        blocks.enumerated().map { position, block in
            block.toRecord(at: position)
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

private extension LocalBlock {
    func toRecord(at position: Int) -> BlockRecord {
        switch content {
        case let .photo(data):
            return PhotoBlockRecord(id: id, createdAt: createdAt, position: position, data: data)
        case let .text(text):
            return TextBlockRecord(id: id, createdAt: createdAt, position: position, text: text)
        }
    }
}
