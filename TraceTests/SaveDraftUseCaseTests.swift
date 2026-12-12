//
//  SaveDraftUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 12.12.2026..
//

import TraceCore
import Testing

protocol DraftStore {
    func save()
}

final class DraftLoader {
    let store: DraftStore
    
    init(store: DraftStore) {
        self.store = store
    }
    
    func save() {
        store.save()
    }
}

struct SaveDraftUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()
        
        #expect(store.receivedMessages.isEmpty)
    }
    
    @Test
    func saveDraft_requestsTextSaving() {
        let (sut, store) = makeSUT()
        
        sut.save()
        
        #expect(store.receivedMessages == [.save])
    }
    
    // MARK: - Helpers
    
    private func makeSUT() -> (sut: DraftLoader, store: DraftStoreSpy) {
        let store = DraftStoreSpy()
        let loader = DraftLoader(store: store)
        
        return (loader, store)
    }
    
    private final class DraftStoreSpy: DraftStore {
        enum Message {
            case save
        }
        
        var receivedMessages = [Message]()
        
        func save() {
            receivedMessages.append(.save)
        }
    }
}
