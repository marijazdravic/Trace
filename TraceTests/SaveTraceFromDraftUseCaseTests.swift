//
//  SaveTraceFromDraftUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import TraceCore
import Testing

struct SaveTraceFromDraftUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()

        #expect(store.receivedMessages.isEmpty)
    }

    @Test
    func save_requestsTraceInsertionAndDraftRemoval() throws {
        let (trace, local) = uniqueTrace()
        let (sut, store) = makeSUT()

        try sut.saveTrace(trace: trace)

        #expect(store.receivedMessages == [.insertTraceAndDiscardDraft(local)])
    }

    // MARK: - Helpers

    private func makeSUT() -> (sut: SaveTraceFromDraftLoader, store: SaveTraceFromDraftStoreSpy) {
        let store = SaveTraceFromDraftStoreSpy()
        let sut = SaveTraceFromDraftLoader(store: store)

        return (sut, store)
    }

    private final class SaveTraceFromDraftStoreSpy: SaveTraceFromDraftStore {
        enum Message: Equatable {
            case insertTraceAndDiscardDraft(LocalTrace)
        }

        private(set) var receivedMessages = [Message]()

        func insertTraceAndDiscardDraft(_ trace: LocalTrace) throws {
            receivedMessages.append(.insertTraceAndDiscardDraft(trace))
        }
    }
}
