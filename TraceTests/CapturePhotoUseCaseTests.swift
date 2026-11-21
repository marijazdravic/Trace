//
//  CapturePhotoUseCaseTests.swift
//  TraceTests
//
//  Created by Marija Zdravic on 21.11.2026..
//

import Testing

protocol TraceStore {}

final class TraceSaver {
    let store: TraceStore

    init(store: TraceStore) {
        self.store = store
    }
}

struct CapturePhotoUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()

        #expect(store.receivedMessages.isEmpty)
    }

    private func makeSUT() -> (sut: TraceSaver, store: TraceStoreSpy) {
        let store = TraceStoreSpy()
        let sut = TraceSaver(store: store)
        return (sut, store)
    }

    private final class TraceStoreSpy: TraceStore {
        var receivedMessages = [String]()
    }
}
