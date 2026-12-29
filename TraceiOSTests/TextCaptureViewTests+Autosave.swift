//
//  TextCaptureViewTests+Autosave.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Testing
import SwiftUI

extension TextCaptureViewTests {

    @Test
    func init_showsInitialTextWithoutSavingIt() throws {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        scheduler.advance(by: .seconds(1))

        #expect(try sut.typedText() == anyText())
        #expect(spy.messages.isEmpty)
    }

    // MARK: - Text Changes

    @Test
    func textChange_requestsDraftSaveAfterDelay() throws {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        try sut.textEditorAddText(edit)
        #expect(spy.messages.isEmpty)

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func draftSaveFailure_showsNoError() throws {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError())]
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        scheduler.advance(by: .seconds(1))

        #expect(spy.messages == [.saveDraft(edit)])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func draftDiscardFailure_showsNoError() throws {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError())]

        try sut.textEditorAddText(emptyText())

        #expect(spy.messages == [.discardDraft])
        #expect(sut.errorMessage() == nil)
    }

    // MARK: - Lifecycle

    @Test
    func onDisappear_savesPendingDraftOnce() throws {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        try sut.callOnDisappear()
        #expect(spy.messages == [.saveDraft(edit)])

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func onDisappear_savesDraftAfterFailedTraceSave() throws {
        let (sut, spy, _) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())
        try sut.tapDone()

        try sut.callOnDisappear()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected), .saveDraft(anyText())])
    }

    @Test
    func sceneBackground_savesPendingDraftOnce() throws {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        try sut.callScenePhaseChange(to: .background)
        #expect(spy.messages == [.saveDraft(edit)])

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test(arguments: [ScenePhase.active, .inactive])
    func scenePhaseChange_preservesDraftSaveDelayWhenActiveOrInactive(
        phase: ScenePhase
    ) throws {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        try sut.callScenePhaseChange(to: phase)
        #expect(spy.messages.isEmpty)

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    // MARK: - Done

    @Test
    func doneButtonAction_leavesNoPendingDraftSaveWhenTheTraceIsSaved() throws {
        let (sut, spy, scheduler) = makeSUT()
        let expected = try makeTrace(with: anyText())
        try sut.textEditorAddText(anyText())

        try sut.tapDone()
        try sut.callOnDisappear()
        #expect(spy.messages == [.save(expected), .close])

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.save(expected), .close])
    }

    @Test
    func doneButtonAction_preservesDraftAutosaveWhenSavingTheTraceFails() throws {
        let (sut, spy, scheduler) = makeSUT()
        let expected = try makeTrace(with: anyText())
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()
        #expect(spy.messages == [.save(expected)])

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.save(expected), .saveDraft(anyText())])
    }
}
