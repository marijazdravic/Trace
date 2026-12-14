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

    // MARK: - Helpers

    private func makeSUT() -> (sut: SaveTraceFromDraftLoader, store: SaveTraceFromDraftStoreSpy) {
        let store = SaveTraceFromDraftStoreSpy()
        let sut = SaveTraceFromDraftLoader(store: store)

        return (sut, store)
    }

    private final class SaveTraceFromDraftStoreSpy: SaveTraceFromDraftStore {
        enum Message: Equatable {}

        private(set) var receivedMessages = [Message]()
    }
}
