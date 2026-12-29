//
//  TraceMessages.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Foundation

enum TracePersistenceFailureMessage {
    case photoSave
    case photoRemoval
    case textSave

    var message: LocalizedStringResource {
        switch self {
        case .photoSave: .photoSaveFailure
        case .photoRemoval: .photoRemovalFailure
        case .textSave: .textSaveFailure
        }
    }
}

extension UnsavedContent {
    var discardButtonTitle: LocalizedStringResource {
        self == .text ? .discardChanges : .discardPhoto
    }

    var confirmationTitle: LocalizedStringResource {
        self == .text ? .discardChangesTitle : .discardPhotoTitle
    }

    var warning: LocalizedStringResource {
        switch self {
        case .photo: .unsavedPhotoWarning
        case .photoAndText: .unsavedPhotoAndTextWarning
        case .text: .unsavedTextWarning
        }
    }
}
