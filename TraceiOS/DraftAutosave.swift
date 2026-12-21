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
    
    private let save: (TextContent) throws -> Void
    private let discard: () throws -> Void
    private var lastSavedText: String?
    private let currentTime: () -> ContinuousClock.Instant
    private var firstUnsavedEdit: ContinuousClock.Instant?

    init(initialText: String,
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
            discardSavedText()
        }
    }

    func textWasSavedAsTrace(_ text: String) {
        cancelPendingSave()
        firstUnsavedEdit = nil
        lastSavedText = text
    }

    func persistChanges(_ text: String) {
        persist(TextContent(text))
    }

    private func persist(_ content: TextContent?) {
        switch DraftAutosavePolicy.change(for: content, lastSavedText: lastSavedText) {
        case let .save(content):
            saveCurrentText(content)
        case .discard:
            discardSavedText()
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
            persist(content)
        } else {
            scheduleNewSave(content)
        }
    }

    private func scheduleNewSave(_ content: TextContent) {
        cancelScheduledSave = schedule(Self.autosaveDelay) { [weak self] in
            self?.persist(content)
        }
    }

    private func saveCurrentText(_ content: TextContent) {
        cancelPendingSave()
        firstUnsavedEdit = nil

        updateLastSavedText(to: content.text) {
            try save(content)
        }
    }

    private func cancelPendingSave() {
        cancelScheduledSave?()
        cancelScheduledSave = nil
    }

    private func discardSavedText() {
        updateLastSavedText(to: nil, after: discard)
    }

    private func updateLastSavedText(
        to text: String?,
        after operation: () throws -> Void
    ) {
        guard (try? operation()) != nil else { return }
        lastSavedText = text
    }
}
