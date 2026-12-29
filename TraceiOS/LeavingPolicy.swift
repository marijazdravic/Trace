//
//  LeavingPolicy.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

enum LeavingPolicy {
    enum Step {
        case saveText
        case stayOpen
        case wait
        case close
    }

    static func nextStep(for status: SaveStatus) -> Step {
        switch (status.photo, status.text) {
        case (_, .unsaved): .saveText
        case (_, .saveFailed), (.saveFailed, _), (.removalFailed, _): .stayOpen
        case (.saving, .saved): .wait
        case (.saved, .saved): .close
        }
    }
}
