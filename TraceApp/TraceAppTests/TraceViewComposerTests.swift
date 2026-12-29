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
    private let firstText = "first"
    private let secondText = "second"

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
    func tryAgainButtonAction_savesTheSameTraceAfterItsFirstSaveFails() throws {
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
    func discardPhotoButtonAction_removesThePhotoAndItsTraceWhenSavingThePhotoFails() throws {
        let store = TraceScreenStoreSpy()
        store.photoInsertResults = [.failure(anyNSError())]
        let sut = makeSUT(store: store)
        try sut.callOnAppear()
        guard case let .insertTrace(traceID, _, _) = store.messages.first else {
            Issue.record("Expected a Trace insert first, got \(store.messages)")
            return
        }

        try sut.tapButton(withId: AccessibilityID.discardButton)
        try sut.tapConfirmDiscard()

        #expect(store.messages.last == .deleteTrace(traceID))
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

        try sut.textEditor().setInput(firstText)
        try sut.callOnDisappear()
        try sut.textEditor().setInput(secondText)
        try sut.callOnDisappear()
        try sut.textEditor().setInput(emptyText())

        let textMessages = Array(store.messages.dropFirst(2))
        guard case let .insertBlock(textBlock, _) = textMessages.first else {
            Issue.record("Expected a text block insert, got \(textMessages)")
            return
        }
        #expect(textMessages == [
            .insertBlock(.init(id: textBlock.id, createdAt: textBlock.createdAt, text: firstText), traceID: traceID),
            .updateText(secondText, blockID: textBlock.id),
            .deleteBlock(textBlock.id)
        ])
    }

    @Test
    func textTypedAfterItsTraceWasRemoved_createsTheTraceAgain() throws {
        let store = TraceScreenStoreSpy()
        store.traceInsertResults = [.failure(anyNSError())]
        let sut = makeSUT(store: store)
        try sut.callOnAppear()
        try sut.textEditor().setInput(firstText)
        try sut.callOnDisappear()
        try sut.textEditor().setInput(emptyText())

        try sut.textEditor().setInput(secondText)
        try sut.callOnDisappear()

        #expect(store.messages.last?.isTraceInsert == true)
    }

    @Test
    func discardPhotoButtonAction_removesTheTraceWhenItsTextWasAlreadyRemoved() throws {
        let store = TraceScreenStoreSpy()
        store.photoInsertResults = [.failure(anyNSError())]
        let sut = makeSUT(store: store)
        try sut.callOnAppear()
        guard case let .insertTrace(traceID, _, _) = store.messages.first else {
            Issue.record("Expected a Trace insert first, got \(store.messages)")
            return
        }
        try sut.textEditor().setInput(firstText)
        try sut.callOnDisappear()
        try sut.textEditor().setInput(emptyText())

        try sut.tapButton(withId: AccessibilityID.discardButton)
        try sut.tapConfirmDiscard()

        #expect(store.messages.last == .deleteTrace(traceID))
    }

    @Test
    func appear_savesTheTraceAtOnceThenPreparesAndSavesThePhotoInTheBackground() throws {
        let store = TraceScreenStoreSpy()
        let backgroundWork = PendingBackgroundWork()
        let sut = makeSUT(store: store, backgroundWork: backgroundWork)

        #expect(store.messages.isEmpty)

        try sut.callOnAppear()
        #expect(store.messages.map(\.isTraceInsert) == [true])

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
    ) -> TraceView {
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
    func callOnDisappear() throws {
        try inspect().vStack().callOnDisappear()
    }
}
