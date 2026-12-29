//
//  LeavingPolicy.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

enum LeavingPolicy {
    enum PhotosStatus {
        case saved
        case inProgress
        case failed
    }

    enum TextStatus {
        case saved
        case unsaved
        case waitingForPhoto
        case saveFailed
    }

    enum Step {
        case saveText
        case stayOpen
        case wait
        case close
    }

    static func nextStep(photos: PhotosStatus, text: TextStatus) -> Step {
        switch (photos, text) {
        case (_, .unsaved): .saveText
        case (_, .saveFailed), (.failed, _): .stayOpen
        case (.inProgress, _), (.saved, .waitingForPhoto): .wait
        case (.saved, .saved): .close
        }
    }
}
