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
        let trace = anyLocalTrace()
        
        try sut.insert(trace)
        
        try expect(sut, toRetrieve: [trace])
    }
    
    @Test
    func retrieve_hasNoSideEffectsOnNonEmptyStore() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        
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
    func insert_deliversNoErrorOnEmptyStore() throws {
        let sut = try makeSUT()
        let localTrace = anyLocalTrace()
        
        #expect(throws: Never.self) {
            try sut.insert(localTrace)
        }
    }
    
    @Test
    func insert_preservesPreviouslyStoredTraces() throws {
        let sut = try makeSUT()
        let firstInsert = anyLocalTrace(data: Data([0x01]))
        let secondInsert = anyLocalTrace(data: Data([0x02]))
        try sut.insert(firstInsert)
        
        try sut.insert(secondInsert)
        let retrieved = try sut.retrieve()
        
        #expect(retrieved.count == 2)
        #expect(retrieved.contains(firstInsert))
        #expect(retrieved.contains(secondInsert))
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
    
    private func anyLocalTrace(data: Data = Data()) -> LocalTrace {
        LocalTrace(id: UUID(), photo: data)
    }
}
