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

    @Test
    func text_isAddedReplacedAndRemovedAsOneTextBlockOfTheSameTrace() throws {
        let store = TraceScreenStoreSpy()
        let sut = makeSUT(store: store)
        try sut.callOnAppear()
        guard case let .insertTrace(traceID, _, _) = store.messages.first else {
            Issue.record("Expected a Trace insert first, got \(store.messages)")
            return
        }

        try sut.textEditor().setInput("first")
        try sut.callOnDisappear()
        try sut.textEditor().setInput("second")
        try sut.callOnDisappear()
        try sut.textEditor().setInput("")

        let textMessages = Array(store.messages.dropFirst(2))
        guard case let .insertBlock(textBlock, _) = textMessages.first else {
            Issue.record("Expected a text block insert, got \(textMessages)")
            return
        }
        #expect(textMessages == [
            .insertBlock(.init(id: textBlock.id, createdAt: textBlock.createdAt, text: "first"), traceID: traceID),
            .updateText("second", blockID: textBlock.id),
            .retrieveTrace(containingBlockID: textBlock.id),
            .deleteBlock(textBlock.id)
        ])
    }

    @Test
    func preparationAndPhotoSave_runInTheBackgroundAfterTheScreenAppears() throws {
        let store = TraceScreenStoreSpy()
        let backgroundWork = PendingBackgroundWork()
        let sut = makeSUT(store: store, backgroundWork: backgroundWork)

        try sut.callOnAppear()
        #expect(store.messages.isEmpty)

        backgroundWork.runPendingWork()
        #expect(store.messages.map(\.isTraceInsert) == [true])

        backgroundWork.runPendingWork()
        #expect(store.messages.count == 2)
    }

    @Test
    func addPhoto_appendsANewPhotoBlockToTheSameTraceAndSavesItsPhoto() throws {
        let store = TraceScreenStoreSpy()
        let screen = makeScreen(store: store)
        try TraceView(model: screen.viewModel).callOnAppear()
        guard case let .insertTrace(traceID, _, firstBlocks) = store.messages.first else {
            Issue.record("Expected a Trace insert first, got \(store.messages)")
            return
        }

        screen.addPhoto(anyImage())

        let addedMessages = Array(store.messages.dropFirst(2))
        guard case let .insertBlock(addedBlock, _) = addedMessages.first else {
            Issue.record("Expected a photo block insert, got \(addedMessages)")
            return
        }
        #expect(addedMessages == [
            .insertBlock(.init(id: addedBlock.id, createdAt: addedBlock.createdAt, text: nil), traceID: traceID),
            .insertPhoto(blockID: addedBlock.id, hasMainImage: true, hasThumbnail: true)
        ])
        #expect(addedBlock.id != firstBlocks[0].id)
    }

    // MARK: - Helpers

    private func makeSUT(
        store: TraceScreenStoreSpy,
        backgroundWork: BackgroundWork = ImmediateBackgroundWork()
    ) -> TraceView<PreparedPhoto> {
        TraceView(model: makeScreen(store: store, backgroundWork: backgroundWork).viewModel)
    }

    private func makeScreen(
        store: TraceScreenStoreSpy,
        backgroundWork: BackgroundWork = ImmediateBackgroundWork()
    ) -> TraceScreen {
        TraceViewComposer.composeTraceScreen(
            capturedImage: anyImage(),
            store: store,
            backgroundWork: backgroundWork,
            schedule: { _, _ in {} },
            currentTime: { ContinuousClock.now },
            onAddPhoto: {},
            onClose: {}
        )
    }

    private func anyImage() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 4, height: 3), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 3))
        }
    }

    private struct ImmediateBackgroundWork: BackgroundWork {
        func run<Value: Sendable>(
            _ work: @escaping @Sendable () throws -> Value,
            completion: @escaping @MainActor (Result<Value, Error>) -> Void
        ) {
            completion(Result(catching: work))
        }
    }

    private final class PendingBackgroundWork: BackgroundWork {
        private var pendingWork = [() -> Void]()

        func run<Value: Sendable>(
            _ work: @escaping @Sendable () throws -> Value,
            completion: @escaping @MainActor (Result<Value, Error>) -> Void
        ) {
            pendingWork.append { completion(Result(catching: work)) }
        }

        func runPendingWork() {
            let work = pendingWork
            pendingWork.removeAll()
            work.forEach { $0() }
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
            case insertBlock(BlockSnapshot, traceID: UUID)
            case updateText(String, blockID: UUID)
            case deleteBlock(UUID)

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
                return Self.traces(from: messages).first { $0.blocks.contains { $0.id == blockID } }
            }
        }

        func delete(blockWith id: UUID) throws {
            recorded.withLock { $0.append(.deleteBlock(id)) }
        }

        func insert(_ block: LocalBlock, intoTraceWith traceID: UUID) throws {
            let message = Message.insertBlock(Self.snapshot(of: block), traceID: traceID)
            recorded.withLock { $0.append(message) }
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
                default:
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
}

private extension TraceView {
    func callOnAppear() throws {
        try inspect().vStack().callOnAppear()
    }

    func callOnDisappear() throws {
        try inspect().vStack().callOnDisappear()
    }

    func tapLeaveWithoutSaving() throws {
        try inspect().vStack().confirmationDialog().actions().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.leaveWithoutSavingButton
        }).tap()
    }
}
