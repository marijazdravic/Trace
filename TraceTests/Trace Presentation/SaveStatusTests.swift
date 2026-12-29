//
//  SaveStatusTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Testing
@testable import TraceCore

struct SaveStatusTests {

    // MARK: - Photo

    @Test
    func photo_isSavedWithoutPhotos() {
        #expect(SaveStatus(photos: [], text: .saved).photo == .saved)
    }

    @Test(arguments: [SaveStatus.Photo.saving, .removalFailed, .saveFailed])
    func photo_isThePhotoThatIsNotSaved(photo: SaveStatus.Photo) {
        #expect(SaveStatus(photos: [.saved, photo, .saved], text: .saved).photo == photo)
    }

    // MARK: - Error

    @Test(arguments: [TextAutosave.Status.saved, .unsaved, .saveFailed])
    func error_namesThePhotoBeforeTheText(text: TextAutosave.Status) {
        #expect(SaveStatus(photos: [.saveFailed], text: text).error == .photoSave)
        #expect(SaveStatus(photos: [.removalFailed], text: text).error == .photoRemoval)
    }

    @Test(arguments: [SaveStatus.Photo.saved, .saving])
    func error_namesTheTextOnlyAfterItsSaveFailed(photo: SaveStatus.Photo) {
        #expect(SaveStatus(photos: [photo], text: .saveFailed).error == .textSave)
        #expect(SaveStatus(photos: [photo], text: .unsaved).error == nil)
        #expect(SaveStatus(photos: [photo], text: .saved).error == nil)
    }

    // MARK: - Content to discard

    @Test
    func contentToDiscard_namesTextNextToPhotoOnlyAfterItsSaveFailed() {
        #expect(SaveStatus(photos: [.saveFailed], text: .saved).contentToDiscard == .photo)
        #expect(SaveStatus(photos: [.saveFailed], text: .unsaved).contentToDiscard == .photo)
        #expect(SaveStatus(photos: [.saveFailed], text: .saveFailed).contentToDiscard == .photoAndText)
    }

    @Test
    func contentToDiscard_isTextWhenOnlyItsSaveFailed() {
        #expect(SaveStatus(photos: [.saved], text: .saveFailed).contentToDiscard == .text)
    }

    @Test(arguments: [TextAutosave.Status.saved, .unsaved, .saveFailed])
    func contentToDiscard_isEmptyWhileAPhotoIsSavedOrRemoved(text: TextAutosave.Status) {
        #expect(SaveStatus(photos: [.saving], text: text).contentToDiscard == nil)
        #expect(SaveStatus(photos: [.removalFailed], text: text).contentToDiscard == nil)
    }
}
