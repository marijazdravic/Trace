//
//  DraftAutosaveTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 17.12.2026..
//

import Foundation
import Testing
@testable import TraceiOS

struct DraftAutosaveTests {

    @Test
    func init_withInitialText_doesNotRequestDraftSave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages.isEmpty)
    }

    // MARK: - Text Changes

    @Test
    func textChange_doesNotRequestDraftSaveBeforeDelay() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        sut.textDidChange(edit)

        #expect(spy.messages.isEmpty)
    }
    
    @Test
    func textChange_requestsDraftSaveOneSecondAfterEdit() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()

        sut.textDidChange(edit)
        withExtendedLifetime(sut) {
            scheduler.advance(by: .milliseconds(999))
            #expect(spy.messages.isEmpty)

            scheduler.advance(by: .milliseconds(1))
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func textChange_restartsDraftSaveDelayOnNextEdit() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let firstEdit = anyEdit()
        let secondEdit = anotherEdit()
        sut.textDidChange(firstEdit)
        scheduler.advance(by: .milliseconds(500))

        sut.textDidChange(secondEdit)
        withExtendedLifetime(sut) {
            scheduler.advance(by: .milliseconds(500))
            #expect(spy.messages.isEmpty)

            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages == [.saveDraft(secondEdit)])
    }

    @Test
    func textChange_savesDraftOnFirstEditAfterMaximumAutosaveDelay() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        for editNumber in 1...60 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages.isEmpty)

        sut.textDidChange("edit 61")
        #expect(spy.messages == [.saveDraft("edit 61")])
    }

    @Test
    func textChange_savesDraftAfterEachMaximumAutosaveDelayDuringLongContinuousTyping() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        for editNumber in 1...121 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        sut.textDidChange("edit 122")

        #expect(spy.messages == [.saveDraft("edit 61"), .saveDraft("edit 122")])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayAfterFailedDraftSave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]

        for editNumber in 1...121 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        sut.textDidChange("edit 122")

        #expect(spy.messages == [.saveDraft("edit 61"), .saveDraft("edit 122")])
    }

    @Test
    func textChange_doesNotSaveAtMaximumAutosaveDelayWhenTextReturnsToSavedDraft() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let savedEdit = anyEdit()
        sut.textDidChange(savedEdit)
        scheduler.advance(by: .seconds(1))

        for editNumber in 1...60 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        sut.textDidChange(savedEdit)
        #expect(spy.messages == [.saveDraft(savedEdit)])

        sut.textDidChange("edit 61")
        #expect(spy.messages == [.saveDraft(savedEdit)])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterDraftSave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let savedEdit = anyEdit()
        sut.textDidChange(savedEdit)
        scheduler.advance(by: .seconds(1))
        scheduler.advance(by: .seconds(10))

        for editNumber in 1...60 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages == [.saveDraft(savedEdit)])

        sut.textDidChange("edit 61")
        #expect(spy.messages == [.saveDraft(savedEdit), .saveDraft("edit 61")])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterTextIsCleared() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.textDidChange(anyEdit())
        scheduler.advance(by: .milliseconds(500))
        sut.textDidChange(emptyText())

        for editNumber in 1...60 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages == [.discardDraft])

        sut.textDidChange("edit 61")
        #expect(spy.messages == [.discardDraft, .saveDraft("edit 61")])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterTraceSave() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.textDidChange(anyEdit())
        scheduler.advance(by: .milliseconds(500))
        sut.textWasSavedAsTrace(anyEdit())

        for editNumber in 1...60 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages.isEmpty)

        sut.textDidChange("edit 61")
        #expect(spy.messages == [.saveDraft("edit 61")])
    }

    @Test
    func textChange_savesPreviouslyDiscardedTextAfterDelay() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.textDidChange(emptyText())

        sut.textDidChange(anyText())
        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }

        #expect(spy.messages == [.discardDraft, .saveDraft(anyText())])
    }

    @Test(arguments: ["", " ", "  \n"])
    func textChange_discardsDraftImmediatelyOnBlankText(blankText: String) {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.textDidChange(anyEdit())

        sut.textDidChange(blankText)
        #expect(spy.messages == [.discardDraft])

        withExtendedLifetime(sut) {
            scheduler.advance(by: .seconds(1))
        }
        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func textChange_retriesDraftSaveAfterFailure() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .success(())]
        let firstEdit = anyEdit()
        let secondEdit = anotherEdit()

        sut.textDidChange(firstEdit)
        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(firstEdit)])

        sut.textDidChange(secondEdit)
        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])

        sut.persistChanges(secondEdit)
        #expect(spy.messages == [.saveDraft(firstEdit), .saveDraft(secondEdit)])
    }

    // MARK: - Persist Changes

    @Test
    func persistChanges_doesNotSaveAlreadySavedDraft() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        sut.textDidChange(edit)

        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges(edit)
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func persistChanges_doesNotDiscardDraftWhenInitiallyEmpty() {
        let (sut, spy, _) = makeSUT()

        sut.persistChanges(emptyText())

        #expect(spy.messages.isEmpty)
    }

    @Test
    func persistChanges_doesNotDiscardDraftAfterSuccessfulDiscard() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        sut.textDidChange(emptyText())
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges(emptyText())

        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func persistChanges_retriesDraftSaveAfterFailure() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError()), .failure(anyNSError())]
        let edit = anyEdit()
        sut.textDidChange(edit)
        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges(edit)
        #expect(spy.messages == [.saveDraft(edit), .saveDraft(edit)])
    }

    @Test
    func persistChanges_retriesDraftDiscardAfterFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError()), .success(())]
        sut.textDidChange(emptyText())
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges(emptyText())

        #expect(spy.messages == [.discardDraft, .discardDraft])
    }

    // MARK: - Save Changes

    @Test
    func saveChanges_deliversSaveFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError())]
        let edit = anyEdit()

        #expect(throws: NSError.self) {
            try sut.saveChanges(edit)
        }
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func saveChanges_deliversDiscardFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError())]

        #expect(throws: NSError.self) {
            try sut.saveChanges(emptyText())
        }
        #expect(spy.messages == [.discardDraft])
    }

    // MARK: - Trace Save

    @Test
    func textWasSavedAsTrace_cancelsScheduledDraftSave() throws {
        let (sut, spy, scheduler) = makeSUT()
        let text = anyText()
        sut.textDidChange(text)
        try #require(scheduler.hasScheduledActions)

        sut.textWasSavedAsTrace(text)

        #expect(!scheduler.hasScheduledActions)
        #expect(spy.messages.isEmpty)
    }

    // MARK: - Helpers

    private func makeSUT(
        initialText: String = ""
    ) -> (sut: DraftAutosave, spy: TextCaptureSpy, scheduler: TestScheduler) {
        let spy = TextCaptureSpy()
        let scheduler = TestScheduler()
        let sut = DraftAutosave(
            initialText: initialText,
            save: spy.saveDraft,
            discard: spy.discardDraft,
            schedule: scheduler.schedule,
            currentTime: { scheduler.currentInstant }
        )
        return (sut, spy, scheduler)
    }
}
