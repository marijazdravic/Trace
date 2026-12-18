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
    private(set) var result: Result<AppStore, Error>
    private let reopen: () -> Result<AppStore, Error>

    init(result: Result<AppStore, Error>,
         reopen: @escaping () -> Result<AppStore, Error>) {
        self.result = result
        self.reopen = reopen
    }

    func retry() {
        result = reopen()
    }
}
