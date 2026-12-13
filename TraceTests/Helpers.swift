//
//  Helpers.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import TraceCore

func anyData() -> Data {
    Data("any".utf8)
}

func anyDate() -> Date {
    Date(timeIntervalSince1970: 1_700_000_000)
}

func anyText() -> String {
    "an idea"
}

func anyTextWithWhitespace() -> String {
    " first idea\nsecond idea "
}

func anyTextContent(_ text: String = anyText()) -> TextContent {
    TextContent(text)!
}

func anyPhotoBlock(id: UUID = UUID(), data: Data = anyData(), createdAt: Date = anyDate()) -> Block {
    Block(id: id, createdAt: createdAt, content: .photo(Photo(data: data)!))
}

func anyTextBlock(id: UUID = UUID(), text: String = "an idea", createdAt: Date = anyDate()) -> Block {
    Block(id: id, createdAt: createdAt, content: .text(TextContent(text)!))
}

func anyLocalPhotoBlock(id: UUID = UUID(), data: Data = anyData(), createdAt: Date = anyDate()) -> LocalBlock {
    LocalBlock(id: id, createdAt: createdAt, content: .photo(data))
}

func anyInvalidLocalPhotoBlock(id: UUID = UUID(), data: Data = Data(), createdAt: Date = anyDate()) -> LocalBlock {
    LocalBlock(id: id, createdAt: createdAt, content: .photo(data))
}

func anyLocalTextBlock(id: UUID = UUID(), text: String = "an idea", createdAt: Date = anyDate()) -> LocalBlock {
    LocalBlock(id: id, createdAt: createdAt, content: .text(text))
}

func anyTrace(id: UUID = UUID(),
              createdAt: Date = anyDate(),
              blocks: [Block] = [anyPhotoBlock(data: anyData())]) -> Trace {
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
        anyTextBlock(text: "first idea", createdAt: Date(timeIntervalSince1970: 1_700_000_003)),
        anyPhotoBlock(data: Data([0x01]), createdAt: Date(timeIntervalSince1970: 1_700_000_001)),
        anyTextBlock(text: "second idea", createdAt: Date(timeIntervalSince1970: 1_700_000_004)),
        anyPhotoBlock(data: Data([0x02]), createdAt: Date(timeIntervalSince1970: 1_700_000_002))
    ])
}

func anyLocalTrace(id: UUID = UUID(), createdAt: Date = anyDate(), blocks: [LocalBlock] = [anyLocalPhotoBlock(data: anyData())]) -> LocalTrace {
    LocalTrace(id: id, createdAt: createdAt, blocks: blocks)
}

func uniqueTrace() -> (trace: Trace, local: LocalTrace) {
    let id = UUID()
    let photoBlockID = UUID()
    let textBlockID = UUID()
    let data = anyData()
    let trace = Trace(id: id, createdAt: anyDate(), blocks: [
        anyPhotoBlock(id: photoBlockID, data: data),
        anyTextBlock(id: textBlockID)
    ])!
    let local = LocalTrace(id: id, createdAt: anyDate(), blocks: [
        anyLocalPhotoBlock(id: photoBlockID, data: data),
        anyLocalTextBlock(id: textBlockID)
    ])
    return (trace, local)
}

func traceWithUnreadableBlock() -> Trace {
    let block = Block(id: UUID(), createdAt: anyDate(), content: .unreadable(.photo))
    return anyTrace(blocks: [anyTextBlock(), block, anyPhotoBlock()])
}

func anyNSError() -> NSError {
    NSError(domain: "Test", code: 0)
}
