//
//  TextAutosaveTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 17.12.2026..
//

import Foundation
import Testing
@testable import TraceCore

@MainActor
struct TextAutosaveTests {

    @Test
    func init_doesNotSaveInitialText() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages.isEmpty)
    }

    // MARK: - Text Changes

    @Test
    func textChange_doesNotSaveTextBeforeDelay() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        sut.text = edit

        #expect(spy.messages.isEmpty)
    }
    
    @Test
    func textChange_savesTextAfterOneSecond() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        sut.text = edit
        withExtendedLifetime(sut) {
            scheduler.advance(by: .milliseconds(999))
            #expect(spy.messages.isEmpty)

            scheduler.advance(by: .milliseconds(1))
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func textChange_restartsAutosaveDelayOnNextEdit() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let firstEdit = anyEdit()
        let secondEdit = anotherEdit()
        sut.text = firstEdit
        scheduler.advance(by: .milliseconds(500))

        sut.text = secondEdit
        withExtendedLifetime(sut) {
            scheduler.advance(by: .milliseconds(500))
            #expect(spy.messages.isEmpty)

            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages == [.saveDraft(secondEdit)])
    }

    @Test
    func textChange_savesTextOnFirstEditAfterMaximumAutosaveDelay() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        typeEdits(1...60, in: sut, using: scheduler)
        #expect(spy.messages.isEmpty)

        let deadlineEdit = numberedEdit(61)
        sut.text = deadlineEdit
        #expect(spy.messages == [.saveDraft(deadlineEdit)])
    }

    @Test
    func textChange_savesTextAfterEachMaximumAutosaveDelayDuringContinuousTyping() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        typeEdits(1...60, in: sut, using: scheduler)

        let firstDeadlineEdit = numberedEdit(61)
        sut.text = firstDeadlineEdit
        scheduler.advance(by: .milliseconds(500))
        typeEdits(62...121, in: sut, using: scheduler)

        let secondDeadlineEdit = numberedEdit(122)
        sut.text = secondDeadlineEdit

        #expect(spy.messages == [.saveDraft(firstDeadlineEdit), .saveDraft(secondDeadlineEdit)])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayAfterFailedAutosave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]

        typeEdits(1...60, in: sut, using: scheduler)

        let firstDeadlineEdit = numberedEdit(61)
        sut.text = firstDeadlineEdit
        scheduler.advance(by: .milliseconds(500))
        typeEdits(62...121, in: sut, using: scheduler)

        let secondDeadlineEdit = numberedEdit(122)
        sut.text = secondDeadlineEdit

        #expect(spy.messages == [.saveDraft(firstDeadlineEdit), .saveDraft(secondDeadlineEdit)])
    }

    @Test
    func textChange_doesNotSaveAtMaximumAutosaveDelayWhenTextMatchesSavedContent() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let savedEdit = anyEdit()
        sut.text = savedEdit
        scheduler.advance(by: .seconds(1))

        typeEdits(1...60, in: sut, using: scheduler)
        sut.text = savedEdit
        #expect(spy.messages == [.saveDraft(savedEdit)])

        let deadlineEdit = numberedEdit(61)
        sut.text = deadlineEdit
        #expect(spy.messages == [.saveDraft(savedEdit)])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterAutosave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let savedEdit = anyEdit()
        sut.text = savedEdit
        scheduler.advance(by: .seconds(1))
        scheduler.advance(by: .seconds(10))

        typeEdits(1...60, in: sut, using: scheduler)
        #expect(spy.messages == [.saveDraft(savedEdit)])

        let deadlineEdit = numberedEdit(61)
        sut.text = deadlineEdit
        #expect(spy.messages == [.saveDraft(savedEdit), .saveDraft(deadlineEdit)])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterTextIsCleared() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.text = anyEdit()
        scheduler.advance(by: .milliseconds(500))
        sut.text = emptyText()

        typeEdits(1...60, in: sut, using: scheduler)
        #expect(spy.messages == [.discardDraft])

        let deadlineEdit = numberedEdit(61)
        sut.text = deadlineEdit
        #expect(spy.messages == [.discardDraft, .saveDraft(deadlineEdit)])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterTextReturnsToSavedText() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.text = anyEdit()
        scheduler.advance(by: .milliseconds(500))
        sut.text = anyText()
        scheduler.advance(by: .milliseconds(500))

        typeEdits(1...60, in: sut, using: scheduler)
        #expect(spy.messages.isEmpty)

        let deadlineEdit = numberedEdit(61)
        sut.text = deadlineEdit
        #expect(spy.messages == [.saveDraft(deadlineEdit)])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterTraceSave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.text = anyEdit()
        scheduler.advance(by: .milliseconds(500))
        sut.textWasSavedAsTrace()

        typeEdits(1...60, in: sut, using: scheduler)
        #expect(spy.messages.isEmpty)

        let deadlineEdit = numberedEdit(61)
        sut.text = deadlineEdit
        #expect(spy.messages == [.saveDraft(deadlineEdit)])
    }

    @Test
    func textChange_savesPreviouslyDiscardedTextAfterDelay() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.text = emptyText()

        sut.text = anyText()
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == [.discardDraft, .saveDraft(anyText())])
    }

    @Test(arguments: ["", " ", "  \n"])
    func textChange_discardsSavedTextImmediatelyWhenBlank(blankText: String) {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.text = anyEdit()

        sut.text = blankText
        #expect(spy.messages == [.discardDraft])

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func textChange_retriesAutosaveAfterFailure() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]
        let firstEdit = anyEdit()
        let secondEdit = anotherEdit()

        sut.text = firstEdit
        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(firstEdit)])

        sut.text = secondEdit
        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])

        sut.persistChanges()
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])
    }

    // MARK: - Persist Changes

    @Test
    func persistChanges_doesNotResaveUnchangedText() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        sut.text = edit

        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges()
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func persistChanges_doesNotDiscardTextWhenInitiallyEmpty() {
        let (sut, spy, _) = makeSUT()

        sut.persistChanges()

        #expect(spy.messages.isEmpty)
    }

    @Test
    func persistChanges_doesNotDiscardTextAgainAfterSuccessfulDiscard() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        sut.text = emptyText()
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges()

        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func persistChanges_retriesSavingTextAfterFailure() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .failure(anyNSError())]
        let edit = anyEdit()
        sut.text = edit
        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges()
        #expect(spy.messages == [.saveDraft(edit), .saveDraft(edit)])
    }

    @Test
    func persistChanges_retriesDiscardingTextAfterFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError()), .success(())]
        sut.text = emptyText()
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges()

        #expect(spy.messages == [.discardDraft, .discardDraft])
    }

    // MARK: - Save Changes

    @Test
    func saveChanges_remembersSaveFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError())]
        let edit = anyEdit()

        sut.text = edit
        sut.saveChanges()

        #expect(sut.status == .saveFailed)
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func saveChanges_remembersDiscardFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError()), .failure(anyNSError())]
        sut.text = emptyText()

        sut.saveChanges()

        #expect(sut.status == .saveFailed)
        #expect(spy.messages == [.discardDraft, .discardDraft])
    }

    @Test
    func saveChanges_forgetsFailureAfterTextIsSaved() {
        let (sut, spy, _) = makeSUT()
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]
        sut.text = anyText()
        sut.saveChanges()

        sut.saveChanges()
        sut.text = anyEdit()

        #expect(sut.status == .unsaved)
    }

    @Test
    func persistChanges_forgetsFailureAfterTextIsSaved() {
        let (sut, spy, _) = makeSUT()
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]
        sut.text = anyText()
        sut.saveChanges()

        sut.persistChanges()
        sut.text = anyEdit()

        #expect(sut.status == .unsaved)
    }

    @Test
    func textChange_forgetsFailureWhenTextReturnsToSavedOne() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError())]
        sut.text = anyEdit()
        sut.saveChanges()

        sut.text = anyText()
        sut.text = anotherEdit()

        #expect(sut.status == .unsaved)
    }

    // MARK: - Trace Save

    @Test
    func textWasSavedAsTrace_cancelsScheduledAutosave() throws {
        let (sut, spy, scheduler) = makeSUT()
        let text = anyText()
        sut.text = text
        try #require(scheduler.hasScheduledActions)

        sut.textWasSavedAsTrace()

        #expect(!scheduler.hasScheduledActions)
        #expect(spy.messages.isEmpty)
    }

    // MARK: - Helpers

    private func typeEdits(_ editNumbers: ClosedRange<Int>, in sut: TextAutosave, using scheduler: TestScheduler) {
        for editNumber in editNumbers {
            sut.text = numberedEdit(editNumber)
            scheduler.advance(by: .milliseconds(500))
        }
    }

    private func numberedEdit(_ editNumber: Int) -> String {
        "edit \(editNumber)"
    }

    private func makeSUT(
        initialText: String = emptyText()
    ) -> (sut: TextAutosave, spy: TextCaptureSpy, scheduler: TestScheduler) {
        let spy = TextCaptureSpy()
        let scheduler = TestScheduler()
        let sut = TextAutosave(
            initialText: initialText,
            save: spy.saveDraft,
            discard: spy.discardDraft,
            schedule: scheduler.schedule,
            currentTime: { scheduler.currentInstant }
        )
        return (sut, spy, scheduler)
    }
}
