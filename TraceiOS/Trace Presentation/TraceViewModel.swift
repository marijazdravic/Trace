//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Observation
import TraceCore

@MainActor
@Observable
public final class TraceViewModel<Image> {
    public private(set) var photos: [PhotoSave<Image>]
    private let autosave: TextAutosave
    private let onAddPhoto: () -> Void
    private let onClose: () -> Void
    private var exitState = TraceScreenExitState.open

    public var text: String {
        get { autosave.text }
        set {
            guard !isClosed else { return }
            autosave.text = newValue
            send(.textEdited)
        }
    }

    public var error: TracePersistenceFailureMessage? {
        isClosed ? nil : status.error
    }

    public var isWaitingToGoHome: Bool {
        exitState == .goingHome
    }

    public var isConfirmingDiscard: Bool {
        get { confirmedContent != nil }
        set { if !newValue { discardCancelled() } }
    }

    public var contentToDiscard: UnsavedContent? {
        confirmedContent ?? (isClosed ? nil : status.contentToDiscard)
    }

    private var confirmedContent: UnsavedContent? {
        guard case let .confirmingDiscard(content) = exitState else { return nil }
        return content
    }

    public var canAddPhoto: Bool {
        status.photo == .saved && !isClosed
    }

    private var isClosed: Bool {
        exitState == .closed
    }

    private var failedPhoto: PhotoSave<Image>? {
        photos.first { $0.status == .saveFailed || $0.status == .removalFailed }
    }

    private var status: SaveStatus {
        SaveStatus(photos: photos.map(\.status), text: autosave.status)
    }

    public init(
        firstPhoto: PhotoSave<Image>,
        autosave: TextAutosave,
        onAddPhoto: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.photos = [firstPhoto]
        self.autosave = autosave
        self.onAddPhoto = onAddPhoto
        self.onClose = onClose
    }

    public func startSaving() {
        photos.forEach(start)
    }

    public func addPhoto(_ photo: PhotoSave<Image>) {
        guard canAddPhoto else { return }
        send(.photoAdded)
        photos.append(photo)
        start(photo)
    }

    private func start(_ photo: PhotoSave<Image>) {
        photo.start { [weak self] in self?.photoDidFinish() }
    }

    private func photoDidFinish() {
        photos.removeAll(where: \.isDiscarded)
        send(.saveStatusChanged)
    }

    public func goHome() {
        send(.homePressed)
    }

    public func tryAgain() {
        send(.tryAgainPressed)
    }

    public func discardPressed() {
        send(.discardPressed)
    }

    public func discardCancelled() {
        send(.discardCancelled)
    }

    public func discardConfirmed(_ content: UnsavedContent) {
        send(.discardConfirmed(content))
    }

    public func persistTextChanges() {
        guard !isClosed else { return }
        autosave.persistChanges()
    }

    public func requestPhoto() {
        guard canAddPhoto else { return }
        onAddPhoto()
    }

    private func send(_ event: TraceScreenExitState.Event) {
        let transition = exitState.transition(after: event, status: status)
        exitState = transition.state
        guard !transition.effects.isEmpty else { return }
        transition.effects.forEach(run)
        send(.saveStatusChanged)
    }

    private func run(_ effect: TraceScreenExitState.Effect) {
        switch effect {
        case .saveText:
            autosave.saveChanges()
        case .retryPhoto:
            failedPhoto?.tryAgain()
        case .discardText:
            autosave.discardChanges()
        case .discardPhoto:
            failedPhoto?.discard()
        case .close:
            onClose()
        }
    }
}
