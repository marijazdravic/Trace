//
//  TraceScreenExitState.swift
//  TraceCore
//
//  Created by Marija Zdravic on 29.12.2026..
//

enum TraceScreenExitState: Equatable {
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

    typealias Transition = (state: TraceScreenExitState, effects: [Effect])

    func transition(after event: Event, status: SaveStatus) -> Transition {
        switch (self, event) {
        case (.closed, _):
            (self, [])
        case (_, .homePressed), (.homeFailed, .tryAgainPressed):
            (.goingHome, [.saveText, .retryPhoto])
        case (_, .tryAgainPressed):
            (self, [.saveText, .retryPhoto])
        case (_, .discardPressed):
            (status.contentToDiscard.map(TraceScreenExitState.confirmingDiscard) ?? self, [])
        case let (_, .discardConfirmed(content)):
            (.goingHome, content.discarding)
        case (.confirmingDiscard, .discardCancelled), (.homeFailed, .textEdited), (_, .photoAdded):
            (.open, [])
        case (.goingHome, .saveStatusChanged):
            transitionWhileGoingHome(with: status)
        case (_, .discardCancelled), (_, .textEdited), (_, .saveStatusChanged):
            (self, [])
        }
    }

    private func transitionWhileGoingHome(with status: SaveStatus) -> Transition {
        switch (status.photo, status.text) {
        case (_, .unsaved):
            (self, [.saveText])
        case (_, .saveFailed), (.saveFailed, _), (.removalFailed, _):
            (.homeFailed, [])
        case (.saving, .saved):
            (self, [])
        case (.saved, .saved):
            (.closed, [.close])
        }
    }
}

private extension UnsavedContent {
    var discarding: [TraceScreenExitState.Effect] {
        switch self {
        case .photo: [.discardPhoto]
        case .photoAndText: [.discardText, .discardPhoto]
        case .text: [.discardText]
        }
    }
}
