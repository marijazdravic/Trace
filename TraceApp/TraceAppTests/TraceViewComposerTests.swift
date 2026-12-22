//
//  TraceViewComposerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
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
    func preparationTraceSaveAndPhotoSave_runInTheBackgroundAfterTheScreenAppears() throws {
        let store = TraceScreenStoreSpy()
        let backgroundWork = PendingBackgroundWork()
        let sut = makeSUT(store: store, backgroundWork: backgroundWork)

        try sut.callOnAppear()
        #expect(store.messages.isEmpty)

        backgroundWork.runPendingWork()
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
        let fixedInstant = ContinuousClock.now
        return TraceViewComposer.composeTraceScreen(
            capturedImage: anyImage(),
            store: store,
            backgroundWork: backgroundWork,
            schedule: { _, _ in {} },
            currentTime: { fixedInstant },
            onAddPhoto: {},
            onClose: {}
        )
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
