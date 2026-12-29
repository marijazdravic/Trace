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
        case savingBlock
        case blockSaveFailed
        case preparing
        case preparationFailed
        case savingPhoto(PreparedPhoto)
        case photoSaveFailed(PreparedPhoto)
        case saved
        case removingBlock
        case blockRemovalFailed
        case discarded
    }

    let capturedImage: Image
    private let saveBlock: (@escaping Completion<Void>) -> Void
    private let prepare: (@escaping Completion<PreparedPhoto>) -> Void
    private let savePhoto: (PreparedPhoto, @escaping Completion<Void>) -> Void
    private let removeBlock: (@escaping Completion<Void>) -> Void
    @ObservationIgnored private var onSaved: (() -> Void)?
    @ObservationIgnored private var onFailed: (() -> Void)?
    @ObservationIgnored private var onDiscarded: (() -> Void)?
    private var state = State.notStarted

    public nonisolated var id: ObjectIdentifier {
        ObjectIdentifier(self)
    }

    var status: SaveStatus.Photo {
        switch state {
        case .saved, .discarded:
            .saved
        case .notStarted, .savingBlock, .preparing, .savingPhoto, .removingBlock:
            .saving
        case .blockSaveFailed, .preparationFailed, .photoSaveFailed:
            .saveFailed
        case .blockRemovalFailed:
            .removalFailed
        }
    }

    var isDiscarded: Bool {
        guard case .discarded = state else { return false }
        return true
    }

    public init(
        capturedImage: Image,
        saveBlock: @escaping (@escaping Completion<Void>) -> Void,
        prepare: @escaping (@escaping Completion<PreparedPhoto>) -> Void,
        savePhoto: @escaping (PreparedPhoto, @escaping Completion<Void>) -> Void,
        removeBlock: @escaping (@escaping Completion<Void>) -> Void
    ) {
        self.capturedImage = capturedImage
        self.saveBlock = saveBlock
        self.prepare = prepare
        self.savePhoto = savePhoto
        self.removeBlock = removeBlock
    }

    func start(onSaved: @escaping () -> Void, onFailed: @escaping () -> Void, onDiscarded: @escaping () -> Void) {
        guard case .notStarted = state else { return }
        self.onSaved = onSaved
        self.onFailed = onFailed
        self.onDiscarded = onDiscarded
        startSavingBlock()
    }

    func tryAgain() {
        switch state {
        case .blockSaveFailed:
            startSavingBlock()
        case .preparationFailed:
            startPreparing()
        case let .photoSaveFailed(preparedPhoto):
            startSavingPhoto(preparedPhoto)
        case .blockRemovalFailed:
            startRemovingBlock()
        case .notStarted, .savingBlock, .preparing, .savingPhoto, .saved, .removingBlock, .discarded:
            break
        }
    }

    func discard() {
        switch state {
        case .blockSaveFailed:
            finishDiscarding()
        case .preparationFailed, .photoSaveFailed:
            startRemovingBlock()
        case .notStarted, .savingBlock, .preparing, .savingPhoto, .saved, .removingBlock, .blockRemovalFailed, .discarded:
            break
        }
    }

    private func startSavingBlock() {
        state = .savingBlock
        saveBlock { [weak self] result in
            self?.blockSaveDidFinish(with: result)
        }
    }

    private func blockSaveDidFinish(with result: Result<Void, Error>) {
        switch result {
        case .success:
            startPreparing()
        case .failure:
            fail(with: .blockSaveFailed)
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
            startSavingPhoto(preparedPhoto)
        case .failure:
            fail(with: .preparationFailed)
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
