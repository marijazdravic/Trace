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
    public typealias Completion<Value> = @MainActor (Result<Value, Error>) -> Void

    private enum State {
        case notStarted
        case preparing
        case preparationFailed
        case savingTrace(PreparedPhoto)
        case traceSaveFailed(PreparedPhoto)
        case savingPhoto(PreparedPhoto)
        case photoSaveFailed(PreparedPhoto)
        case saved
        case removingPhotoBlock
        case photoBlockRemovalFailed
        case closed
    }

    private static var saveErrorMessage: String { "Could not save the photo." }
    private static var removalErrorMessage: String { "Could not remove the photo." }
    private static var textSaveErrorMessage: String { "Could not save the text." }
    private static var unsavedPhotoWarning: String { "The photo will be lost." }
    private static var unsavedPhotoAndTextWarning: String { "The photo and your text will be lost." }
    private static var unsavedTextWarning: String { "Your text changes will be lost." }

    let capturedImage: Image
    private let prepare: (@escaping Completion<PreparedPhoto>) -> Void
    private let saveTrace: (@escaping Completion<Void>) -> Void
    private let savePhoto: (PreparedPhoto, @escaping Completion<Void>) -> Void
    private let removePhotoBlock: (@escaping Completion<Void>) -> Void
    @ObservationIgnored private let autosave: DraftAutosave
    private let onClose: () -> Void
    private var state = State.notStarted
    private var hasTextSaveFailed = false
    private var isHomeRequested = false
    var isConfirmingLeave = false
    var text = "" {
        didSet { textDidChange() }
    }

    var errorMessage: String? {
        switch state {
        case .preparationFailed, .traceSaveFailed, .photoSaveFailed:
            Self.saveErrorMessage
        case .photoBlockRemovalFailed:
            Self.removalErrorMessage
        case .saved:
            hasTextSaveFailed ? Self.textSaveErrorMessage : nil
        case .notStarted, .preparing, .savingTrace, .savingPhoto, .removingPhotoBlock, .closed:
            nil
        }
    }

    var isWaitingToGoHome: Bool {
        isHomeRequested && errorMessage == nil
    }

    var canLeave: Bool {
        switch state {
        case .preparationFailed, .traceSaveFailed, .photoSaveFailed:
            true
        case .saved:
            hasTextSaveFailed
        case .notStarted, .preparing, .savingTrace, .savingPhoto, .removingPhotoBlock, .photoBlockRemovalFailed, .closed:
            false
        }
    }

    var leaveWarning: String {
        if case .saved = state {
            return Self.unsavedTextWarning
        }
        return TextContent(text) == nil ? Self.unsavedPhotoWarning : Self.unsavedPhotoAndTextWarning
    }

    public init(
        capturedImage: Image,
        prepare: @escaping (@escaping Completion<PreparedPhoto>) -> Void,
        saveTrace: @escaping (@escaping Completion<Void>) -> Void,
        savePhoto: @escaping (PreparedPhoto, @escaping Completion<Void>) -> Void,
        removePhotoBlock: @escaping (@escaping Completion<Void>) -> Void,
        addText: @escaping (TextContent) throws -> Void,
        replaceText: @escaping (TextContent) throws -> Void,
        removeText: @escaping () throws -> Void,
        schedule: @escaping ScheduleDraftSave,
        currentTime: @escaping () -> ContinuousClock.Instant,
        onClose: @escaping () -> Void
    ) {
        self.capturedImage = capturedImage
        self.prepare = prepare
        self.saveTrace = saveTrace
        self.savePhoto = savePhoto
        self.removePhotoBlock = removePhotoBlock
        let textBlock = TextBlockOperations(addText: addText, replaceText: replaceText, removeText: removeText)
        self.autosave = DraftAutosave(
            initialText: "",
            save: textBlock.save,
            discard: textBlock.remove,
            schedule: schedule,
            currentTime: currentTime
        )
        self.onClose = onClose
    }

    func startSaving() {
        guard case .notStarted = state else { return }
        startPreparing()
    }

    func tryAgain() {
        switch state {
        case .preparationFailed:
            startPreparing()
        case let .traceSaveFailed(preparedPhoto):
            startSavingTrace(preparedPhoto)
        case let .photoSaveFailed(preparedPhoto):
            startSavingPhoto(preparedPhoto)
        case .photoBlockRemovalFailed:
            startRemovingPhotoBlock()
        case .saved where hasTextSaveFailed:
            saveTextThenGoHomeIfRequested()
        case .notStarted, .preparing, .savingTrace, .savingPhoto, .saved, .removingPhotoBlock, .closed:
            break
        }
    }

    func goHome() {
        isHomeRequested = true
        switch state {
        case .saved:
            saveTextThenGoHomeIfRequested()
        case .preparationFailed, .traceSaveFailed, .photoSaveFailed, .photoBlockRemovalFailed:
            tryAgain()
        case .notStarted, .preparing, .savingTrace, .savingPhoto, .removingPhotoBlock, .closed:
            break
        }
    }

    func persistTextChanges() {
        guard case .saved = state else { return }
        autosave.persistChanges(text)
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
        switch state {
        case .preparationFailed, .traceSaveFailed:
            close()
        case .photoSaveFailed:
            startRemovingPhotoBlock()
        case .saved where hasTextSaveFailed:
            close()
        case .notStarted, .preparing, .savingTrace, .savingPhoto, .saved, .removingPhotoBlock, .photoBlockRemovalFailed, .closed:
            break
        }
    }

    private func startRemovingPhotoBlock() {
        state = .removingPhotoBlock
        removePhotoBlock { [weak self] result in
            self?.photoBlockRemovalDidFinish(with: result)
        }
    }

    private func photoBlockRemovalDidFinish(with result: Result<Void, Error>) {
        switch result {
        case .success:
            close()
        case .failure:
            state = .photoBlockRemovalFailed
        }
    }

    private func saveTextThenGoHomeIfRequested() {
        do {
            try autosave.saveChanges(text)
        } catch {
            hasTextSaveFailed = true
            return
        }
        hasTextSaveFailed = false
        if isHomeRequested {
            close()
        }
    }

    private func close() {
        state = .closed
        autosave.cancelPendingSave()
        onClose()
    }

    private func startPreparing() {
        state = .preparing
        prepare { [weak self] result in
            self?.preparationDidFinish(with: result)
        }
    }

    private func preparationDidFinish(with result: Result<PreparedPhoto, Error>) {
        switch result {
        case let .success(preparedPhoto):
            startSavingTrace(preparedPhoto)
        case .failure:
            state = .preparationFailed
        }
    }

    private func startSavingTrace(_ preparedPhoto: PreparedPhoto) {
        state = .savingTrace(preparedPhoto)
        saveTrace { [weak self] result in
            self?.traceSaveDidFinish(with: result, preparedPhoto: preparedPhoto)
        }
    }

    private func traceSaveDidFinish(with result: Result<Void, Error>, preparedPhoto: PreparedPhoto) {
        switch result {
        case .success:
            startSavingPhoto(preparedPhoto)
        case .failure:
            state = .traceSaveFailed(preparedPhoto)
        }
    }

    private func startSavingPhoto(_ preparedPhoto: PreparedPhoto) {
        state = .savingPhoto(preparedPhoto)
        savePhoto(preparedPhoto) { [weak self] result in
            self?.photoSaveDidFinish(with: result, preparedPhoto: preparedPhoto)
        }
    }

    private func photoSaveDidFinish(with result: Result<Void, Error>, preparedPhoto: PreparedPhoto) {
        switch result {
        case .success:
            state = .saved
            if isHomeRequested {
                saveTextThenGoHomeIfRequested()
            } else {
                autosave.persistChanges(text)
            }
        case .failure:
            state = .photoSaveFailed(preparedPhoto)
        }
    }

    private func textDidChange() {
        guard case .saved = state else { return }
        autosave.textDidChange(text)
    }
}
