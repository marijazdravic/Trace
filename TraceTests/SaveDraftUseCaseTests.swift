//
//  SaveDraftUseCaseTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 12.12.2026..
//

import TraceCore
import Testing

protocol DraftStore {
    
}

final class DraftLoader {
    
    init(store: DraftStore) {
        
    }
}

struct SaveDraftUseCaseTests {
    @Test
    func init_doesNotMessageStoreUponCreation() {
        let store = DraftStoreSpy()
        
        _ = DraftLoader(store: store)
        
        #expect(store.rceivedMessages.isEmpty)
    }
    
    private final class DraftStoreSpy: DraftStore {
        
        enum Message {
            case save
        }
        
        var rceivedMessages = [Message]()
    }
}
