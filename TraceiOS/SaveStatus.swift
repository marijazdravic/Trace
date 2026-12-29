//
//  SaveStatus.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

struct SaveStatus: Equatable {
    enum Photo: Int, Comparable {
        case saved
        case saving
        case removalFailed
        case saveFailed

        static func < (lhs: Self, rhs: Self) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    enum Text {
        case saved
        case unsaved
        case saveFailed
    }

    let photo: Photo
    let text: Text

    init(photos: [Photo], text: Text) {
        self.photo = photos.max() ?? .saved
        self.text = text
    }

    var error: TracePersistenceFailureMessage? {
        switch (photo, text) {
        case (.saveFailed, _): .photoSave
        case (.removalFailed, _): .photoRemoval
        case (_, .saveFailed): .textSave
        case (.saved, _), (.saving, _): nil
        }
    }

    var contentToDiscard: UnsavedContent? {
        switch (photo, text) {
        case (.saveFailed, .saveFailed): .photoAndText
        case (.saveFailed, _): .photo
        case (.saved, .saveFailed): .text
        case (.saved, _), (.saving, _), (.removalFailed, _): nil
        }
    }
}
