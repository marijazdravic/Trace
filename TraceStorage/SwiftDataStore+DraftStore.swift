//
//  SwiftDataStore+DraftStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 13.12.2026..
//

import SwiftData

extension SwiftDataStore {
    public func retrieveDraft() throws -> String? {
        try makeContext().fetch(FetchDescriptor<DraftRecord>()).first?.text
    }
    
    public func saveDraft(_ text: String) throws {
        let context = makeContext()
        if let draft = try context.fetch(FetchDescriptor<DraftRecord>()).first {
            draft.text = text
        } else {
            context.insert(DraftRecord(text: text))
        }
        try context.save()
    }
}
