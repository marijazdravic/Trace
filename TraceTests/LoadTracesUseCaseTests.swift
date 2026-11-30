//
//  LoadUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import Testing
import TraceCore

struct LoadTracesUseCaseTests {
    @Test
    func load_requestsTracesRetrieval() throws {
        let (sut, store) = makeSUT()
       
        _ = try sut.loadTraces()
        
        #expect(store.receivedMessages == [.retrieve])
    }
    
    @Test
    func load_failsOnRetrievalError() throws {
        let (sut, store) = makeSUT()
        let error = NSError(domain: "Test", code: 0)
        store.completeRetrieval(with: error)

        #expect(throws: error) {
            _ = try sut.loadTraces()
        }
    }
    
    @Test
    func load_deliversNoTracesOnEmptyStore() throws {
        let (sut, _) = makeSUT()

        let traces = try sut.loadTraces()

        #expect(traces.isEmpty)
    }

    @Test
    func load_deliversTracesOnNonEmptyStore() throws {
        let (sut, store) = makeSUT()
        let (traces, local) = uniqueTraces()

        store.completeRetrieval(with: local)

        let loaded = try sut.loadTraces()

        #expect(loaded == traces)
    }

    @Test
    func load_failsOnAllInvalidStoredData() throws {
        let (sut, store) = makeSUT()

        store.completeRetrieval(with: [LocalTrace(id: UUID(), photo: Data())])

        let loaded = try sut.loadTraces()
        #expect(loaded == [])
    }
    
    @Test
    func load_deliversOnlyValidTraces() throws {
        let (sut, store) = makeSUT()
        let (traces, local) = uniqueTraces()
        let invalid = [(LocalTrace(id: UUID(), photo: Data()))]
        
        store.completeRetrieval(with: local + invalid)
        
        expect(sut, toLoad: traces)
    }

    // - MARK: - Helpers
    
    func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }
    
    private func expect(_ sut: TraceSaver, toLoad expectedTraces: [Trace],
                        sourceLocation: SourceLocation = #_sourceLocation) {
        do {
            let loadedTraces = try sut.loadTraces()
            #expect(loadedTraces == expectedTraces,
                    "Expected only the valid traces",
                    sourceLocation: sourceLocation)
        } catch {
            Issue.record("Expected to load the valid traces, got \(error) instead",
                         sourceLocation: sourceLocation)
        }
    }
    
    private func uniqueTraces() -> (traces: [Trace], local: [LocalTrace]){
        let trace1 = Trace(id: UUID(), photo: anyPhoto())
        let trace2 = Trace(id: UUID(), photo: anyPhoto())
        let local1 = LocalTrace(id: trace1.id, photo: trace1.photo.data)
        let local2 = LocalTrace(id: trace2.id, photo: trace2.photo.data)
        let traces = [trace1, trace2]
        let localTraces = [local1, local2]
        
        return (traces, localTraces)
    }
    
    private func listContainsInvalidRecord() -> (valid: [LocalTrace], invalid: [LocalTrace]) {
        let traces = uniqueTraces().local
        let invalid = [(LocalTrace(id: UUID(), photo: Data()))]
        return (traces, invalid)
    }
}




