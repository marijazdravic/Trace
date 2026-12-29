//
//  TextAutosaveTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 17.12.2026..
//

import Foundation
import Testing
@testable import TraceiOS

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

        sut.textDidChange(edit)

        #expect(spy.messages.isEmpty)
    }
    
    @Test
    func textChange_savesTextAfterOneSecond() {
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
    func textChange_restartsAutosaveDelayOnNextEdit() {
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
    func textChange_savesTextOnFirstEditAfterMaximumAutosaveDelay() {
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
    func textChange_savesTextAfterEachMaximumAutosaveDelayDuringContinuousTyping() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())

        for editNumber in 1...121 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        sut.textDidChange("edit 122")

        #expect(spy.messages == [.saveDraft("edit 61"), .saveDraft("edit 122")])
    }

    @Test
    func textChange_restartsMaximumAutosaveDelayAfterFailedAutosave() {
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
    func textChange_doesNotSaveAtMaximumAutosaveDelayWhenTextMatchesSavedContent() {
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
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterAutosave() {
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
    func textChange_restartsMaximumAutosaveDelayWithFirstEditAfterTextReturnsToSavedText() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        sut.textDidChange(anyEdit())
        scheduler.advance(by: .milliseconds(500))
        sut.textDidChange(anyText())
        scheduler.advance(by: .milliseconds(500))

        for editNumber in 1...60 {
            sut.textDidChange("edit \(editNumber)")
            scheduler.advance(by: .milliseconds(500))
        }
        #expect(spy.messages.isEmpty)

        sut.textDidChange("edit 61")
        #expect(spy.messages == [.saveDraft("edit 61")])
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
    func textChange_discardsSavedTextImmediatelyWhenBlank(blankText: String) {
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
    func textChange_retriesAutosaveAfterFailure() {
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
    func persistChanges_doesNotResaveUnchangedText() {
        let (sut, spy, scheduler) = makeSUT(initialText: anyText())
        let edit = anyEdit()
        sut.textDidChange(edit)

        scheduler.advance(by: .seconds(1))
        #expect(spy.messages == [.saveDraft(edit)])

        sut.persistChanges(edit)
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func persistChanges_doesNotDiscardTextWhenInitiallyEmpty() {
        let (sut, spy, _) = makeSUT()

        sut.persistChanges(emptyText())

        #expect(spy.messages.isEmpty)
    }

    @Test
    func persistChanges_doesNotDiscardTextAgainAfterSuccessfulDiscard() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        sut.textDidChange(emptyText())
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges(emptyText())

        #expect(spy.messages == [.discardDraft])
    }

    @Test
    func persistChanges_retriesSavingTextAfterFailure() {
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
    func persistChanges_retriesDiscardingTextAfterFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError()), .success(())]
        sut.textDidChange(emptyText())
        #expect(spy.messages == [.discardDraft])

        sut.persistChanges(emptyText())

        #expect(spy.messages == [.discardDraft, .discardDraft])
    }

    // MARK: - Save Changes

    @Test
    func saveChanges_remembersSaveFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftSaveResults = [.failure(anyNSError())]
        let edit = anyEdit()

        sut.saveChanges(edit)

        #expect(sut.hasSaveFailed)
        #expect(spy.messages == [.saveDraft(edit)])
    }

    @Test
    func saveChanges_remembersDiscardFailure() {
        let (sut, spy, _) = makeSUT(initialText: anyText())
        spy.draftDiscardResults = [.failure(anyNSError())]

        sut.saveChanges(emptyText())

        #expect(sut.hasSaveFailed)
        #expect(spy.messages == [.discardDraft])
    }

    // MARK: - Trace Save

    @Test
    func textWasSavedAsTrace_cancelsScheduledAutosave() throws {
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
