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
    private(set) var result: Result<TraceStore, Error>
    private let reopen: () -> Result<TraceStore, Error>

    init(result: Result<TraceStore, Error>,
         reopen: @escaping () -> Result<TraceStore, Error>) {
        self.result = result
        self.reopen = reopen
    }

    func retry() {
        result = reopen()
    }
}
