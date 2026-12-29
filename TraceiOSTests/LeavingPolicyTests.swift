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

    @Test
    func nextStep_staysOpenAfterPhotoFailure() {
        #expect(LeavingPolicy.nextStep(photos: .failed, text: .saved) == .stayOpen)
    }

    @Test
    func nextStep_waitsWhilePhotoIsInProgress() {
        #expect(LeavingPolicy.nextStep(photos: .inProgress, text: .saved) == .wait)
    }

    @Test
    func nextStep_closesWhenPhotosAndTextAreSaved() {
        #expect(LeavingPolicy.nextStep(photos: .saved, text: .saved) == .close)
    }
}
