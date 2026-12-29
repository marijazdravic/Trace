//
//  LeavingPolicyTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Testing
@testable import TraceiOS

struct LeavingPolicyTests {

    @Test(arguments: [LeavingPolicy.PhotosStatus.saved, .inProgress, .failed])
    func nextStep_savesUnsavedText(photos: LeavingPolicy.PhotosStatus) {
        #expect(LeavingPolicy.nextStep(photos: photos, text: .unsaved) == .saveText)
    }

    @Test(arguments: [LeavingPolicy.PhotosStatus.saved, .inProgress, .failed])
    func nextStep_staysOpenAfterTextSaveFailure(photos: LeavingPolicy.PhotosStatus) {
        #expect(LeavingPolicy.nextStep(photos: photos, text: .saveFailed) == .stayOpen)
    }

    @Test(arguments: [LeavingPolicy.TextStatus.saved, .waitingForPhoto])
    func nextStep_staysOpenAfterPhotoFailure(text: LeavingPolicy.TextStatus) {
        #expect(LeavingPolicy.nextStep(photos: .failed, text: text) == .stayOpen)
    }

    @Test(arguments: [LeavingPolicy.TextStatus.saved, .waitingForPhoto])
    func nextStep_waitsWhilePhotoIsInProgress(text: LeavingPolicy.TextStatus) {
        #expect(LeavingPolicy.nextStep(photos: .inProgress, text: text) == .wait)
    }

    @Test
    func nextStep_waitsWhenTextIsNotSavedYet() {
        #expect(LeavingPolicy.nextStep(photos: .saved, text: .waitingForPhoto) == .wait)
    }

    @Test
    func nextStep_closesWhenPhotosAndTextAreSaved() {
        #expect(LeavingPolicy.nextStep(photos: .saved, text: .saved) == .close)
    }
}
