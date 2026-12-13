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
    func retrieve() throws -> String?
}

final class DraftLoader {
    enum Error: Swift.Error {
        case saveFailure
        case retrievalFailure
    }
    
    private let store: DraftStore
    
    init(store: DraftStore) {
        self.store = store
    }
    
    func saveDraft(_ text: TextContent) throws {
        do {
            try store.save(text.text)
        } catch {
            throw Error.saveFailure
        }
    }
    
    func loadDraft() throws -> TextContent? {
        do {
            guard let text = try store.retrieve() else { return nil }
            return TextContent(text)
        }
        catch {
            throw Error.retrievalFailure
        }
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
        let text = anyTextWithWhitespace()

        try sut.saveDraft(anyTextContent(text))

        #expect(store.receivedMessages == [.save(text)])
    }

    @Test
    func saveDraft_failsOnStoreSaveError() throws {
        let (sut, store) = makeSUT()
        store.completeSave(with: anyNSError())

        #expect(throws: DraftLoader.Error.saveFailure) {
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
    func loadDraft_requestsStoreRetrieval() throws {
        let (sut, store) = makeSUT()
        
        _ = try sut.loadDraft()
        
        #expect(store.receivedMessages == [.retrieve])
    }

    @Test
    func loadDraft_deliversNoDraftOnEmptyStore() throws {
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: .success(nil))

        let draft = try sut.loadDraft()
        
        #expect(draft == nil)
    }

    @Test
    func loadDraft_deliversStoredText() throws {
        let (sut, store) = makeSUT()
        let text = anyTextWithWhitespace()
        store.completeRetrieval(with: .success(text))

        let draft = try sut.loadDraft()
        
        #expect(draft?.text == text)
    }

    @Test(arguments: ["", " ", " \n "])
    func loadDraft_deliversNoDraftOnBlankStoredText(blankText: String) throws {
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: .success(blankText))

        let draft = try sut.loadDraft()

        #expect(draft == nil)
    }

    @Test
    func loadDraft_failsOnStoreRetrievalError() throws {
        let (sut, store) = makeSUT()
        store.completeRetrieval(with: .failure(anyNSError()))

        #expect(throws: DraftLoader.Error.retrievalFailure) {
            try sut.loadDraft()
        }
    }

    // MARK: - Helpers

    private func anyTextWithWhitespace() -> String {
        " first idea\nsecond idea "
    }
    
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
        private var retrievalResult: Result<String?, Error> = .success(nil)
        
        func save(_ text: String) throws {
            receivedMessages.append(.save(text))
            if let error = saveError {
                throw error
            }
        }
        
        func retrieve() throws -> String? {
            receivedMessages.append(.retrieve)
            return try retrievalResult.get()
        }
        
        func completeSave(with error: Error) {
            saveError = error
        }
        
        func completeRetrieval(with result: Result<String?, Error>) {
            retrievalResult = result
        }
    }
}
