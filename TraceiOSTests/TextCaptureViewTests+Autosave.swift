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
    func init_showsInitialText() throws {
        let (sut, _) = makeSUT(initialText: anyText())

        #expect(try sut.typedText() == anyText())
    }

    @Test
    func init_withInitialText_doesNotRequestDraftSave() {
        let (sut, spy) = makeSUT(initialText: anyText())

        withExtendedLifetime(sut) {
            spy.fireAllTimers()
        }

        #expect(spy.messages.isEmpty)
    }

    @Test
    func textChange_doesNotRequestDraftSaveBeforeDelay() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        try sut.textEditorAddText(edit)
        
        #expect(spy.messages.isEmpty)
    }

    @Test
    func textChange_requestsDraftSaveAfterDelay() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        try sut.textEditorAddText(edit)
        spy.fireAllTimers()
        
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func textChange_restartsDraftSaveDelayOnNextEdit() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let firstEdit = anyText() + " first edit"
        let secondEdit = anyText() + " second edit"
        try sut.textEditorAddText(firstEdit)

        try sut.textEditorAddText(secondEdit)
        spy.fireTimer(at: 0)
        #expect(spy.messages.isEmpty)

        spy.fireTimer(at: 1)
        #expect(spy.messages == [.saveDraft(secondEdit)])
    }

    @Test(arguments: ["", " ", "  \n"])
    func blankText_requestsDraftDiscardImmediately(blankText: String) throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        try sut.textEditorAddText(anyEdit())

        try sut.textEditorAddText(blankText)
        #expect(spy.messages == [.discardDraft])

        spy.fireAllTimers()
        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func textChange_savesPreviouslyDiscardedTextAfterDelay() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        try sut.textEditorAddText("")

        try sut.textEditorAddText(anyText())
        spy.fireAllTimers()

        #expect(spy.messages == [.discardDraft, .saveDraft(anyText())])
    }

    // MARK: - Lifecycle

    @Test
    func onDisappear_savesPendingDraftOnce() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        try sut.callOnDisappear()
        #expect(spy.messages == [.saveDraft(edit)])

        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func onDisappear_doesNotSaveAlreadySavedDraft() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])

        try sut.callOnDisappear()
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func onDisappear_doesNotDiscardDraftWhenEditorOpensEmpty() throws {
        let (sut, spy) = makeSUT()

        try sut.callOnDisappear()

        #expect(spy.messages.isEmpty)
    }

    @Test
    func onDisappear_doesNotDiscardDraftAfterSuccessfulDiscard() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        try sut.textEditorAddText("")
        #expect(spy.messages == [.discardDraft])

        try sut.callOnDisappear()

        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func sceneBackground_savesPendingDraftOnce() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        try sut.callScenePhaseChange(to: .background)
        #expect(spy.messages == [.saveDraft(edit)])

        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test(arguments: [ScenePhase.active, .inactive])
    func scenePhaseChange_preservesDraftSaveDelayWhenActiveOrInactive(
        phase: ScenePhase
    ) throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        try sut.callScenePhaseChange(to: phase)
        #expect(spy.messages.isEmpty)

        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])
    }

    // MARK: - Draft save failure

    @Test
    func draftSaveFailure_showsNoError() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError())]
        let edit = anyEdit()
        try sut.textEditorAddText(edit)

        spy.fireAllTimers()

        #expect(spy.messages == [.saveDraft(edit)])
        #expect(sut.errorMessage() == nil)
    }

    @Test
    func draftSaveFailure_retriesOnNextChange() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]
        let firstEdit = anyEdit()
        let secondEdit = anyText() + " second edit"

        try sut.textEditorAddText(firstEdit)
        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(firstEdit)])

        try sut.textEditorAddText(secondEdit)
        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])

        try sut.callOnDisappear()
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])
    }

    @Test
    func onDisappear_retriesDraftSaveAfterFailure() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .failure(anyNSError())]
        let edit = anyEdit()
        try sut.textEditorAddText(edit)
        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])

        try sut.callOnDisappear()
        #expect(spy.messages == [.saveDraft(edit), .saveDraft(edit)])
    }

    // MARK: - Draft discard failure

    @Test
    func onDisappear_retriesDraftDiscardAfterFailure() throws {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError()), .success(())]
        try sut.textEditorAddText("")
        #expect(spy.messages == [.discardDraft])
        #expect(sut.errorMessage() == nil)

        try sut.callOnDisappear()

        #expect(spy.messages == [.discardDraft, .discardDraft])
    }

    // MARK: - Done

    @Test
    func done_doesNotSavePendingDraftAfterSuccessfulTraceSave() throws {
        let (sut, spy) = makeSUT()
        let expected = try makeTrace(with: anyText())
        try sut.textEditorAddText(anyText())

        try sut.tapDone()
        try sut.callOnDisappear()
        #expect(spy.messages == [.save(expected), .close])

        spy.fireAllTimers()
        #expect(spy.messages == [.save(expected), .close])
    }

    @Test
    func done_savesPendingDraftAfterFailedTraceSave() throws {
        let (sut, spy) = makeSUT()
        let expected = try makeTrace(with: anyText())
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())

        try sut.tapDone()
        #expect(spy.messages == [.save(expected)])

        spy.fireAllTimers()
        #expect(spy.messages == [.save(expected), .saveDraft(anyText())])
    }

    @Test
    func onDisappear_savesDraftAfterFailedTraceSave() throws {
        let (sut, spy) = makeSUT()
        spy.traceSaveResults = [.failure(anyNSError())]
        try sut.textEditorAddText(anyText())
        try sut.tapDone()

        try sut.callOnDisappear()

        let expected = try makeTrace(with: anyText())
        #expect(spy.messages == [.save(expected), .saveDraft(anyText())])
    }
}
