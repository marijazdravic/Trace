//
//  TemporaryStore.swift
//  TraceStorageIntegrationTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Foundation
import SwiftData
import TraceStorage

final class TemporaryStore {

    let storeURL: URL
    private let directory: URL

    init() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        storeURL = directory.appendingPathComponent("trace.store")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    func makeStore(allowsSave: Bool = true) throws -> SwiftDataStore {
        let configuration = ModelConfiguration(url: storeURL, allowsSave: allowsSave)
        return try SwiftDataStore(configuration: configuration)
    }
}
