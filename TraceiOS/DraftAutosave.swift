//
//  DraftAutosave.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 16.12.2026..
//

import TraceCore

public typealias CancelDraftSave = () -> Void
public typealias ScheduleDraftSave = (@escaping () -> Void) -> CancelDraftSave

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

        guard TextContent(text) != nil else {
            deleteSavedDraft()
            return
        }

        scheduleNewDraftSave(text)
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelScheduledDraftSave()
        lastSavedText = text
    }

    func persistChanges(_ text: String) {
        if TextContent(text) != nil {
            saveDraftIfNeeded(text)
        } else if lastSavedText != nil {
            deleteSavedDraft()
        }
    }

    private func cancelScheduledDraftSave() {
        cancelScheduledSave?()
        cancelScheduledSave = nil
    }

    private func scheduleNewDraftSave(_ text: String) {
        cancelScheduledSave = schedule { [weak self] in
            self?.saveDraftIfNeeded(text)
        }
    }

    private func saveDraftIfNeeded(_ text: String) {
        guard text != lastSavedText else { return }
        cancelScheduledDraftSave()
        let didSave = (try? saveDraft(text)) != nil
        if didSave {
            lastSavedText = text
        }
    }

    private func deleteSavedDraft() {
        guard (try? discardDraft()) != nil else { return }
        lastSavedText = nil
    }
}
