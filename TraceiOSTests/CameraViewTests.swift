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
    func usePhoto_deliversCapturedImage() {
        var capturedImages = [UIImage]()
        let sut = CameraView(onCapture: { capturedImages.append($0) }, onCancel: {})
        let capturedImage = UIImage()

        sut.makeCoordinator().imagePickerController(
            UIImagePickerController(),
            didFinishPickingMediaWithInfo: [.originalImage: capturedImage]
        )

        #expect(capturedImages.map(ObjectIdentifier.init) == [ObjectIdentifier(capturedImage)])
    }
}
