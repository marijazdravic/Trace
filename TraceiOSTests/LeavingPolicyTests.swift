//
//  LeavingPolicyTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Testing
@testable import TraceiOS

struct LeavingPolicyTests {

    @Test(arguments: [SaveStatus.Photo.saved, .saving, .removalFailed, .saveFailed])
    func nextStep_savesUnsavedText(photo: SaveStatus.Photo) {
        #expect(LeavingPolicy.nextStep(for: SaveStatus(photos: [photo], text: .unsaved)) == .saveText)
    }

    @Test(arguments: [SaveStatus.Photo.saved, .saving, .removalFailed, .saveFailed])
    func nextStep_staysOpenAfterTextSaveFailure(photo: SaveStatus.Photo) {
        #expect(LeavingPolicy.nextStep(for: SaveStatus(photos: [photo], text: .saveFailed)) == .stayOpen)
    }

    @Test(arguments: [SaveStatus.Photo.saveFailed, .removalFailed])
    func nextStep_staysOpenAfterPhotoFailure(photo: SaveStatus.Photo) {
        #expect(LeavingPolicy.nextStep(for: SaveStatus(photos: [photo], text: .saved)) == .stayOpen)
    }

    @Test
    func nextStep_waitsWhilePhotoIsInProgress() {
        #expect(LeavingPolicy.nextStep(for: SaveStatus(photos: [.saving], text: .saved)) == .wait)
    }

    @Test
    func nextStep_closesWhenPhotosAndTextAreSaved() {
        #expect(LeavingPolicy.nextStep(for: SaveStatus(photos: [.saved], text: .saved)) == .close)
    }
}
