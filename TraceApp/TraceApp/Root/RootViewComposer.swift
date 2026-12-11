//
//  RootViewComposer.swift
//  TraceApp
//
//  Created by Marija Zdravic on 11.12.2026..
//

import TraceCore

enum RootViewComposer {
    static let storageErrorMessage = "Your saved data isn't available right now."

    static func composeRootView(openStore: @escaping () throws -> TraceStore) -> RootView {
        RootView(storeOpening: StoreOpening(openStore: openStore))
    }
}
