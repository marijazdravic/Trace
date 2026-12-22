//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI
import TraceCore

@MainActor
@Observable
public final class TraceViewModel<PreparedPhoto: Sendable> {
    private static var saveErrorMessage: String { "Could not save the photo." }
    private static var removalErrorMessage: String { "Could not remove the photo." }
    private static var textSaveErrorMessage: String { "Could not save the text." }
    private static var discardPhotoTitle: String { "Discard Photo" }
    private static var discardChangesTitle: String { "Discard Changes" }
    private static var unsavedPhotoWarning: String { "The photo will be lost." }
    private static var unsavedPhotoAndTextWarning: String { "The photo and your text will be lost." }
    private static var unsavedTextWarning: String { "Your text changes will be lost." }
    private static var unsavedNewPhotoWarning: String { "The new photo will be lost." }
    private static var unsavedNewPhotoAndTextWarning: String { "The new photo and your text changes will be lost." }

    private let firstPhoto: PhotoSave<PreparedPhoto>
    private var additionalPhotos = [PhotoSave<PreparedPhoto>]()
    @ObservationIgnored private let autosave: DraftAutosave
    private let onAddPhoto: () -> Void
    private let onClose: () -> Void
    private var isClosed = false
    private var hasTextSaveFailed = false
    private var isHomeRequested = false
    var isConfirmingLeave = false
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
        isHomeRequested && errorMessage == nil
    }

    var canLeave: Bool {
        guard !isClosed else { return false }
        let unsavedPhotos = photos.filter { !$0.isSaved }
        guard unsavedPhotos.isEmpty else {
            return unsavedPhotos.allSatisfy(\.hasSaveFailed)
        }
        return hasTextSaveFailed
    }

    var discardTitle: String {
        photos.allSatisfy(\.isSaved) ? Self.discardChangesTitle : Self.discardPhotoTitle
    }

    var discardConfirmationTitle: String {
        discardTitle + "?"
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
        isHomeRequested = false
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
        isHomeRequested = true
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
        isConfirmingLeave = canLeave
    }

    func stay() {
        isConfirmingLeave = false
        isHomeRequested = false
    }

    func leaveWithoutSaving() {
        isConfirmingLeave = false
        guard canLeave else { return }
        if let failedPhoto = photos.first(where: \.hasSaveFailed) {
            failedPhoto.discard()
        } else {
            close()
        }
    }

    private func firstPhotoDidSave() {
        if isHomeRequested {
            continueGoingHome()
        } else {
            autosave.persistChanges(text)
        }
    }

    private func retryTextSave() {
        if isHomeRequested {
            continueGoingHome()
        } else {
            saveTextReportingFailure()
        }
    }

    private func continueGoingHome() {
        guard isHomeRequested, !isClosed else { return }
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
        isClosed = true
        autosave.cancelPendingSave()
        onClose()
    }

    private func textDidChange() {
        guard canSaveText else { return }
        autosave.textDidChange(text)
    }
}
