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
    private var hasStartedSaving = false

    public init(
        capturedImage: Image,
        prepare: @escaping (@escaping @MainActor (Result<PreparedPhoto, Error>) -> Void) -> Void
    ) {
        self.capturedImage = capturedImage
        self.prepare = prepare
    }

    func startSaving() {
        guard !hasStartedSaving else { return }
        hasStartedSaving = true
        prepare { _ in }
    }
}
