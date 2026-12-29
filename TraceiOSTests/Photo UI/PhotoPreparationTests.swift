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

        let prepared = try PhotoPreparation.prepare(image)

        let main = try #require(UIImage(data: prepared.mainImage.data)?.cgImage)
        #expect(main.width == 2048)
    }

    @Test
    func prepare_preservesAspectRatioInCameraOrientation() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let landscape = UIGraphicsImageRenderer(size: CGSize(width: 3072, height: 1536), format: format).image { _ in }
        let image = UIImage(cgImage: try #require(landscape.cgImage), scale: 1, orientation: .right)

        let prepared = try PhotoPreparation.prepare(image)

        let main = try #require(UIImage(data: prepared.mainImage.data)?.cgImage)
        #expect(main.width == 1024)
        #expect(main.height == 2048)
    }

    @Test
    func prepare_encodesSmallImageAtOriginalPixelSizeAndMainJPEGQuality() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        let image = UIGraphicsImageRenderer(size: CGSize(width: 120, height: 80), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 120, height: 80))
        }

        let prepared = try PhotoPreparation.prepare(image)

        let main = try #require(UIImage(data: prepared.mainImage.data)?.cgImage)
        #expect(main.width == 240)
        #expect(main.height == 160)
        #expect(prepared.mainImage.data == image.jpegData(compressionQuality: 0.8))
        #expect(prepared.thumbnail.data == image.jpegData(compressionQuality: 0.7))
    }

    @Test
    func prepare_reportsInvalidImageForEmptyCapture() {
        #expect(throws: PhotoPreparation.Failure.invalidImage) {
            try PhotoPreparation.prepare(UIImage())
        }
    }

    @Test(arguments: [UIImage.Orientation.up, .right])
    func prepare_returnsProportionalThumbnailWithMainImage(orientation: UIImage.Orientation) throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        let source = UIGraphicsImageRenderer(size: CGSize(width: 512, height: 384), format: format).image { _ in }
        let image = UIImage(cgImage: try #require(source.cgImage), scale: 2, orientation: orientation)

        let prepared = try PhotoPreparation.prepare(image)

        let thumbnail = try #require(UIImage(data: prepared.thumbnail.data)?.cgImage)
        #expect(thumbnail.width == (orientation == .up ? 512 : 384))
        #expect(thumbnail.height == (orientation == .up ? 384 : 512))
        #expect(UIImage(data: prepared.mainImage.data)?.cgImage?.width == thumbnail.width * 2)
    }

    @Test
    func prepare_keepsAtLeastOnePixelOnTheShorterSide() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1536, height: 1), format: format).image { _ in }

        let prepared = try PhotoPreparation.prepare(image)

        let thumbnail = try #require(UIImage(data: prepared.thumbnail.data)?.cgImage)
        #expect(thumbnail.width == 512)
        #expect(thumbnail.height == 1)
    }
}
