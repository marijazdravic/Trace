//
//  SaveDraftUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 12.12.2026..
//

import TraceCore
import Testing

protocol DraftStore {
    func save(_ text: String) throws
    func retrieve() -> String?
}

final class DraftLoader {
    enum SaveError: Error {
        case failed
    }
    
    private let store: DraftStore
    
    init(store: DraftStore) {
        self.store = store
    }
    
    func saveDraft(_ text: TextContent) throws {
        do {
            try store.save(text.text)
        } catch {
            throw SaveError.failed
        }
    }
    
    func loadDraft() -> String? {
        store.retrieve()
    }
}

struct SaveDraftUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let (_, store) = makeSUT()
        
        #expect(store.receivedMessages.isEmpty)
    }
    
    @Test
    func saveDraft_requestsSavingOfProvidedText() throws {
        let (sut, store) = makeSUT()

        try sut.saveDraft(anyTextContent(anyText()))

        #expect(store.receivedMessages == [.save(anyText())])
    }

    @Test
    func saveDraft_failsOnStoreSaveError() throws {
        let (sut, store) = makeSUT()
        store.completeSave(with: anyNSError())

        #expect(throws: DraftLoader.SaveError.failed) {
            try sut.saveDraft(anyTextContent())
        }
    }

    @Test
    func saveDraft_succeedsOnStoreSaveSuccess() {
        let (sut, _) = makeSUT()

        #expect(throws: Never.self) {
            try sut.saveDraft(anyTextContent())
        }
    }

    @Test
    func loadDraft_requestsStoreRetrieval() {
        let (sut, store) = makeSUT()
        
        _ = sut.loadDraft()
        
        #expect(store.receivedMessages == [.retrieve])
    }

    @Test
    func loadDraft_deliversNoDraftOnEmptyStore() {
        let (sut, _) = makeSUT()

        let draft = sut.loadDraft()
        
        #expect(draft == nil)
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
            case retrieve
        }
        
        private(set)var receivedMessages = [Message]()
        private(set)var saveError: Error?
        
        func save(_ text: String) throws {
            receivedMessages.append(.save(text))
            if let error = saveError {
                throw error
            }
        }
        
        func retrieve() -> String? {
            receivedMessages.append(.retrieve)
            return nil
        }
        
        func completeSave(with error: Error) {
            saveError = error
        }
    }
}
