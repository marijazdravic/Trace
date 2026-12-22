//
//  SharedTestHelpers.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Foundation
import UIKit

func anyNSError() -> NSError {
    NSError(domain: "any error", code: 0)
}

func anyImage() -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: 4, height: 3), format: format).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 4, height: 3))
    }
}
