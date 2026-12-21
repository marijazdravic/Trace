//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI

@MainActor
public final class TraceViewModel<PreparedPhoto> {
    let capturedImage: Image
    private let prepare: (@escaping @MainActor (Result<PreparedPhoto, Error>) -> Void) -> Void
    private let saveTrace: (@escaping @MainActor (Result<Void, Error>) -> Void) -> Void
    private let savePhoto: (PreparedPhoto, @escaping @MainActor (Result<Void, Error>) -> Void) -> Void
    private var hasStartedSaving = false

    public init(
        capturedImage: Image,
        prepare: @escaping (@escaping @MainActor (Result<PreparedPhoto, Error>) -> Void) -> Void,
        saveTrace: @escaping (@escaping @MainActor (Result<Void, Error>) -> Void) -> Void,
        savePhoto: @escaping (PreparedPhoto, @escaping @MainActor (Result<Void, Error>) -> Void) -> Void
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
                self?.savePhoto(preparedPhoto) { _ in }
            }
        }
    }
}
