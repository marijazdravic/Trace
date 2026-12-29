//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI
import TraceCore

@Observable
public final class TraceViewModel {
    private enum ScreenState: Equatable {
        case open
        case goingHome
        case homeFailed
        case confirmingLeave(UnsavedContent)
        case closed
    }

    private(set) var photos: [PhotoSave]
    private let autosave: TextAutosave
    private let onAddPhoto: () -> Void
    private let onClose: () -> Void
    private var screenState = ScreenState.open

    var text: String {
        get { autosave.text }
        set {
            guard !isClosed else { return }
            cancelFailedHome()
            autosave.text = newValue
        }
    }

    var error: TraceError? {
        isClosed ? nil : status.error
    }

    var isWaitingToGoHome: Bool {
        screenState == .goingHome
    }

    var isConfirmingLeave: Bool {
        get { confirmedContent != nil }
        set { if !newValue { stay() } }
    }

    var contentToDiscard: UnsavedContent? {
        confirmedContent ?? (isClosed ? nil : status.contentToDiscard)
    }

    private var confirmedContent: UnsavedContent? {
        guard case let .confirmingLeave(content) = screenState else { return nil }
        return content
    }

    var canAddPhoto: Bool {
        status.photo == .saved && !isClosed
    }

    private var isClosed: Bool {
        screenState == .closed
    }

    private var failedPhoto: PhotoSave? {
        photos.first { $0.status == .saveFailed || $0.status == .removalFailed }
    }

    private var status: SaveStatus {
        SaveStatus(photos: photos.map(\.status), text: autosave.status)
    }

    public init(
        firstPhoto: PhotoSave,
        autosave: TextAutosave,
        onAddPhoto: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.photos = [firstPhoto]
        self.autosave = autosave
        self.onAddPhoto = onAddPhoto
        self.onClose = onClose
    }

    func startSaving() {
        photos.forEach(start)
    }

    public func addPhoto(_ photo: PhotoSave) {
        guard canAddPhoto else { return }
        screenState = .open
        photos.append(photo)
        start(photo)
    }

    private func start(_ photo: PhotoSave) {
        photo.start(
            onSaved: { [weak self] in self?.continueGoingHome() },
            onFailed: { [weak self] in self?.continueGoingHome() },
            onDiscarded: { [weak self] in self?.photoWasDiscarded() }
        )
    }

    func tryAgain() {
        guard !isClosed else { return }
        guard screenState != .homeFailed else { return goHome() }
        if let failedPhoto {
            failedPhoto.tryAgain()
        } else {
            autosave.saveChanges()
        }
    }

    func goHome() {
        guard !isClosed else { return }
        screenState = .goingHome
        autosave.saveChanges()
        failedPhoto?.tryAgain()
        continueGoingHome()
    }

    func persistTextChanges() {
        guard !isClosed else { return }
        autosave.persistChanges()
    }

    func requestPhoto() {
        guard canAddPhoto else { return }
        onAddPhoto()
    }

    func requestLeave() {
        guard !isClosed, let content = status.contentToDiscard else { return }
        screenState = .confirmingLeave(content)
    }

    func stay() {
        guard isConfirmingLeave else { return }
        screenState = .open
    }

    func leaveWithoutSaving(_ content: UnsavedContent) {
        guard !isClosed else { return }
        screenState = .goingHome
        if content != .photo {
            autosave.discardChanges()
        }
        failedPhoto?.discard()
        continueGoingHome()
    }

    private func photoWasDiscarded() {
        photos.removeAll(where: \.isDiscarded)
        continueGoingHome()
    }

    private func continueGoingHome() {
        guard screenState == .goingHome else { return }
        switch LeavingPolicy.nextStep(for: status) {
        case .saveText:
            autosave.saveChanges()
            continueGoingHome()
        case .stayOpen:
            screenState = .homeFailed
        case .wait:
            break
        case .close:
            close()
        }
    }

    private func close() {
        screenState = .closed
        autosave.cancelPendingSave()
        onClose()
    }

    private func cancelFailedHome() {
        guard screenState == .homeFailed else { return }
        screenState = .open
    }
}
