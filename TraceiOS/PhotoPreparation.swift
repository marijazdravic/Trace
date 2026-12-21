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

    public static func mainImage(from image: UIImage) throws(Failure) -> Photo {
        guard image.size.width > 0, image.size.height > 0 else { throw .invalidImage }

        let resized = resizedImage(image)
        guard let data = resized.jpegData(compressionQuality: 0.8), let photo = Photo(data: data) else {
            throw .encodingFailed
        }
        return photo
    }

    private static func resizedImage(_ image: UIImage) -> UIImage {
        let scale = min(image.scale, 2048 / max(image.size.width, image.size.height))
        if scale == image.scale && image.imageOrientation == .up { return image }

        let size = CGSize(width: (image.size.width * scale).rounded(),
                          height: (image.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
