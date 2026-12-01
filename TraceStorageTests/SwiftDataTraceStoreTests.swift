//
//  SwiftDataTraceStoreTests.swift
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
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(data: Data([0x02]))
        try sut.insert(firstTrace)

        try sut.insert(secondTrace)
        let retrieved = try sut.retrieve()

        #expect(retrieved.count == 2)
        #expect(retrieved.contains(firstTrace))
        #expect(retrieved.contains(secondTrace))
    }

    @Test
    func insert_deliversFailureOnDuplicateID() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(id: firstTrace.id, data: Data([0x02]))
        try sut.insert(firstTrace)
        
        #expect(throws: (any Error).self) {
            try sut.insert(secondTrace)
        }
    }
    
    @Test
    func insert_hasNoSideEffectsOnDuplicateID() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(id: firstTrace.id, data: Data([0x02]))
        try sut.insert(firstTrace)
        
        try? sut.insert(secondTrace)
        
        try expect(sut, toRetrieve: [firstTrace])
    }
    
    @Test
    func insert_deliversFailureOnInsertionError() throws {
        let stub = NSManagedObjectContext.alwaysFailingSaveStub()
        stub.startIntercepting()
        let sut = try makeSUT()

        #expect(throws: (any Error).self) {
            try sut.insert(anyLocalTrace())
        }
    }
    
    @Test
    func insert_hasNoSideEffectsOnInsertionError() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        try sut.insert(firstTrace)
        
        let stub = NSManagedObjectContext.alwaysFailingSaveStub()
        stub.startIntercepting()
        try? sut.insert(secondTrace)
        
        try expect(sut, toRetrieve: [firstTrace])
    }
    
    @Test
    func insert_succeedsAfterPreviousInsertionError() throws {
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace()
        var stub: NSManagedObjectContext.Stub? = NSManagedObjectContext.alwaysFailingSaveStub()
        stub?.startIntercepting()
        let sut = try makeSUT()
        try? sut.insert(firstTrace)
        stub = nil

        try sut.insert(secondTrace)
        
        try expect(sut, toRetrieve: [secondTrace])
    }
    
    @Test
    func insert_succeedsOnRetryAfterInsertionError() throws {
        var stub: NSManagedObjectContext.Stub? = NSManagedObjectContext.alwaysFailingSaveStub()
        stub?.startIntercepting()
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try? sut.insert(trace)
        stub = nil

        try sut.insert(trace)

        try expect(sut, toRetrieve: [trace])
    }

    @Test
    func delete_deliversNoErrorOnEmptyStore() throws {
        let sut = try makeSUT()

        #expect(throws: Never.self) {
            try sut.delete(traceWith: UUID())
        }
    }

    @Test
    func delete_hasNoSideEffectsOnEmptyStore() throws {
        let sut = try makeSUT()

        try? sut.delete(traceWith: UUID())

        try expect(sut, toRetrieve: [])
    }

    @Test
    func delete_removesTraceWithExistingID() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(data: Data([0x02]))
        try sut.insert(firstTrace)
        try sut.insert(secondTrace)

        try sut.delete(traceWith: firstTrace.id)

        try expect(sut, toRetrieve: [secondTrace])
    }

    @Test
    func delete_deliversNoErrorOnNonExistingID() throws {
        let sut = try makeSUT()
        try sut.insert(anyLocalTrace())

        #expect(throws: Never.self) {
            try sut.delete(traceWith: UUID())
        }
    }

    @Test
    func delete_hasNoSideEffectsOnNonExistingID() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)

        try? sut.delete(traceWith: UUID())

        try expect(sut, toRetrieve: [trace])
    }
    
    
    @Test
    func delete_deliversFailureOnFetchError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)
        let stub = NSManagedObjectContext.alwaysFailingFetchStub()
        stub.startIntercepting()
        
        #expect(throws: (any Error).self) {
            try sut.delete(traceWith: trace.id)
        }
    }

    @Test
    func delete_deliversFailureOnDeletionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)
        let stub = NSManagedObjectContext.alwaysFailingSaveStub()
        stub.startIntercepting()

        #expect(throws: (any Error).self) {
            try sut.delete(traceWith: trace.id)
        }
    }

    @Test
    func delete_hasNoSideEffectsOnDeletionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)
        let stub = NSManagedObjectContext.alwaysFailingSaveStub()
        stub.startIntercepting()

        try? sut.delete(traceWith: trace.id)

        try expect(sut, toRetrieve: [trace])
    }

    @Test
    func delete_succeedsOnRetryAfterDeletionError() throws {
        let sut = try makeSUT()
        let trace = anyLocalTrace()
        try sut.insert(trace)
        
        withFailingSave {
            #expect(throws: (any Error).self) {
                try sut.delete(traceWith: trace.id)
            }
        }

        try sut.delete(traceWith: trace.id)

        try expect(sut, toRetrieve: [])
    }

    @Test
    func delete_doesNotApplyFailedDeletionLater() throws {
        let sut = try makeSUT()
        let firstTrace = anyLocalTrace()
        let secondTrace = anyLocalTrace(data: Data([0x02]))
        try sut.insert(firstTrace)
        var stub: NSManagedObjectContext.Stub? = NSManagedObjectContext.alwaysFailingSaveStub()
        stub?.startIntercepting()
        try? sut.delete(traceWith: firstTrace.id)
        stub = nil

        try sut.insert(secondTrace)
        let retrieved = try sut.retrieve()

        #expect(retrieved.count == 2)
        #expect(retrieved.contains(firstTrace))
        #expect(retrieved.contains(secondTrace))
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
    
    private func withFailingSave(_ action: () throws -> Void) rethrows {
        let stub = NSManagedObjectContext.alwaysFailingSaveStub()
        stub.startIntercepting()
        try withExtendedLifetime(stub) { try action() }
    }

    private func anyLocalTrace(id: UUID = UUID(), data: Data = Data([0x01])) -> LocalTrace {
        LocalTrace(id: id, photo: data)
    }
}
