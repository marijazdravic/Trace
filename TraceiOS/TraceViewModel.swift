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

    private let firstPhoto: PhotoSave
    private var additionalPhotos = [PhotoSave]()
    private let autosave: TextAutosave
    private let onAddPhoto: () -> Void
    private let onClose: () -> Void
    private var screenState = ScreenState.open
    var text = "" {
        didSet { textDidChange() }
    }

    var photos: [PhotoSave] {
        [firstPhoto] + additionalPhotos
    }

    var error: TraceError? {
        guard !isClosed else { return nil }
        return switch (failedPhoto?.failure, autosave.hasSaveFailed) {
        case (.save, _): .photoSave
        case (.removal, _): .photoRemoval
        case (nil, true): .textSave
        case (nil, false): nil
        }
    }

    var isWaitingToGoHome: Bool {
        screenState == .goingHome
    }

    var isConfirmingLeave: Bool {
        get { confirmedContent != nil }
        set { if !newValue { stay() } }
    }

    var contentToDiscard: UnsavedContent? {
        confirmedContent ?? unsavedContent
    }

    private var confirmedContent: UnsavedContent? {
        guard case let .confirmingLeave(content) = screenState else { return nil }
        return content
    }

    private var unsavedContent: UnsavedContent? {
        guard !isClosed else { return nil }
        if firstPhoto.failure == .save {
            return TextContent(text) == nil ? .photo : .photoAndText
        }
        if additionalPhotos.contains(where: { $0.failure == .save }) {
            return autosave.hasUnsavedChanges(text) ? .newPhotoAndText : .newPhoto
        }
        guard !hasUnsavedPhoto else { return nil }
        return autosave.hasSaveFailed ? .text : nil
    }

    var canAddPhoto: Bool {
        photos.allSatisfy(\.isSaved) && !isClosed
    }

    private var isClosed: Bool {
        screenState == .closed
    }

    private var hasUnsavedPhoto: Bool {
        photos.contains { !$0.isSaved }
    }

    private var failedPhoto: PhotoSave? {
        photos.first { $0.failure != nil }
    }

    private var photosStatus: LeavingPolicy.PhotosStatus {
        guard failedPhoto == nil else { return .failed }
        return hasUnsavedPhoto ? .inProgress : .saved
    }

    private var textStatus: LeavingPolicy.TextStatus {
        guard firstPhoto.isSaved else { return .waitingForPhoto }
        guard !autosave.hasSaveFailed else { return .saveFailed }
        return autosave.hasUnsavedChanges(text) ? .unsaved : .saved
    }

    private var canSaveText: Bool {
        firstPhoto.isSaved && !isClosed
    }

    public init(
        firstPhoto: PhotoSave,
        autosave: TextAutosave,
        onAddPhoto: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        self.firstPhoto = firstPhoto
        self.autosave = autosave
        self.onAddPhoto = onAddPhoto
        self.onClose = onClose
    }

    func startSaving() {
        firstPhoto.start(
            onSaved: { [weak self] in self?.firstPhotoDidSave() },
            onFailed: { [weak self] in self?.continueGoingHome() },
            onDiscarded: { [weak self] in self?.close() }
        )
    }

    public func addPhoto(_ photo: PhotoSave) {
        guard canAddPhoto else { return }
        screenState = .open
        additionalPhotos.append(photo)
        photo.start(
            onSaved: { [weak self] in self?.continueGoingHome() },
            onFailed: { [weak self] in self?.continueGoingHome() },
            onDiscarded: { [weak self] in self?.close() }
        )
    }

    func tryAgain() {
        guard !isClosed else { return }
        guard screenState != .homeFailed else { return goHome() }
        if let failedPhoto {
            failedPhoto.tryAgain()
        } else if canSaveText && autosave.hasSaveFailed {
            autosave.saveChanges(text)
        }
    }

    func goHome() {
        guard !isClosed else { return }
        screenState = .goingHome
        if canSaveText {
            autosave.saveChanges(text)
        }
        failedPhoto?.tryAgain()
        continueGoingHome()
    }

    func persistTextChanges() {
        guard canSaveText else { return }
        autosave.persistChanges(text)
    }

    func requestPhoto() {
        guard canAddPhoto else { return }
        onAddPhoto()
    }

    func requestLeave() {
        guard let unsavedContent else { return }
        screenState = .confirmingLeave(unsavedContent)
    }

    func stay() {
        guard isConfirmingLeave else { return }
        screenState = .open
    }

    func leaveWithoutSaving() {
        stay()
        guard !isClosed else { return }
        if let failedPhoto {
            failedPhoto.discard()
        } else if !hasUnsavedPhoto {
            close()
        }
    }

    private func firstPhotoDidSave() {
        if screenState == .goingHome {
            continueGoingHome()
        } else {
            autosave.persistChanges(text)
        }
    }

    private func continueGoingHome() {
        guard screenState == .goingHome else { return }
        switch LeavingPolicy.nextStep(photos: photosStatus, text: textStatus) {
        case .saveText:
            autosave.saveChanges(text)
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

    private func textDidChange() {
        cancelFailedHome()
        guard canSaveText else { return }
        autosave.textDidChange(text)
    }

    private func cancelFailedHome() {
        guard screenState == .homeFailed else { return }
        screenState = .open
    }
}
