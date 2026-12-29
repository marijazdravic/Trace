//
//  CameraViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Testing
import TraceiOS
import UIKit

struct CameraViewTests {

    @Test
    func usePhotoButtonAction_deliversTheCapturedImage() {
        var capturedImages = [UIImage]()
        let sut = CameraView(onCapture: { capturedImages.append($0) }, onCancel: {})
        let capturedImage = UIImage()

        sut.makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: capturedImage]
        )

        #expect(capturedImages.map(ObjectIdentifier.init) == [ObjectIdentifier(capturedImage)])
    }

    @Test
    func cancelButtonAction_reportsCancellationWithoutAnImage() {
        var cancelCount = 0
        var captureCount = 0
        let sut = CameraView(onCapture: { _ in captureCount += 1 }, onCancel: { cancelCount += 1 })

        sut.makeCoordinator().imagePickerControllerDidCancel(UIImagePickerController())

        #expect(cancelCount == 1)
        #expect(captureCount == 0)
    }

    @Test
    func resultWithoutImage_countsAsCancel() {
        var cancelCount = 0
        var captureCount = 0
        let sut = CameraView(onCapture: { _ in captureCount += 1 }, onCancel: { cancelCount += 1 })

        sut.makeCoordinator().imagePickerController(UIImagePickerController(), didFinishPickingMediaWithInfo: [:])

        #expect(cancelCount == 1)
        #expect(captureCount == 0)
    }
}
