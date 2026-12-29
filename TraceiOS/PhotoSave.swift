//
//  PhotoSave.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 22.12.2026..
//

import SwiftUI

@MainActor
@Observable
public final class PhotoSave: Identifiable {
    public typealias Completion<Value> = @MainActor (Result<Value, Error>) -> Void

    private enum State {
        case notStarted
        case preparing
        case preparationFailed
        case savingBlock(PreparedPhoto)
        case blockSaveFailed(PreparedPhoto)
        case savingPhoto(PreparedPhoto)
        case photoSaveFailed(PreparedPhoto)
        case saved
        case removingBlock
        case blockRemovalFailed
        case discarded
    }

    let capturedImage: Image
    private let prepare: (@escaping Completion<PreparedPhoto>) -> Void
    private let saveBlock: (@escaping Completion<Void>) -> Void
    private let savePhoto: (PreparedPhoto, @escaping Completion<Void>) -> Void
    private let removeBlock: (@escaping Completion<Void>) -> Void
    @ObservationIgnored private var onSaved: (() -> Void)?
    @ObservationIgnored private var onFailed: (() -> Void)?
    @ObservationIgnored private var onDiscarded: (() -> Void)?
    private var state = State.notStarted

    public nonisolated var id: ObjectIdentifier {
        ObjectIdentifier(self)
    }

    var isSaved: Bool {
        guard case .saved = state else { return false }
        return true
    }

    var hasSaveFailed: Bool {
        switch state {
        case .preparationFailed, .blockSaveFailed, .photoSaveFailed:
            true
        case .notStarted, .preparing, .savingBlock, .savingPhoto, .saved, .removingBlock, .blockRemovalFailed, .discarded:
            false
        }
    }

    var hasRemovalFailed: Bool {
        guard case .blockRemovalFailed = state else { return false }
        return true
    }

    public init(
        capturedImage: Image,
        prepare: @escaping (@escaping Completion<PreparedPhoto>) -> Void,
        saveBlock: @escaping (@escaping Completion<Void>) -> Void,
        savePhoto: @escaping (PreparedPhoto, @escaping Completion<Void>) -> Void,
        removeBlock: @escaping (@escaping Completion<Void>) -> Void
    ) {
        self.capturedImage = capturedImage
        self.prepare = prepare
        self.saveBlock = saveBlock
        self.savePhoto = savePhoto
        self.removeBlock = removeBlock
    }

    func start(onSaved: @escaping () -> Void, onFailed: @escaping () -> Void, onDiscarded: @escaping () -> Void) {
        guard case .notStarted = state else { return }
        self.onSaved = onSaved
        self.onFailed = onFailed
        self.onDiscarded = onDiscarded
        startPreparing()
    }

    func tryAgain() {
        switch state {
        case .preparationFailed:
            startPreparing()
        case let .blockSaveFailed(preparedPhoto):
            startSavingBlock(preparedPhoto)
        case let .photoSaveFailed(preparedPhoto):
            startSavingPhoto(preparedPhoto)
        case .blockRemovalFailed:
            startRemovingBlock()
        case .notStarted, .preparing, .savingBlock, .savingPhoto, .saved, .removingBlock, .discarded:
            break
        }
    }

    func discard() {
        switch state {
        case .preparationFailed, .blockSaveFailed:
            finishDiscarding()
        case .photoSaveFailed:
            startRemovingBlock()
        case .notStarted, .preparing, .savingBlock, .savingPhoto, .saved, .removingBlock, .blockRemovalFailed, .discarded:
            break
        }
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
            startSavingBlock(preparedPhoto)
        case .failure:
            fail(with: .preparationFailed)
        }
    }

    private func startSavingBlock(_ preparedPhoto: PreparedPhoto) {
        state = .savingBlock(preparedPhoto)
        saveBlock { [weak self] result in
            self?.blockSaveDidFinish(with: result, preparedPhoto: preparedPhoto)
        }
    }

    private func blockSaveDidFinish(with result: Result<Void, Error>, preparedPhoto: PreparedPhoto) {
        switch result {
        case .success:
            startSavingPhoto(preparedPhoto)
        case .failure:
            fail(with: .blockSaveFailed(preparedPhoto))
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
            onSaved?()
        case .failure:
            fail(with: .photoSaveFailed(preparedPhoto))
        }
    }

    private func startRemovingBlock() {
        state = .removingBlock
        removeBlock { [weak self] result in
            self?.blockRemovalDidFinish(with: result)
        }
    }

    private func blockRemovalDidFinish(with result: Result<Void, Error>) {
        switch result {
        case .success:
            finishDiscarding()
        case .failure:
            fail(with: .blockRemovalFailed)
        }
    }

    private func fail(with failedState: State) {
        state = failedState
        onFailed?()
    }

    private func finishDiscarding() {
        state = .discarded
        onDiscarded?()
    }
}
