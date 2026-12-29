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
    private(set) var openedStore: Result<CaptureStore, Error>
    private let openStore: () -> Result<CaptureStore, Error>

    init(openedStore: Result<CaptureStore, Error>,
         openStore: @escaping () -> Result<CaptureStore, Error>) {
        self.openedStore = openedStore
        self.openStore = openStore
    }

    func retry() {
        openedStore = openStore()
    }
}
