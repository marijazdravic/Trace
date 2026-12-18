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
    private let schedule: ScheduleDraftSave
    private var cancelScheduledSave: CancelDraftSave?
    
    private let saveDraft: (String) throws -> Void
    private let discardDraft: () throws -> Void
    private var lastSavedText: String?

    init(initialText: String,
         saveDraft: @escaping (String) throws -> Void,
         discardDraft: @escaping () throws -> Void,
         schedule: @escaping ScheduleDraftSave) {
        self.lastSavedText = TextContent(initialText)?.text
        self.saveDraft = saveDraft
        self.discardDraft = discardDraft
        self.schedule = schedule
    }

    func textDidChange(_ text: String) {
        cancelScheduledDraftSave()

        switch DraftAutosavePolicy.action(forEditedText: text) {
        case .scheduleSave:
            scheduleNewDraftSave(text)
        case .discard:
            discardSavedDraft()
        }
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelScheduledDraftSave()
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

    private func scheduleNewDraftSave(_ text: String) {
        cancelScheduledSave = schedule(.seconds(1)) { [weak self] in
            self?.persistChanges(text)
        }
    }

    private func saveCurrentDraft(_ text: String) {
        cancelScheduledDraftSave()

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
