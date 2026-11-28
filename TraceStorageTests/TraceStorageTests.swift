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
import CoreData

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
        try context.save()
    }
}

@Suite(.serialized)
struct SwiftDataTraceStoreTests {
    
    @Test
    func retrieve_deliversEmptyOnEmptyStore() throws {
        let sut = try makeSUT()
        #expect(try sut.retrieve() == [])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnEmptyStore() throws {
        let sut = try makeSUT()
        
        #expect(try sut.retrieve() == [])
        #expect(try sut.retrieve() == [])
    }
    
    @Test
    func retrieve_deliversStoredValuesAfterInsertion() throws {
        let sut = try makeSUT()
        let photo = try #require(Photo(data: Data([0x01])))
        let trace = Trace(id: UUID(), photo: photo)
        
        try sut.insert(trace)
        
        #expect(try sut.retrieve() == [trace])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnNonEmptyStore() throws {
        let sut = try makeSUT()
        let photo = try #require(Photo(data: Data([0x01])))
        let trace = Trace(id: UUID(), photo: photo)
        
        try sut.insert(trace)
        
        let first = try sut.retrieve()
        #expect(first == [trace])
        
        let second = try sut.retrieve()
        #expect(second == [trace])
    }
    
    @Test
    func retrieve_deliversFailureOnRetrievalError() throws {
        let stub = NSManagedObjectContext.alwaysFailingFetchStub()
        stub.startIntercepting()
        let sut = try makeSUT()
        
        #expect(throws: (any Error).self) {
            try sut.retrieve()
        }
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnFailure() throws {
        let stub = NSManagedObjectContext.alwaysFailingFetchStub()
        stub.startIntercepting()
        let sut = try makeSUT()
        
        #expect(throws: (any Error).self) {
            try sut.retrieve()
        }
        
        #expect(throws: (any Error).self) {
            try sut.retrieve()
        }
    }
    
    //MARK: - Helpers
    
    private func makeSUT() throws -> SwiftDataTraceStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try SwiftDataTraceStore(configuration: configuration)
    }
}
