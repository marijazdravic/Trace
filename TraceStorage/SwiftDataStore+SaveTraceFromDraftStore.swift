//
//  SwiftDataStore+SaveTraceFromDraftStore.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 14.12.2026..
//

import SwiftData
import TraceCore

extension SwiftDataStore: SaveTraceFromDraftStore {
    public func insertTraceAndDiscardDraft(_ trace: LocalTrace) throws {
        let context = makeContext()
        try insert(trace, in: context)
        try deleteDraft(in: context)
        try context.save()
    }
}
