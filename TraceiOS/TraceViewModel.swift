//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI

@MainActor
@Observable
public final class TraceViewModel<PreparedPhoto> {
    public typealias Completion<Value> = @MainActor (Result<Value, Error>) -> Void

    private static var saveErrorMessage: String { "Could not save the photo." }

    let capturedImage: Image
    private(set) var errorMessage: String?
    private let prepare: (@escaping Completion<PreparedPhoto>) -> Void
    private let saveTrace: (@escaping Completion<Void>) -> Void
    private let savePhoto: (PreparedPhoto, @escaping Completion<Void>) -> Void
    private var hasStartedSaving = false
    private var failedPhotoSave: PreparedPhoto?

    public init(
        capturedImage: Image,
        prepare: @escaping (@escaping Completion<PreparedPhoto>) -> Void,
        saveTrace: @escaping (@escaping Completion<Void>) -> Void,
        savePhoto: @escaping (PreparedPhoto, @escaping Completion<Void>) -> Void
    ) {
        self.capturedImage = capturedImage
        self.prepare = prepare
        self.saveTrace = saveTrace
        self.savePhoto = savePhoto
    }

    func startSaving() {
        guard !hasStartedSaving else { return }
        hasStartedSaving = true
        prepare { [weak self] result in
            guard case let .success(preparedPhoto) = result else { return }
            self?.saveTrace { [weak self] result in
                guard case .success = result else { return }
                self?.save(preparedPhoto)
            }
        }
    }

    func tryAgain() {
        guard let preparedPhoto = failedPhotoSave else { return }
        failedPhotoSave = nil
        errorMessage = nil
        save(preparedPhoto)
    }

    private func save(_ preparedPhoto: PreparedPhoto) {
        savePhoto(preparedPhoto) { [weak self] result in
            guard case .failure = result else { return }
            self?.failedPhotoSave = preparedPhoto
            self?.errorMessage = Self.saveErrorMessage
        }
    }
}
