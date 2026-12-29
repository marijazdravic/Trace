//
//  Leaving.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 29.12.2026..
//

enum Leaving: Equatable {
    case open
    case goingHome
    case homeFailed
    case confirmingDiscard(UnsavedContent)
    case closed

    enum Event {
        case homePressed
        case tryAgainPressed
        case discardPressed
        case discardCancelled
        case discardConfirmed(UnsavedContent)
        case textEdited
        case photoAdded
        case saveStatusChanged
    }

    enum Effect {
        case saveText
        case retryPhoto
        case discardText
        case discardPhoto
        case close
    }

    mutating func reduce(_ event: Event, status: SaveStatus) -> [Effect] {
        switch (self, event) {
        case (.closed, _):
            return []
        case (_, .homePressed), (.homeFailed, .tryAgainPressed):
            self = .goingHome
            return [.saveText, .retryPhoto]
        case (_, .tryAgainPressed):
            return [.saveText, .retryPhoto]
        case (_, .discardPressed):
            self = status.contentToDiscard.map(Leaving.confirmingDiscard) ?? self
            return []
        case let (_, .discardConfirmed(content)):
            self = .goingHome
            return content.discarding
        case (.confirmingDiscard, .discardCancelled), (.homeFailed, .textEdited), (_, .photoAdded):
            self = .open
            return []
        case (.goingHome, .saveStatusChanged):
            return continueHome(with: status)
        case (_, .discardCancelled), (_, .textEdited), (_, .saveStatusChanged):
            return []
        }
    }

    private mutating func continueHome(with status: SaveStatus) -> [Effect] {
        switch (status.photo, status.text) {
        case (_, .unsaved):
            return [.saveText]
        case (_, .saveFailed), (.saveFailed, _), (.removalFailed, _):
            self = .homeFailed
            return []
        case (.saving, .saved):
            return []
        case (.saved, .saved):
            self = .closed
            return [.close]
        }
    }
}

private extension UnsavedContent {
    var discarding: [Leaving.Effect] {
        switch self {
        case .photo: [.discardPhoto]
        case .photoAndText: [.discardText, .discardPhoto]
        case .text: [.discardText]
        }
    }
}
