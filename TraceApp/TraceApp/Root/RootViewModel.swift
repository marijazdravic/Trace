//
//  RootViewModel.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Observation
import TraceCore

@Observable
final class RootViewModel {
    private(set) var result: Result<CaptureStore, Error>
    private let reopen: () -> Result<CaptureStore, Error>

    init(result: Result<CaptureStore, Error>,
         reopen: @escaping () -> Result<CaptureStore, Error>) {
        self.result = result
        self.reopen = reopen
    }

    func retry() {
        result = reopen()
    }
}
