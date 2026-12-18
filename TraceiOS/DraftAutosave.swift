//
//  DraftAutosave.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 16.12.2026..
//

import TraceCore

public typealias CancelDraftSave = () -> Void
public typealias ScheduleDraftSave = (Duration, @escaping () -> Void) -> CancelDraftSave

final class DraftAutosave {
    private static let autosaveDelay: Duration = .seconds(1)

    private let schedule: ScheduleDraftSave
    private var cancelScheduledSave: CancelDraftSave?
    
    private let saveDraft: (String) throws -> Void
    private let discardDraft: () throws -> Void
    private var lastSavedText: String?
    private let currentTime: () -> ContinuousClock.Instant
    private var firstUnsavedEdit: ContinuousClock.Instant?

    init(initialText: String,
         saveDraft: @escaping (String) throws -> Void,
         discardDraft: @escaping () throws -> Void,
         schedule: @escaping ScheduleDraftSave,
         currentTime: @escaping () -> ContinuousClock.Instant) {
        self.lastSavedText = TextContent(initialText)?.text
        self.saveDraft = saveDraft
        self.discardDraft = discardDraft
        self.schedule = schedule
        self.currentTime = currentTime
    }

    func textDidChange(_ text: String) {
        cancelScheduledDraftSave()

        switch DraftAutosavePolicy.action(forEditedText: text) {
        case .scheduleSave:
            saveNowOrScheduleDraftSave(text)
        case .discard:
            firstUnsavedEdit = nil
            discardSavedDraft()
        }
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelScheduledDraftSave()
        firstUnsavedEdit = nil
        lastSavedText = text
    }

    func persistChanges(_ text: String) {
        switch DraftAutosavePolicy.change(for: text, lastSavedText: lastSavedText) {
        case .save:
            saveCurrentDraft(text)
        case .discard:
            discardSavedDraft()
        case .none:
            break
        }
    }

    private func saveNowOrScheduleDraftSave(_ text: String) {
        let now = currentTime()
        let unsavedSince = firstUnsavedEdit ?? now
        firstUnsavedEdit = unsavedSince

        if DraftAutosavePolicy.hasReachedMaximumAutosaveDelay(since: unsavedSince, now: now) {
            firstUnsavedEdit = nil
            persistChanges(text)
        } else {
            scheduleNewDraftSave(text)
        }
    }

    private func scheduleNewDraftSave(_ text: String) {
        cancelScheduledSave = schedule(Self.autosaveDelay) { [weak self] in
            self?.persistChanges(text)
        }
    }

    private func saveCurrentDraft(_ text: String) {
        cancelScheduledDraftSave()
        firstUnsavedEdit = nil

        updateLastSavedText(to: text) {
            try saveDraft(text)
        }
    }

    private func cancelScheduledDraftSave() {
        cancelScheduledSave?()
        cancelScheduledSave = nil
    }

    private func discardSavedDraft() {
        updateLastSavedText(to: nil, after: discardDraft)
    }

    private func updateLastSavedText(
        to text: String?,
        after operation: () throws -> Void
    ) {
        guard (try? operation()) != nil else { return }
        lastSavedText = text
    }
}
