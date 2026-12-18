//
//  DraftAutosaveTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 17.12.2026..
//

import Testing
@testable import TraceiOS

struct DraftAutosaveTests {

    @Test
    func init_withInitialText_doesNotRequestDraftSave() {
        let (sut, spy) = makeSUT(initialText: anyText())

        withExtendedLifetime(sut) {
            spy.fireAllTimers()
        }

        #expect(spy.messages.isEmpty)
    }

    // MARK: - Text Changes

    @Test
    func textChange_doesNotRequestDraftSaveBeforeDelay() {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        sut.textDidChange(edit)

        #expect(spy.messages.isEmpty)
    }
    
    @Test
    func textChange_schedulesDraftSaveAfterOneSecond() {
        let (sut, spy) = makeSUT(initialText: anyText())

        sut.textDidChange(anyEdit())

        #expect(spy.scheduledDelays == [.seconds(1)])
    }

    @Test
    func textChange_restartsDraftSaveDelayOnNextEdit() {
        let (sut, spy) = makeSUT(initialText: anyText())
        let firstEdit = anyEdit()
        let secondEdit = anotherEdit()
        sut.textDidChange(firstEdit)

        sut.textDidChange(secondEdit)
        withExtendedLifetime(sut) {
            spy.fireTimer(at: 0)
            #expect(spy.messages.isEmpty)

            spy.fireTimer(at: 1)
        }
        #expect(spy.messages == [.saveDraft(secondEdit)])
    }

    @Test
    func textChange_savesPreviouslyDiscardedTextAfterDelay() {
        let (sut, spy) = makeSUT(initialText: anyText())
        sut.textDidChange(emptyText())

        sut.textDidChange(anyText())
        withExtendedLifetime(sut) {
            spy.fireAllTimers()
        }

        #expect(spy.messages == [.discardDraft, .saveDraft(anyText())])
    }

    @Test(arguments: ["", " ", "  \n"])
    func textChange_discardsDraftImmediatelyOnBlankText(blankText: String) {
        let (sut, spy) = makeSUT(initialText: anyText())
        sut.textDidChange(anyEdit())

        sut.textDidChange(blankText)
        #expect(spy.messages == [.discardDraft])

        withExtendedLifetime(sut) {
            spy.fireAllTimers()
        }
        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func textChange_retriesDraftSaveAfterFailure() {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]
        let firstEdit = anyEdit()
        let secondEdit = anotherEdit()

        sut.textDidChange(firstEdit)
        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(firstEdit)])

        sut.textDidChange(secondEdit)
        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])

        sut.persistChanges(secondEdit)
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])
    }

    // MARK: - Persist Changes

    @Test
    func persistChanges_doesNotSaveAlreadySavedDraft() {
        let (sut, spy) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        sut.textDidChange(edit)

        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges(edit)
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func persistChanges_doesNotDiscardDraftWhenInitiallyEmpty() {
        let (sut, spy) = makeSUT()

        sut.persistChanges(emptyText())

        #expect(spy.messages.isEmpty)
    }

    @Test
    func persistChanges_doesNotDiscardDraftAfterSuccessfulDiscard() {
        let (sut, spy) = makeSUT(initialText: anyText())
        sut.textDidChange(emptyText())
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges(emptyText())

        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func persistChanges_retriesDraftSaveAfterFailure() {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .failure(anyNSError())]
        let edit = anyEdit()
        sut.textDidChange(edit)
        spy.fireAllTimers()
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges(edit)
        #expect(spy.messages == [.saveDraft(edit), .saveDraft(edit)])
    }

    @Test
    func persistChanges_retriesDraftDiscardAfterFailure() {
        let (sut, spy) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError()), .success(())]
        sut.textDidChange(emptyText())
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges(emptyText())

        #expect(spy.messages == [.discardDraft, .discardDraft])
    }

    // MARK: - Trace Save

    @Test
    func textWasSavedAsTrace_cancelsScheduledDraftSave() throws {
        let (sut, spy) = makeSUT()
        let text = anyText()
        sut.textDidChange(text)
        try #require(spy.hasScheduledDraftSave)

        sut.textWasSavedAsTrace(text)

        #expect(!spy.hasScheduledDraftSave)
        #expect(spy.messages.isEmpty)
    }

    // MARK: - Helpers

    private func makeSUT(initialText: String = "") -> (sut: DraftAutosave, spy: TextCaptureSpy) {
        let spy = TextCaptureSpy()
        let sut = DraftAutosave(
            initialText: initialText,
            saveDraft: spy.saveDraft,
            discardDraft: spy.discardDraft,
            schedule: spy.schedule
        )
        return (sut, spy)
    }
}
