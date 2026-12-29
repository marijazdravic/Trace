//
//  InMemoryStore.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import SwiftData
import Synchronization
import TraceStorage

private let storeCreation = Mutex(())

func makeInMemoryStore() throws -> SwiftDataStore {
    try storeCreation.withLock { _ in
        try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
    }
}
