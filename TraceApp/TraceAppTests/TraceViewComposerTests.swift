//
//  TraceViewComposerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Synchronization
import Testing
import TraceCore
import TraceiOS
import UIKit
import ViewInspector
@testable import TraceApp

struct TraceViewComposerTests {

    @Test
    func appear_savesNewTraceWithOnePhotoBlockThenItsPreparedPhoto() throws {
        let store = TraceScreenStoreSpy()
        let sut = makeSUT(store: store)

        try sut.callOnAppear()

        let messages = store.messages
        try #require(messages.count == 2)
        guard case let .insertTrace(_, createdAt, blocks) = messages[0],
              case let .insertPhoto(photoBlockID, hasMainImage, hasThumbnail) = messages[1] else {
            Issue.record("Unexpected messages \(messages)")
            return
        }
        #expect(blocks == [.init(id: photoBlockID, createdAt: createdAt, text: nil)])
        #expect(hasMainImage && hasThumbnail)
    }

    @Test
    func tryAgainAfterFailedTraceSave_savesTheSameTrace() throws {
        let store = TraceScreenStoreSpy()
        store.traceInsertResults = [.failure(anyNSError())]
        let sut = makeSUT(store: store)
        try sut.callOnAppear()

        try sut.tapButton(withId: AccessibilityID.retryButton)

        let traceInserts = store.messages.filter(\.isTraceInsert)
        try #require(traceInserts.count == 2)
        #expect(traceInserts[0] == traceInserts[1])
    }

    @Test
    func leaveWithoutSavingAfterFailedPhotoSave_removesThePhotoBlockWithItsTrace() throws {
        let store = TraceScreenStoreSpy()
        store.photoInsertResults = [.failure(anyNSError())]
        let sut = makeSUT(store: store)
        try sut.callOnAppear()
        guard case let .insertTrace(traceID, _, blocks) = store.messages.first else {
            Issue.record("Expected a Trace insert first, got \(store.messages)")
            return
        }

        try sut.tapButton(withId: AccessibilityID.leaveButton)
        try sut.tapLeaveWithoutSaving()

        #expect(store.messages.suffix(2) == [.retrieveTrace(containingBlockID: blocks[0].id), .deleteTrace(traceID)])
    }

    // MARK: - Helpers

    private func makeSUT(store: TraceScreenStoreSpy) -> TraceView<PreparedPhoto> {
        let viewModel = TraceViewComposer.composeTraceViewModel(
            capturedImage: anyImage(),
            store: store,
            schedule: { _, _ in {} },
            currentTime: { ContinuousClock.now },
            onAddPhoto: {},
            onClose: {}
        )
        return TraceView(model: viewModel)
    }

    private func anyImage() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 4, height: 3), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 3))
        }
    }

    private nonisolated final class TraceScreenStoreSpy: TraceStore, BlockStore, PhotoStore, Sendable {
        struct BlockSnapshot: Equatable, Sendable {
            let id: UUID
            let createdAt: Date
            let text: String?
        }

        enum Message: Equatable, Sendable {
            case insertTrace(id: UUID, createdAt: Date, blocks: [BlockSnapshot])
            case insertPhoto(blockID: UUID, hasMainImage: Bool, hasThumbnail: Bool)
            case retrieveTrace(containingBlockID: UUID)
            case deleteTrace(UUID)

            var isTraceInsert: Bool {
                guard case .insertTrace = self else { return false }
                return true
            }
        }

        private let recorded = Mutex<[Message]>([])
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

        func insert(_ trace: LocalTrace) throws {
            let message = Message.insertTrace(id: trace.id, createdAt: trace.createdAt, blocks: trace.blocks.map(Self.snapshot))
            recorded.withLock { $0.append(message) }
            try traceInsertFailures.withLock { results in
                guard !results.isEmpty else { return }
                try results.removeFirst().get()
            }
        }

        func retrieve() throws -> [LocalTrace] {
            []
        }

        func delete(traceWith id: UUID) throws {
            recorded.withLock { $0.append(.deleteTrace(id)) }
        }

        func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace? {
            recorded.withLock { messages in
                messages.append(.retrieveTrace(containingBlockID: blockID))
                return messages.lazy.compactMap(Self.trace).first { $0.blocks.contains { $0.id == blockID } }
            }
        }

        func delete(blockWith id: UUID) throws {}

        func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {}

        func updateText(_ text: String, ofBlockWith blockID: UUID) throws {}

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

        private static func trace(from message: Message) -> LocalTrace? {
            guard case let .insertTrace(id, createdAt, blocks) = message else { return nil }
            return LocalTrace(id: id, createdAt: createdAt, blocks: blocks.map { snapshot in
                LocalBlock(id: snapshot.id, createdAt: snapshot.createdAt, content: snapshot.text.map(LocalBlockContent.text) ?? .photo)
            })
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
}

private extension TraceView {
    func callOnAppear() throws {
        try inspect().vStack().callOnAppear()
    }

    func tapLeaveWithoutSaving() throws {
        try inspect().vStack().confirmationDialog().actions().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.leaveWithoutSavingButton
        }).tap()
    }
}
