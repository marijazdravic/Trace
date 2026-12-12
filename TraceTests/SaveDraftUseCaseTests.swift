//
//  SaveDraftUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 12.12.2026..
//

import TraceCore
import Testing

protocol DraftStore {
    func save(_ text: String)
}

final class DraftLoader {
    private let store: DraftStore
    
    init(store: DraftStore) {
        self.store = store
    }
    
    func saveDraft(_ text: TextContent) {
        store.save(text.text)
    }
}

struct SaveDraftUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()
        
        #expect(store.receivedMessages.isEmpty)
    }
    
    @Test
    func saveDraft_requestsSavingOfProvidedText() {
        let (sut, store) = makeSUT()
        let text = TextContent("any text")!
        
        sut.saveDraft(text)
        
        #expect(store.receivedMessages == [.save(text.text)])
    }
    
    // MARK: - Helpers
    
    private func makeSUT() -> (sut: DraftLoader, store: DraftStoreSpy) {
        let store = DraftStoreSpy()
        let loader = DraftLoader(store: store)
        
        return (loader, store)
    }
    
    private final class DraftStoreSpy: DraftStore {
        enum Message: Equatable {
            case save(String)
        }
        
        var receivedMessages = [Message]()
        
        func save(_ text: String) {
            receivedMessages.append(.save(text))
        }
    }
}
