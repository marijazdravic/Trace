//
//  DraftAutosave.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 16.12.2026..
//

import TraceCore

public typealias CancelDraftSave = () -> Void
public typealias ScheduleDraftSave = (Duration, @escaping () -> Void) -> CancelDraftSave

public final class DraftAutosave {
    private static let autosaveDelay: Duration = .seconds(1)

    private let schedule: ScheduleDraftSave
    private var cancelScheduledSave: CancelDraftSave?
    
    private let save: (TextContent) throws -> Void
    private let discard: () throws -> Void
    private var lastSavedText: String?
    private let currentTime: () -> ContinuousClock.Instant
    private var firstUnsavedEdit: ContinuousClock.Instant?

    public init(initialText: String,
         save: @escaping (TextContent) throws -> Void,
         discard: @escaping () throws -> Void,
         schedule: @escaping ScheduleDraftSave,
         currentTime: @escaping () -> ContinuousClock.Instant) {
        self.lastSavedText = TextContent(initialText)?.text
        self.save = save
        self.discard = discard
        self.schedule = schedule
        self.currentTime = currentTime
    }

    func textDidChange(_ text: String) {
        cancelPendingSave()

        switch DraftAutosavePolicy.action(forEditedText: text) {
        case let .scheduleSave(content):
            saveNowOrScheduleSave(content)
        case .discard:
            firstUnsavedEdit = nil
            autosave(discardSavedText)
        }
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelPendingSave()
        firstUnsavedEdit = nil
        lastSavedText = text
    }

    func hasUnsavedChanges(_ text: String) -> Bool {
        switch DraftAutosavePolicy.change(for: TextContent(text), lastSavedText: lastSavedText) {
        case .save, .discard:
            true
        case .none:
            false
        }
    }

    func persistChanges(_ text: String) {
        autosave { try persist(TextContent(text)) }
    }

    func saveChanges(_ text: String) throws {
        try persist(TextContent(text))
    }

    private func persist(_ content: TextContent?) throws {
        switch DraftAutosavePolicy.change(for: content, lastSavedText: lastSavedText) {
        case let .save(content):
            try saveCurrentText(content)
        case .discard:
            try discardSavedText()
        case .none:
            break
        }
    }

    private func saveNowOrScheduleSave(_ content: TextContent) {
        let now = currentTime()
        let unsavedSince = firstUnsavedEdit ?? now
        firstUnsavedEdit = unsavedSince

        if DraftAutosavePolicy.hasReachedMaximumAutosaveDelay(since: unsavedSince, now: now) {
            firstUnsavedEdit = nil
            autosave { try persist(content) }
        } else {
            scheduleNewSave(content)
        }
    }

    private func scheduleNewSave(_ content: TextContent) {
        cancelScheduledSave = schedule(Self.autosaveDelay) { [weak self] in
            self?.autosave { try self?.persist(content) }
        }
    }

    private func saveCurrentText(_ content: TextContent) throws {
        cancelPendingSave()
        firstUnsavedEdit = nil
        try save(content)
        lastSavedText = content.text
    }

    func cancelPendingSave() {
        cancelScheduledSave?()
        cancelScheduledSave = nil
    }

    private func discardSavedText() throws {
        try discard()
        lastSavedText = nil
    }

    private func autosave(_ change: () throws -> Void) {
        try? change()
    }
}
