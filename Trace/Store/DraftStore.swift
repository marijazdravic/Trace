//
//  DraftStore.swift
//  TraceCore
//
//  Created by Marija Zdravic on 13.12.2026..
//


public protocol DraftStore {
    func insertDraft(_ text: String) throws
    func retrieveDraft() throws -> String?
    func deleteDraft() throws
}
