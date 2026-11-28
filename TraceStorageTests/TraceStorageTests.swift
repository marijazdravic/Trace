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

class SwiftDataTraceStore: TraceStore {
    
    struct InvalidData: Error {}
    
    let modelContainer: ModelContainer
    let context: ModelContext
    
    init(configuration: ModelConfiguration) throws {
        modelContainer = try ModelContainer(for: TraceRecord.self, configurations: configuration)
        context = ModelContext(modelContainer)
    }
    
    func retrieve() throws -> [Trace] {
        try context.fetch(FetchDescriptor<TraceRecord>())
            .map {
                guard let photo =  Photo(data: $0.photoData) else {
                    throw InvalidData()
                }
                return Trace(id: $0.id, photo: photo)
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
        try expect(sut, toRetrieve: [])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnEmptyStore() throws {
        let sut = try makeSUT()
        
        try expect(sut, toRetrieveTwice: [])
    }
    
    @Test
    func retrieve_deliversStoredValuesAfterInsertion() throws {
        let sut = try makeSUT()
        let trace = try anyTrace()
        
        try sut.insert(trace)
        
        try expect(sut, toRetrieve: [trace])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnNonEmptyStore() throws {
        let sut = try makeSUT()
        let trace = try anyTrace()
        
        try sut.insert(trace)
        
        try expect(sut, toRetrieveTwice: [trace])
    }
    
    @Test
    func retrieve_deliversFailureOnRetrievalError() throws {
        let stub = NSManagedObjectContext.alwaysFailingFetchStub()
        stub.startIntercepting()
        let sut = try makeSUT()
        
        expectRetrievalFailure(sut)
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnFailure() throws {
        let stub = NSManagedObjectContext.alwaysFailingFetchStub()
        stub.startIntercepting()
        let sut = try makeSUT()
        
        expectRetrievalFailureTwice(sut)
    }
    
    @Test
    func retrieve_deliversFailureOnInvalidData() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let sut = try SwiftDataTraceStore(configuration: configuration)
        
        sut.context.insert(TraceRecord(id: UUID(), photoData: Data()))
        
        expectRetrievalFailure(sut)
    }
    
    //MARK: - Helpers
    
    private func makeSUT() throws -> TraceStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try SwiftDataTraceStore(configuration: configuration)
    }
    
    private func expect(_ sut: TraceStore, toRetrieve expectedTraces: [Trace], sourceLocation: SourceLocation = #_sourceLocation ) throws {
        #expect(try sut.retrieve() == expectedTraces, sourceLocation: sourceLocation)
    }
    
    private func expect(_ sut: TraceStore, toRetrieveTwice expectedTraces: [Trace],
                        sourceLocation: SourceLocation = #_sourceLocation) throws {
        try expect(sut, toRetrieve: expectedTraces, sourceLocation: sourceLocation)
        try expect(sut, toRetrieve: expectedTraces, sourceLocation: sourceLocation)
    }
    
    private func expectRetrievalFailure(_ sut: TraceStore, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(throws: (any Error).self, sourceLocation: sourceLocation) {
            try sut.retrieve()
        }
    }
    
    private func expectRetrievalFailureTwice(_ sut: TraceStore, sourceLocation: SourceLocation = #_sourceLocation) {
        expectRetrievalFailure(sut, sourceLocation: sourceLocation)
        expectRetrievalFailure(sut, sourceLocation: sourceLocation)
    }
    
    private func anyPhoto() throws -> Photo {
        try #require(Photo(data: Data([0x01])))
    }
    
    private func anyTrace() throws -> Trace {
        try Trace(id: UUID(), photo: anyPhoto())
    }
}
