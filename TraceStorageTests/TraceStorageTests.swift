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
import TraceStorage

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
        let trace = try anyLocalTrace()
        
        try sut.insert(trace)
        
        try expect(sut, toRetrieve: [trace])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnNonEmptyStore() throws {
        let sut = try makeSUT()
        let trace = try anyLocalTrace()
        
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
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let configuration = ModelConfiguration(url: folder.appendingPathComponent("trace.store"))
        try insertRecord(photoData: Data(), into: configuration)

        let sut = try SwiftDataTraceStore(configuration: configuration)

        expectRetrievalFailure(sut)
    }

    //MARK: - Helpers
    
    private func makeSUT() throws -> TraceStore {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        return try SwiftDataTraceStore(configuration: configuration)
    }
    
    private func expect(_ sut: TraceStore, toRetrieve expectedTraces: [LocalTrace], sourceLocation: SourceLocation = #_sourceLocation ) throws {
        #expect(try sut.retrieve() == expectedTraces, sourceLocation: sourceLocation)
    }
    
    private func expect(_ sut: TraceStore, toRetrieveTwice expectedTraces: [LocalTrace],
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
    
    private func anyLocalTrace() throws -> LocalTrace {
        try LocalTrace(id: UUID(), photo: anyPhoto().data)
    }

    private func insertRecord(photoData: Data, into configuration: ModelConfiguration) throws {
        let container = try ModelContainer(for: TraceRecord.self, configurations: configuration)
        let context = ModelContext(container)
        context.insert(TraceRecord(id: UUID(), photoData: photoData))
        try context.save()
    }
}
