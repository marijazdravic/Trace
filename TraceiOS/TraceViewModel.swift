//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI
import TraceCore

@Observable
public final class TraceViewModel<PreparedPhoto: Sendable> {
    private enum ScreenState {
        case open
        case goingHome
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

    private let firstPhoto: PhotoSave<PreparedPhoto>
    private var additionalPhotos = [PhotoSave<PreparedPhoto>]()
    private let autosave: DraftAutosave
    private let onAddPhoto: () -> Void
    private let onClose: () -> Void
    private var screenState = ScreenState.open
    private var hasTextSaveFailed = false
    var text = "" {
        didSet { textDidChange() }
    }

    var photos: [PhotoSave<PreparedPhoto>] {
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
        return hasTextSaveFailed ? Self.textSaveErrorMessage : nil
    }

    var isWaitingToGoHome: Bool {
        screenState == .goingHome && errorMessage == nil
    }

    var isConfirmingLeave: Bool {
        get { screenState == .confirmingLeave }
        set {
            guard !newValue else { return requestLeave() }
            stay()
        }
    }

    var canLeave: Bool {
        guard !isClosed else { return false }
        let unsavedPhotos = photos.filter { !$0.isSaved }
        guard unsavedPhotos.isEmpty else {
            return unsavedPhotos.allSatisfy(\.hasSaveFailed)
        }
        return hasTextSaveFailed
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

    private var failedPhoto: PhotoSave<PreparedPhoto>? {
        photos.first { $0.hasSaveFailed || $0.hasRemovalFailed }
    }

    private var canSaveText: Bool {
        firstPhoto.isSaved && !isClosed
    }

    public init(
        firstPhoto: PhotoSave<PreparedPhoto>,
        autosave: DraftAutosave,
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

    public func addPhoto(_ photo: PhotoSave<PreparedPhoto>) {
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
        if let failedPhoto {
            failedPhoto.tryAgain()
        } else if canSaveText && hasTextSaveFailed {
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
        guard canLeave else { return }
        screenState = .open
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
            saveTextReportingFailure()
        }
    }

    private func continueGoingHome() {
        guard screenState == .goingHome else { return }
        if firstPhoto.isSaved {
            saveTextReportingFailure()
        }
        guard !hasTextSaveFailed, photos.allSatisfy(\.isSaved) else { return }
        close()
    }

    private func saveTextReportingFailure() {
        do {
            try autosave.saveChanges(text)
            hasTextSaveFailed = false
        } catch {
            hasTextSaveFailed = true
        }
    }

    private func close() {
        screenState = .closed
        autosave.cancelPendingSave()
        onClose()
    }

    private func textDidChange() {
        guard canSaveText else { return }
        autosave.textDidChange(text)
    }
}
