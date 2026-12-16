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
    private var cancelScheduledDraftSave: CancelDraftSave?
    
    private let saveDraft: (String) throws -> Void
    private let onDiscardDraft: () throws -> Void
    private var lastSavedText: String?

    init(initialText: String,
         saveDraft: @escaping (String) throws -> Void,
         discardDraft: @escaping () throws -> Void,
         schedule: @escaping ScheduleDraftSave) {
        self.lastSavedText = TextContent(initialText)?.text
        self.saveDraft = saveDraft
        self.onDiscardDraft = discardDraft
        self.schedule = schedule
    }

    func textDidChange(_ text: String) {
        cancelPendingDraftSave()

        guard TextContent(text) != nil else {
            discardDraft()
            return
        }

        scheduleDraftSave(text)
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelPendingDraftSave()
        lastSavedText = text
    }

    func persistChanges(_ text: String) {
        if TextContent(text) != nil {
            saveDraftIfNeeded(text)
        } else if lastSavedText != nil {
            discardDraft()
        }
    }

    private func cancelPendingDraftSave() {
        cancelScheduledDraftSave?()
        cancelScheduledDraftSave = nil
    }

    private func scheduleDraftSave(_ text: String) {
        cancelScheduledDraftSave = schedule { [weak self] in
            self?.saveDraftIfNeeded(text)
        }
    }

    private func saveDraftIfNeeded(_ text: String) {
        guard text != lastSavedText else { return }
        cancelPendingDraftSave()
        let didSave = (try? saveDraft(text)) != nil
        if didSave {
            lastSavedText = text
        }
    }

    private func discardDraft() {
        guard (try? onDiscardDraft()) != nil else { return }
        lastSavedText = nil
    }
}
