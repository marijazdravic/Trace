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

            var isTraceInsert: Bool {
                guard case .insertTrace = self else { return false }
                return true
            }
        }

        private let recorded = Mutex<[Message]>([])
        private let traceInsertFailures = Mutex<[Result<Void, Error>]>([])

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

        func delete(traceWith id: UUID) throws {}

        func retrieveTrace(containingBlockWith blockID: UUID) throws -> LocalTrace? {
            nil
        }

        func delete(blockWith id: UUID) throws {}

        func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {}

        func updateText(_ text: String, ofBlockWith blockID: UUID) throws {}

        func insert(blockID: UUID, mainImage: Data, thumbnail: Data) throws {
            let message = Message.insertPhoto(blockID: blockID, hasMainImage: !mainImage.isEmpty, hasThumbnail: !thumbnail.isEmpty)
            recorded.withLock { $0.append(message) }
        }

        func retrieve(blockID: UUID, version: PhotoVersion) throws -> Data? {
            nil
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
}
