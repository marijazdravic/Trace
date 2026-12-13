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
}
