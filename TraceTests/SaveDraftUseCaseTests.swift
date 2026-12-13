//
//  SaveDraftUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 12.12.2026..
//

import TraceCore
import Testing

protocol DraftStore {
    func saveDraft(_ text: String) throws
    func retrieveDraft() throws -> String?
    func deleteDraft() throws
}

final class DraftLoader {
    enum Error: Swift.Error {
        case saveFailure
        case retrievalFailure
        case deletionFailure
    }
    
    private let store: DraftStore
    
    init(store: DraftStore) {
        self.store = store
    }
    
    func saveDraft(_ text: TextContent) throws {
        do {
            try store.saveDraft(text.text)
        } catch {
            throw Error.saveFailure
        }
    }
    
    func loadDraft() throws -> TextContent? {
        do {
            guard let text = try store.retrieveDraft() else { return nil }
            return TextContent(text)
        }
        catch {
            throw Error.retrievalFailure
        }
    }
    
    func discardDraft() throws {
        do {
            try store.deleteDraft()
        } catch {
            throw Error.deletionFailure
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

        #expect(store.receivedMessages == [.saveDraft(text)])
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
    func loadDraft_requestsStoreRetrieval() throws {
        let (sut, store) = makeSUT()
        
        _ = try sut.loadDraft()
        
        #expect(store.receivedMessages == [.retrieveDraft])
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

    @Test
    func discardDraft_requestsStoreDeletion() throws {
        let (sut, store) = makeSUT()

        try sut.discardDraft()

        #expect(store.receivedMessages == [.deleteDraft])
    }

    @Test
    func discardDraft_failsOnStoreDeletionError() {
        let (sut, store) = makeSUT()
        store.completeDeletion(with: anyNSError())

        #expect(throws: DraftLoader.Error.deletionFailure) {
            try sut.discardDraft()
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
            case saveDraft(String)
            case retrieveDraft
            case deleteDraft
        }
        
        private(set)var receivedMessages = [Message]()
        private(set)var saveError: Error?
        private var retrievalResult: Result<String?, Error> = .success(nil)
        private var deletionError: Error?

        func saveDraft(_ text: String) throws {
            receivedMessages.append(.saveDraft(text))
            if let error = saveError {
                throw error
            }
        }
        
        func retrieveDraft() throws -> String? {
            receivedMessages.append(.retrieveDraft)
            return try retrievalResult.get()
        }
        
        func deleteDraft() throws {
            receivedMessages.append(.deleteDraft)
            if let error = deletionError {
                throw error
            }
        }

        func completeSave(with error: Error) {
            saveError = error
        }
        
        func completeRetrieval(with result: Result<String?, Error>) {
            retrievalResult = result
        }

        func completeDeletion(with error: Error) {
            deletionError = error
        }
    }
}
