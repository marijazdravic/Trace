//
//  TraceMessages.swift
//  TraceCore
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Foundation

public enum TracePersistenceFailureMessage: Sendable {
    case photoSave
    case photoRemoval
    case textSave

    public var message: LocalizedStringResource {
        switch self {
        case .photoSave: .photoSaveFailure
        case .photoRemoval: .photoRemovalFailure
        case .textSave: .textSaveFailure
        }
    }
}

extension UnsavedContent {
    public var discardButtonTitle: LocalizedStringResource {
        self == .text ? .discardChanges : .discardPhoto
    }

    public var confirmationTitle: LocalizedStringResource {
        self == .text ? .discardChangesTitle : .discardPhotoTitle
    }

    public var warning: LocalizedStringResource {
        switch self {
        case .photo: .unsavedPhotoWarning
        case .photoAndText: .unsavedPhotoAndTextWarning
        case .text: .unsavedTextWarning
        }
    }
}
