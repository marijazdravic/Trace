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
    func blankText_requestsDraftDiscardImmediately(blankText: String) {
        let (sut, spy) = makeSUT(initialText: anyText())
        sut.textDidChange(anyEdit())

        sut.textDidChange(blankText)
        #expect(spy.messages == [.discardDraft])

        withExtendedLifetime(sut) {
            spy.fireAllTimers()
        }
        #expect(spy.messages == [.discardDraft])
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
