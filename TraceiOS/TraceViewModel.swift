//
//  TraceViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 21.12.2026..
//

import SwiftUI

public final class TraceViewModel {
    let capturedImage: Image
    private let save: () async throws -> Void
    private var hasStartedSaving = false

    public init(capturedImage: Image, save: @escaping () async throws -> Void) {
        self.capturedImage = capturedImage
        self.save = save
    }

    func startSaving() {
        guard !hasStartedSaving else { return }
        hasStartedSaving = true
        Task.immediate { [save] in
            try await save()
        }
    }
}
