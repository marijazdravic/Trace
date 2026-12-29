//
//  Helpers.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import TraceCore

func anyDate() -> Date {
    Date(timeIntervalSince1970: 1_700_000_000)
}

func anyText() -> String {
    "an idea"
}

func anyTextWithWhitespace() -> String {
    "  first idea\nsecond idea  "
}

func firstText() -> String {
    "first idea"
}

func secondText() -> String {
    "second idea"
}

func savedText() -> String {
    "saved text"
}

func emptyText() -> String {
    ""
}

func anyTextContent(_ text: String = anyText()) -> TextContent {
    TextContent(text)!
}

func anyPhotoBlock(id: UUID = UUID(), createdAt: Date = anyDate()) -> Block {
    Block(id: id, createdAt: createdAt, content: .photo)
}

func anyTextBlock(id: UUID = UUID(), text: String = anyText(), createdAt: Date = anyDate()) -> Block {
    Block(id: id, createdAt: createdAt, content: .text(TextContent(text)!))
}

func anyLocalPhotoBlock(id: UUID = UUID(), createdAt: Date = anyDate()) -> LocalBlock {
    LocalBlock(id: id, createdAt: createdAt, content: .photo)
}

func anyLocalTextBlock(id: UUID = UUID(), text: String = anyText(), createdAt: Date = anyDate()) -> LocalBlock {
    LocalBlock(id: id, createdAt: createdAt, content: .text(text))
}

func anyTrace(id: UUID = UUID(),
              createdAt: Date = anyDate(),
              blocks: [Block] = [anyPhotoBlock()]) -> Trace {
    Trace(id: id, createdAt: createdAt, blocks: blocks)!
}

func anyTrace(matching local: LocalTrace, blocks: [Block]) -> Trace {
    anyTrace(id: local.id, createdAt: local.createdAt, blocks: blocks)
}

func unreadableBlock(_ category: TraceCore.Category, from localBlock: LocalBlock) -> Block {
    Block(id: localBlock.id, createdAt: localBlock.createdAt, content: .unreadable(category))
}

func traceWithMixedBlocks() -> Trace {
    anyTrace(blocks: [
        anyTextBlock(text: firstText(), createdAt: Date(timeIntervalSince1970: 1_700_000_003)),
        anyPhotoBlock(createdAt: Date(timeIntervalSince1970: 1_700_000_001)),
        anyTextBlock(text: secondText(), createdAt: Date(timeIntervalSince1970: 1_700_000_004)),
        anyPhotoBlock(createdAt: Date(timeIntervalSince1970: 1_700_000_002))
    ])
}

func anyLocalTrace(id: UUID = UUID(), createdAt: Date = anyDate(), blocks: [LocalBlock] = [anyLocalPhotoBlock()]) -> LocalTrace {
    LocalTrace(id: id, createdAt: createdAt, blocks: blocks)
}

func uniqueTrace() -> (trace: Trace, local: LocalTrace) {
    let id = UUID()
    let photoBlockID = UUID()
    let textBlockID = UUID()
    let trace = Trace(id: id, createdAt: anyDate(), blocks: [
        anyPhotoBlock(id: photoBlockID),
        anyTextBlock(id: textBlockID)
    ])!
    let local = LocalTrace(id: id, createdAt: anyDate(), blocks: [
        anyLocalPhotoBlock(id: photoBlockID),
        anyLocalTextBlock(id: textBlockID)
    ])
    return (trace, local)
}

func traceWithUnreadableBlock() -> Trace {
    let block = Block(id: UUID(), createdAt: anyDate(), content: .unreadable(.text))
    return anyTrace(blocks: [anyTextBlock(), block, anyPhotoBlock()])
}

func anyNSError() -> NSError {
    NSError(domain: "Test", code: 0)
}
