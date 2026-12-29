//
//  TraceScreenStoreSpy.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Synchronization
import Testing
import TraceCore

nonisolated final class TraceScreenStoreSpy: TraceStore, PhotoStore, Sendable {
    struct BlockSnapshot: Equatable, Sendable {
        let id: UUID
        let createdAt: Date
        let text: String?
    }

    enum Message: Equatable, Sendable {
        case insertTrace(id: UUID, createdAt: Date, blocks: [BlockSnapshot])
        case insertPhoto(blockID: UUID, hasMainImage: Bool, hasThumbnail: Bool)
        case deleteTrace(UUID)
        case insertBlock(BlockSnapshot, traceID: UUID)
        case updateText(String, blockID: UUID)
        case deleteBlock(UUID)

        var isTraceInsert: Bool {
            guard case .insertTrace = self else { return false }
            return true
        }

        var insertedTrace: (id: UUID, blocks: [BlockSnapshot])? {
            guard case let .insertTrace(id, _, blocks) = self else { return nil }
            return (id, blocks)
        }

        var insertedBlock: (block: BlockSnapshot, traceID: UUID)? {
            guard case let .insertBlock(block, traceID) = self else { return nil }
            return (block, traceID)
        }
    }

    private let recorded = Mutex<[Message]>([])
    private let succeeded = Mutex<[Message]>([])
    private let traceInsertFailures = Mutex<[Result<Void, Error>]>([])
    private let photoInsertFailures = Mutex<[Result<Void, Error>]>([])

    var photoInsertResults: [Result<Void, Error>] {
        get { photoInsertFailures.withLock { $0 } }
        set { photoInsertFailures.withLock { $0 = newValue } }
    }

    var traceInsertResults: [Result<Void, Error>] {
        get { traceInsertFailures.withLock { $0 } }
        set { traceInsertFailures.withLock { $0 = newValue } }
    }

    var messages: [Message] {
        recorded.withLock { $0 }
    }

    func firstInsertedTrace(
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws -> (id: UUID, blocks: [BlockSnapshot]) {
        try #require(
            messages.first?.insertedTrace,
            "Expected a Trace insert first, got \(messages)",
            sourceLocation: sourceLocation
        )
    }

    func insertedBlock(
        at index: Int,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws -> (block: BlockSnapshot, traceID: UUID) {
        try #require(
            messages.dropFirst(index).first?.insertedBlock,
            "Expected a block insert at index \(index), got \(messages)",
            sourceLocation: sourceLocation
        )
    }

    func insert(_ trace: LocalTrace) throws {
        let message = Message.insertTrace(id: trace.id, createdAt: trace.createdAt, blocks: trace.blocks.map(Self.snapshot))
        recorded.withLock { $0.append(message) }
        try traceInsertFailures.withLock { results in
            guard !results.isEmpty else { return }
            try results.removeFirst().get()
        }
        succeeded.withLock { $0.append(message) }
    }

    func retrieve(traceWith id: UUID) throws -> LocalTrace? {
        Self.traces(from: succeeded.withLock { $0 }).first { $0.id == id }
    }

    func retrieve() throws -> [LocalTrace] {
        []
    }

    func delete(traceWith id: UUID) throws {
        recorded.withLock { $0.append(.deleteTrace(id)) }
        succeeded.withLock { $0.append(.deleteTrace(id)) }
    }

    func delete(blockWith id: UUID) throws {
        recorded.withLock { $0.append(.deleteBlock(id)) }
        succeeded.withLock { $0.append(.deleteBlock(id)) }
    }

    func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
        let message = Message.insertBlock(Self.snapshot(of: block), traceID: traceID)
        recorded.withLock { $0.append(message) }
        succeeded.withLock { $0.append(message) }
    }

    func updateText(_ text: String, ofBlockWith blockID: UUID) throws {
        recorded.withLock { $0.append(.updateText(text, blockID: blockID)) }
    }

    func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
        let message = Message.insertPhoto(blockID: blockID, hasMainImage: !mainImage.isEmpty, hasThumbnail: !thumbnail.isEmpty)
        recorded.withLock { $0.append(message) }
        try photoInsertFailures.withLock { results in
            guard !results.isEmpty else { return }
            try results.removeFirst().get()
        }
    }

    func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data? {
        nil
    }

    private static func traces(from messages: [Message]) -> [LocalTrace] {
        messages.reduce(into: [LocalTrace]()) { traces, message in
            switch message {
            case let .insertTrace(id, createdAt, blocks):
                traces.append(LocalTrace(id: id, createdAt: createdAt, blocks: blocks.map(localBlock)))
            case let .insertBlock(block, traceID):
                guard let index = traces.firstIndex(where: { $0.id == traceID }) else { return }
                let trace = traces[index]
                traces[index] = LocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: trace.blocks + [localBlock(from: block)])
            case let .deleteTrace(id):
                traces.removeAll { $0.id == id }
            case let .deleteBlock(id):
                traces = traces.map { trace in
                    LocalTrace(id: trace.id, createdAt: trace.createdAt, blocks: trace.blocks.filter { $0.id != id })
                }
            case .insertPhoto, .updateText:
                return
            }
        }
    }

    private static func localBlock(from snapshot: BlockSnapshot) -> LocalBlock {
        LocalBlock(id: snapshot.id, createdAt: snapshot.createdAt, content: snapshot.text.map(LocalBlockContent.text) ?? .photo)
    }

    private static func snapshot(of block: LocalBlock) -> BlockSnapshot {
        switch block.content {
        case .photo:
            BlockSnapshot(id: block.id, createdAt: block.createdAt, text: nil)
        case let .text(text):
            BlockSnapshot(id: block.id, createdAt: block.createdAt, text: text)
        }
    }
}
