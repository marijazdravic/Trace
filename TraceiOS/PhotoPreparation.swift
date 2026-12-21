//
//  PhotoPreparation.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import TraceCore
import UIKit

public nonisolated enum PhotoPreparation {
    public enum Failure: Error {
        case invalidImage
        case encodingFailed
    }

    public static func prepare(_ image: UIImage) throws(Failure) -> (mainImage: Photo, thumbnail: Photo) {
        guard image.size.width > 0, image.size.height > 0 else { throw .invalidImage }

        let mainImage = try jpeg(from: image, maxPixels: 2048, quality: 0.8)
        let thumbnail = try jpeg(from: image, maxPixels: 512, quality: 0.7)
        return (mainImage, thumbnail)
    }

    private static func jpeg(from image: UIImage, maxPixels: CGFloat, quality: CGFloat) throws(Failure) -> Photo {
        let resized = resizedImage(image, maxPixels: maxPixels)
        guard let data = resized.jpegData(compressionQuality: quality), let photo = Photo(data: data) else {
            throw .encodingFailed
        }
        return photo
    }

    private static func resizedImage(_ image: UIImage, maxPixels: CGFloat) -> UIImage {
        let scale = min(image.scale, maxPixels / max(image.size.width, image.size.height))
        if scale == image.scale && image.imageOrientation == .up { return image }

        let size = CGSize(width: max(1, (image.size.width * scale).rounded()),
                          height: max(1, (image.size.height * scale).rounded()))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
