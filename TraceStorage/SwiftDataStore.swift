//
//  SwiftDataStore.swift
//  TraceStorage
//

import SwiftData

public final class SwiftDataStore {
    let modelContainer: ModelContainer

    public init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, BlockRecord.self, TextBlockRecord.self, PhotoBlockRecord.self, configurations: configuration)
    }
}
