//
//  TextAutosave.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 16.12.2026..
//

import Observation
import TraceCore

public typealias CancelAutosave = () -> Void
public typealias ScheduleAutosave = (Duration, @escaping () -> Void) -> CancelAutosave

@MainActor
@Observable
public final class TextAutosave {
    enum Status {
        case saved
        case unsaved
        case saveFailed
    }

    private static let autosaveDelay: Duration = .seconds(1)

    var text: String {
        didSet { textDidChange() }
    }

    private var hasSaveFailed = false

    private let schedule: ScheduleAutosave
    private var cancelScheduledSave: CancelAutosave?
    
    private let save: (TextContent) throws -> Void
    private let discard: () throws -> Void
    private var lastSavedText: String?
    private let currentTime: () -> ContinuousClock.Instant
    private var firstUnsavedEdit: ContinuousClock.Instant?

    public init(initialText: String,
         save: @escaping (TextContent) throws -> Void,
         discard: @escaping () throws -> Void,
         schedule: @escaping ScheduleAutosave,
         currentTime: @escaping () -> ContinuousClock.Instant) {
        self.text = initialText
        self.lastSavedText = TextContent(initialText)?.text
        self.save = save
        self.discard = discard
        self.schedule = schedule
        self.currentTime = currentTime
    }

    func textWasSavedAsTrace() {
        cancelPendingSave()
        firstUnsavedEdit = nil
        lastSavedText = text
    }

    var status: Status {
        switch unsavedChange {
        case .save, .discard:
            hasSaveFailed ? .saveFailed : .unsaved
        case .none:
            .saved
        }
    }

    func persistChanges() {
        guard (try? persist()) != nil else { return }
        hasSaveFailed = false
    }

    func saveChanges() {
        do {
            try persist()
            hasSaveFailed = false
        } catch {
            hasSaveFailed = true
        }
    }

    func discardChanges() {
        text = lastSavedText ?? ""
    }

    private var unsavedChange: TextAutosavePolicy.Change {
        TextAutosavePolicy.change(for: TextContent(text), lastSavedText: lastSavedText)
    }

    private func textDidChange() {
        cancelPendingSave()

        switch unsavedChange {
        case .save:
            saveNowOrScheduleSave()
        case .discard:
            firstUnsavedEdit = nil
            persistChanges()
        case .none:
            firstUnsavedEdit = nil
            hasSaveFailed = false
        }
    }

    private func persist() throws {
        switch unsavedChange {
        case let .save(content):
            try saveCurrentText(content)
        case .discard:
            try discardSavedText()
        case .none:
            break
        }
    }

    private func saveNowOrScheduleSave() {
        let now = currentTime()
        let unsavedSince = firstUnsavedEdit ?? now
        firstUnsavedEdit = unsavedSince

        if TextAutosavePolicy.hasReachedMaximumAutosaveDelay(since: unsavedSince, now: now) {
            firstUnsavedEdit = nil
            persistChanges()
        } else {
            scheduleNewSave()
        }
    }

    private func scheduleNewSave() {
        cancelScheduledSave = schedule(Self.autosaveDelay) { [weak self] in
            self?.persistChanges()
        }
    }

    private func saveCurrentText(_ content: TextContent) throws {
        cancelPendingSave()
        firstUnsavedEdit = nil
        try save(content)
        lastSavedText = content.text
    }

    private func cancelPendingSave() {
        cancelScheduledSave?()
        cancelScheduledSave = nil
    }

    private func discardSavedText() throws {
        try discard()
        lastSavedText = nil
    }
}
