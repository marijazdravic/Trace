//
//  UnsavedContent.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

enum UnsavedContent {
    case photo
    case photoAndText
    case newPhoto
    case newPhotoAndText
    case text

    var includesPhoto: Bool {
        self != .text
    }
}
