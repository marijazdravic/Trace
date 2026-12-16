//
//  DraftLoader.swift
//  TraceCore
//
//  Created by Marija Zdravic on 13.12.2026..
//

import Foundation

public final class DraftLoader {
    public enum Error: Swift.Error {
        case saveFailure
        case retrievalFailure
        case deletionFailure
    }

    private let store: DraftStore

    public init(store: DraftStore) {
        self.store = store
    }

    public func saveDraft(_ text: TextContent) throws {
        do {
            try store.insertDraft(text.text)
        } catch {
            throw Error.saveFailure
        }
    }

    public func loadDraft() throws -> TextContent? {
        do {
            guard let text = try store.retrieveDraft() else { return nil }
            return TextContent(text)
        } catch {
            throw Error.retrievalFailure
        }
    }

    public func discardDraft() throws {
        do {
            try store.deleteDraft()
        } catch {
            throw Error.deletionFailure
        }
    }
}
