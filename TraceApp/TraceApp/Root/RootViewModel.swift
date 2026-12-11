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
    private let openStore: () throws -> TraceStore
    private(set) var result: Result<TraceStore, Error>

    init(openStore: @escaping () throws -> TraceStore) {
        self.openStore = openStore
        self.result = Result(catching: openStore)
    }

    func retry() {
        result = Result(catching: openStore)
    }
}
