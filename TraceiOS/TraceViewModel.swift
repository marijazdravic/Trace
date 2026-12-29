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
    private enum ScreenState {
        case open
        case goingHome
        case homeFailed
        case confirmingLeave
        case closed
    }

    private static var saveErrorMessage: String { "Could not save the photo." }
    private static var removalErrorMessage: String { "Could not remove the photo." }
    private static var textSaveErrorMessage: String { "Could not save the text." }
    private static var unsavedPhotoWarning: String { "The photo will be lost." }
    private static var unsavedPhotoAndTextWarning: String { "The photo and your text will be lost." }
    private static var unsavedTextWarning: String { "Your text changes will be lost." }
    private static var unsavedNewPhotoWarning: String { "The new photo will be lost." }
    private static var unsavedNewPhotoAndTextWarning: String { "The new photo and your text changes will be lost." }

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

    var errorMessage: String? {
        guard !isClosed else { return nil }
        if photos.contains(where: \.hasSaveFailed) {
            return Self.saveErrorMessage
        }
        if photos.contains(where: \.hasRemovalFailed) {
            return Self.removalErrorMessage
        }
        return autosave.hasSaveFailed ? Self.textSaveErrorMessage : nil
    }

    var isWaitingToGoHome: Bool {
        screenState == .goingHome && errorMessage == nil
    }

    var isConfirmingLeave: Bool {
        get { screenState == .confirmingLeave }
        set { if !newValue { stay() } }
    }

    var canLeave: Bool {
        guard !isClosed else { return false }
        let unsavedPhotos = photos.filter { !$0.isSaved }
        guard unsavedPhotos.isEmpty else {
            return unsavedPhotos.allSatisfy(\.hasSaveFailed)
        }
        return autosave.hasSaveFailed
    }

    var hasUnsavedPhoto: Bool {
        photos.contains { !$0.isSaved }
    }

    var leaveWarning: String {
        guard firstPhoto.isSaved else {
            return TextContent(text) == nil ? Self.unsavedPhotoWarning : Self.unsavedPhotoAndTextWarning
        }
        if additionalPhotos.contains(where: \.hasSaveFailed) {
            return autosave.hasUnsavedChanges(text) ? Self.unsavedNewPhotoAndTextWarning : Self.unsavedNewPhotoWarning
        }
        return Self.unsavedTextWarning
    }

    var canAddPhoto: Bool {
        photos.allSatisfy(\.isSaved) && !isClosed
    }

    private var isClosed: Bool {
        screenState == .closed
    }

    private var failedPhoto: PhotoSave? {
        photos.first { $0.hasSaveFailed || $0.hasRemovalFailed }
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
            onDiscarded: { [weak self] in self?.close() }
        )
    }

    public func addPhoto(_ photo: PhotoSave) {
        guard canAddPhoto else { return }
        screenState = .open
        additionalPhotos.append(photo)
        photo.start(
            onSaved: { [weak self] in self?.continueGoingHome() },
            onDiscarded: { [weak self] in self?.close() }
        )
    }

    func tryAgain() {
        guard !isClosed else { return }
        resumeFailedHome()
        if let failedPhoto {
            failedPhoto.tryAgain()
        } else if canSaveText && autosave.hasSaveFailed {
            retryTextSave()
        }
    }

    func goHome() {
        guard !isClosed else { return }
        screenState = .goingHome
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
        guard canLeave else { return }
        screenState = .confirmingLeave
    }

    func stay() {
        guard screenState == .confirmingLeave else { return }
        screenState = .open
    }

    func leaveWithoutSaving() {
        stay()
        guard canLeave else { return }
        if let failedPhoto = photos.first(where: \.hasSaveFailed) {
            failedPhoto.discard()
        } else {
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

    private func retryTextSave() {
        if screenState == .goingHome {
            continueGoingHome()
        } else {
            autosave.saveChanges(text)
        }
    }

    private func continueGoingHome() {
        guard screenState == .goingHome else { return }
        if firstPhoto.isSaved {
            autosave.saveChanges(text)
        }
        guard !autosave.hasSaveFailed else {
            screenState = .homeFailed
            return
        }
        guard photos.allSatisfy(\.isSaved) else { return }
        close()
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

    private func resumeFailedHome() {
        guard screenState == .homeFailed else { return }
        screenState = .goingHome
    }

    private func cancelFailedHome() {
        let hasPhotoFailedOnTheWayHome = screenState == .goingHome && errorMessage != nil
        guard screenState == .homeFailed || hasPhotoFailedOnTheWayHome else { return }
        screenState = .open
    }
}
