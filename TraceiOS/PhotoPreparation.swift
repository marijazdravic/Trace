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
        case failed
    }

    public static func mainImage(from image: UIImage) throws(Failure) -> Photo {
        let scale = 2048 / max(image.size.width, image.size.height)
        let size = CGSize(width: (image.size.width * scale).rounded(),
                          height: (image.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }

        guard let data = resized.jpegData(compressionQuality: 0.8), let photo = Photo(data: data) else {
            throw .failed
        }
        return photo
    }
}
