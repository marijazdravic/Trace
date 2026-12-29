//
//  TraceMessages.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

import SwiftUI

enum TraceError {
    case photoSave
    case photoRemoval
    case textSave

    var message: LocalizedStringKey {
        switch self {
        case .photoSave: "Could not save the photo."
        case .photoRemoval: "Could not remove the photo."
        case .textSave: "Could not save the text."
        }
    }
}

extension UnsavedContent {
    var discardButtonTitle: LocalizedStringKey {
        self == .text ? "Discard Changes" : "Discard Photo"
    }

    var confirmationTitle: LocalizedStringKey {
        self == .text ? "Discard Changes?" : "Discard Photo?"
    }

    var warning: LocalizedStringKey {
        switch self {
        case .photo: "The photo will be lost."
        case .photoAndText: "The photo and your text will be lost."
        case .newPhoto: "The new photo will be lost."
        case .newPhotoAndText: "The new photo and your text changes will be lost."
        case .text: "Your text changes will be lost."
        }
    }
}
