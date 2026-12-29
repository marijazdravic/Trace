//
//  TextCaptureSpy.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 16.12.2026..
//

import TraceCore

final class TextCaptureSpy {
    enum Message: Equatable {
        case save(String)
        case close
        case saveDraft(String)
        case discardDraft
    }

    private(set) var messages = [Message]()
    var traceSaveResults: [Result<Void, Error>] = []
    var draftSaveResults: [Result<Void, Error>] = []
    var draftDiscardResults: [Result<Void, Error>] = []

    func save(_ text: String) throws {
        messages.append(.save(text))
        try traceSaveResults.simulateNextResult()
    }

    func close() {
        messages.append(.close)
    }

    func discardDraft() throws {
        messages.append(.discardDraft)
        try draftDiscardResults.simulateNextResult()
    }

    func saveDraft(_ draft: TextContent) throws {
        messages.append(.saveDraft(draft.text))
        try draftSaveResults.simulateNextResult()
    }
}

private extension Array where Element == Result<Void, Error> {
    mutating func simulateNextResult() throws {
        guard !isEmpty else { return }
        try removeFirst().get()
    }
}
