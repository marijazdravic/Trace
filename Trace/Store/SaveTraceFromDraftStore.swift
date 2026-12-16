//
//  SaveTraceFromDraftStore.swift
//  TraceCore
//
//  Created by Marija Zdravic on 14.12.2026..
//

public protocol SaveTraceFromDraftStore {
    func insertTraceAndDiscardDraft(_ trace: LocalTrace) throws
}
