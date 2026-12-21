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
}
