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

    private enum Event {
        case textChanged
        case persistRequested
    }

    private enum Action {
        case scheduleSave
        case saveIfNeeded
        case deleteSavedDraft
        case none
    }

    func textDidChange(_ text: String) {
        cancelScheduledDraftSave()
        handle(.textChanged, text: text)
    }

    func persistChanges(_ text: String) {
        handle(.persistRequested, text: text)
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelScheduledDraftSave()
        lastSavedText = text
    }

    private func handle(_ event: Event, text: String) {
        let action = action(for: event, text: text)

        switch action {
        case .scheduleSave:
            scheduleNewDraftSave(text)
        case .saveIfNeeded:
            saveDraftIfNeeded(text)
        case .deleteSavedDraft:
            deleteSavedDraft()
        case .none:
            break
        }
    }
    
    private func action(for event: Event, text: String) -> Action {
        let hasTextContent = TextContent(text) != nil

        if hasTextContent {
            switch event {
            case .textChanged:
                return .scheduleSave
                
            case .persistRequested:
                return .saveIfNeeded
            }
        }
        
        switch event {
        case .textChanged:
            return .deleteSavedDraft

        case .persistRequested:
            return lastSavedText != nil ? .deleteSavedDraft : .none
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
