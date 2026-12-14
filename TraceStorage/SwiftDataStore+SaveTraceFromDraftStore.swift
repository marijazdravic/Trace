//
//  SwiftDataStore+SaveTraceFromDraftStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 14.12.2026..
//

import TraceCore

extension SwiftDataStore {
    public func insertTraceAndDiscardDraft(_ trace: LocalTrace) throws {
        try insert(trace)
        try deleteDraft()
    }
}
