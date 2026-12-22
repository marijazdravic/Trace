//
//  SwiftDataStore.swift
//  TraceStorage
//

import SwiftData

public final class SwiftDataStore: Sendable {
    private let modelContainer: ModelContainer

    public init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, BlockRecord.self, TextBlockRecord.self, PhotoBlockRecord.self, DraftRecord.self, configurations: configuration)
    }

    func makeContext() -> ModelContext {
        let context = ModelContext(modelContainer)
        context.autosaveEnabled = false
        return context
    }
}
