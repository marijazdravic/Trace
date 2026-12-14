//
//  SwiftDataStore+DraftStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 13.12.2026..
//

import SwiftData
import TraceCore

extension SwiftDataStore: DraftStore {
    public func retrieveDraft() throws -> String? {
        try existingDraft(in: makeContext())?.text
    }

    public func insertDraft(_ text: String) throws {
        let context = makeContext()
        if let draft = try existingDraft(in: context) {
            draft.text = text
        } else {
            context.insert(DraftRecord(text: text))
        }
        try context.save()
    }

    public func deleteDraft() throws {
        let context = makeContext()
        try deleteDraft(in: context)
        try context.save()
    }

    func deleteDraft(in context: ModelContext) throws {
        if let draft = try existingDraft(in: context) {
            context.delete(draft)
        }
    }

    private func existingDraft(in context: ModelContext) throws -> DraftRecord? {
        try context.fetch(FetchDescriptor<DraftRecord>()).first
    }
}
