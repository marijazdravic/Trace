//
//  TraceStorageTests.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Testing
import TraceCore
import Foundation
import SwiftData

@Model
final class TraceRecord {
    var id: UUID
    var photoData: Data
    
    init(id: UUID, photoData: Data) {
        self.id = id
        self.photoData = photoData
    }
}

class SwiftDataTraceStore {
    
    let modelContainer: ModelContainer
    let context: ModelContext
    
    init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, configurations: configuration)
        context = ModelContext(modelContainer)
    }
    
    func retrieve() throws -> [Trace] {
        try context.fetch(FetchDescriptor<TraceRecord>())
            .map {
                Trace(id: $0.id, photo: Photo(data: $0.photoData)!)
            }
    }
    
    func insert(_ trace: Trace) throws {
        context.insert(TraceRecord(id: trace.id, photoData: trace.photo.data))
    }
}

struct TraceStorageTests {
    
    @Test
    func retrieve_deliversEmptyOnEptyCache() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let sut = try SwiftDataTraceStore(configuration: configuration)
        
        #expect(try sut.retrieve() == [])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnEmptyStore() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let sut =  try SwiftDataTraceStore(configuration: configuration)
        
        #expect(try sut.retrieve() == [])
        #expect(try sut.retrieve() == [])
    }
    
    @Test
    func retrieve_deliversStoredValuesAfterInserion() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let sut = try SwiftDataTraceStore(configuration: configuration)
        let photo = try #require(Photo(data: Data([0x01])))
        let trace = Trace(id: UUID(), photo: photo)
        
        try sut.insert(trace)
        
        #expect(try sut.retrieve() == [trace])
    }
}
