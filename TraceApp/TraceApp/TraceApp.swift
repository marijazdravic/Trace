//
//  TraceApp.swift
//  TraceApp
//
//  Created by Marija Zdravic on 09.12.2026..
//

import SwiftUI
import SwiftData
import TraceCore
import TraceStorage

@main
struct TraceApp: App {
    private let root = RootViewComposer.composeRootView(openStore: {
        try SwiftDataTraceStore(configuration: ModelConfiguration())
    })

    var body: some Scene {
        WindowGroup {
            root
        }
    }
}
