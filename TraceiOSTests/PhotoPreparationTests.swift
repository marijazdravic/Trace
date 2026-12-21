//
//  PhotoPreparationTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Testing
import TraceCore
import TraceiOS
import UIKit

struct PhotoPreparationTests {

    @Test
    func prepare_limitsMainImageTo2048PixelsOnTheLongerSide() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1536, height: 768), format: format).image { _ in }

        let prepared = try PhotoPreparation.mainImage(from: image)

        let main = try #require(UIImage(data: prepared.data)?.cgImage)
        #expect(main.width == 2048)
    }

    @Test
    func prepare_preservesAspectRatioInCameraOrientation() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let landscape = UIGraphicsImageRenderer(size: CGSize(width: 3072, height: 1536), format: format).image { _ in }
        let image = UIImage(cgImage: try #require(landscape.cgImage), scale: 1, orientation: .right)

        let prepared = try PhotoPreparation.mainImage(from: image)

        let main = try #require(UIImage(data: prepared.data)?.cgImage)
        #expect(main.width == 1024)
        #expect(main.height == 2048)
    }
}
