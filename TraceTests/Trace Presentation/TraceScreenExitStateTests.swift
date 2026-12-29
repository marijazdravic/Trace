//
//  TraceScreenExitStateTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Testing
@testable import TraceCore

struct TraceScreenExitStateTests {
    private let everythingSaved = SaveStatus(photos: [.saved], text: .saved)
    private let photoSaveFailed = SaveStatus(photos: [.saveFailed], text: .saved)

    // MARK: - Home

    @Test
    func homePressed_savesTextThenRetriesPhoto() {
        expect(.open, .homePressed, everythingSaved, changesTo: .goingHome, effects: [.saveText, .retryPhoto])
    }

    @Test(arguments: [SaveStatus.Photo.saved, .saving, .removalFailed, .saveFailed])
    func goingHome_savesUnsavedText(photo: SaveStatus.Photo) {
        let status = SaveStatus(photos: [photo], text: .unsaved)
        expect(.goingHome, .saveStatusChanged, status, changesTo: .goingHome, effects: [.saveText])
    }

    @Test(arguments: [SaveStatus.Photo.saved, .saving, .removalFailed, .saveFailed])
    func goingHome_failsAfterTextSaveFailure(photo: SaveStatus.Photo) {
        let status = SaveStatus(photos: [photo], text: .saveFailed)
        expect(.goingHome, .saveStatusChanged, status, changesTo: .homeFailed, effects: [])
    }

    @Test(arguments: [SaveStatus.Photo.removalFailed, .saveFailed])
    func goingHome_failsAfterPhotoFailure(photo: SaveStatus.Photo) {
        let status = SaveStatus(photos: [photo], text: .saved)
        expect(.goingHome, .saveStatusChanged, status, changesTo: .homeFailed, effects: [])
    }

    @Test
    func goingHome_waitsWhilePhotoSaves() {
        let status = SaveStatus(photos: [.saving], text: .saved)
        expect(.goingHome, .saveStatusChanged, status, changesTo: .goingHome, effects: [])
    }

    @Test
    func goingHome_closesWhenEverythingIsSaved() {
        expect(.goingHome, .saveStatusChanged, everythingSaved, changesTo: .closed, effects: [.close])
    }

    @Test
    func goingHome_continuesWhileTheUserTypes() {
        expect(.goingHome, .textEdited, everythingSaved, changesTo: .goingHome, effects: [])
    }

    @Test
    func saveStatusChanged_doesNotCloseWithoutHome() {
        expect(.open, .saveStatusChanged, everythingSaved, changesTo: .open, effects: [])
        expect(.homeFailed, .saveStatusChanged, everythingSaved, changesTo: .homeFailed, effects: [])
    }

    // MARK: - Failed Home

    @Test
    func homeFailed_goesHomeAgainOnTryAgain() {
        expect(.homeFailed, .tryAgainPressed, photoSaveFailed, changesTo: .goingHome, effects: [.saveText, .retryPhoto])
    }

    @Test
    func homeFailed_isCancelledWhenTheUserTypes() {
        expect(.homeFailed, .textEdited, photoSaveFailed, changesTo: .open, effects: [])
    }

    @Test
    func photoAdded_cancelsHome() {
        expect(.homeFailed, .photoAdded, everythingSaved, changesTo: .open, effects: [])
    }

    @Test
    func tryAgainPressed_savesAgainWithoutLeaving() {
        expect(.open, .tryAgainPressed, photoSaveFailed, changesTo: .open, effects: [.saveText, .retryPhoto])
    }

    // MARK: - Discard

    @Test
    func discardPressed_asksToConfirmTheContentThatWouldBeLost() {
        expect(.homeFailed, .discardPressed, photoSaveFailed, changesTo: .confirmingDiscard(.photo), effects: [])
    }

    @Test
    func discardPressed_doesNothingWithoutContentToDiscard() {
        expect(.goingHome, .discardPressed, everythingSaved, changesTo: .goingHome, effects: [])
    }

    @Test
    func discardCancelled_keepsTheScreenOpen() {
        expect(.confirmingDiscard(.photo), .discardCancelled, photoSaveFailed, changesTo: .open, effects: [])
    }

    @Test
    func discardCancelled_doesNotCancelHomeAfterConfirmation() {
        expect(.goingHome, .discardCancelled, photoSaveFailed, changesTo: .goingHome, effects: [])
    }

    @Test(arguments: [
        (UnsavedContent.photo, [TraceScreenExitState.Effect.discardPhoto]),
        (.photoAndText, [.discardText, .discardPhoto]),
        (.text, [.discardText])
    ])
    func discardConfirmed_discardsOnlyConfirmedContentThenGoesHome(content: UnsavedContent, effects: [TraceScreenExitState.Effect]) {
        expect(.confirmingDiscard(content), .discardConfirmed(content), photoSaveFailed, changesTo: .goingHome, effects: effects)
        expect(.open, .discardConfirmed(content), photoSaveFailed, changesTo: .goingHome, effects: effects)
    }

    // MARK: - Closed

    @Test(arguments: [
        TraceScreenExitState.Event.homePressed, .tryAgainPressed, .discardPressed, .discardCancelled,
        .discardConfirmed(.photoAndText), .textEdited, .photoAdded, .saveStatusChanged
    ])
    func closed_ignoresEveryEvent(event: TraceScreenExitState.Event) {
        expect(.closed, event, photoSaveFailed, changesTo: .closed, effects: [])
    }

    // MARK: - Helpers

    private func expect(
        _ state: TraceScreenExitState,
        _ event: TraceScreenExitState.Event,
        _ status: SaveStatus,
        changesTo expectedState: TraceScreenExitState,
        effects expectedEffects: [TraceScreenExitState.Effect],
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let transition = state.transition(after: event, status: status)

        #expect(transition.state == expectedState, sourceLocation: sourceLocation)
        #expect(transition.effects == expectedEffects, sourceLocation: sourceLocation)
    }
}
