//
//  TextCaptureViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 08.12.2026..
//

import Foundation

@MainActor
@Observable
public final class TextCaptureViewModel {
    var text: String {
        didSet { textDidChange() }
    }
    
    private var cancelScheduledDraftSave: (() -> Void)?
    private var savedDraftText: String?
    private(set) var errorMessage: String?

    private static let saveErrorMessage = "Could not save. Try again."
    
    private let onSave: (String) throws -> Void
    private let onSaveDraft: (String) throws -> Void
    private let onDiscardDraft: () throws -> Void
    private let schedule: (@escaping () -> Void) -> () -> Void
    private let onClose: () -> Void
    
    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasUnsavedDraftText: Bool {
        canSave && text != savedDraftText
    }

    init(text: String = "", onSave: @escaping (String) throws -> Void, onClose: @escaping () -> Void, onSaveDraft: @escaping (String) throws -> Void, onDiscardDraft: @escaping () throws -> Void, schedule: @escaping (@escaping () -> Void) -> () -> Void) {
        self.text = text
        self.savedDraftText = text
        self.onSave = onSave
        self.onSaveDraft = onSaveDraft
        self.onDiscardDraft = onDiscardDraft
        self.schedule = schedule
        self.onClose = onClose
    }
    
    func save() {
        do {
            try onSave(text)
            cancelPendingDraftSave()
            savedDraftText = text
            onClose()
        } catch {
            errorMessage = Self.saveErrorMessage
        }
    }

    func saveDraft() {
        guard hasUnsavedDraftText else { return }
        cancelPendingDraftSave()
        let didSave = (try? onSaveDraft(text)) != nil
        if didSave {
            savedDraftText = text
        }
    }

    private func textDidChange() {
        if canSave {
            restartDraftSaveTimer()
        } else {
            discardDraft()
        }
    }

    private func discardDraft() {
        cancelPendingDraftSave()
        if (try? onDiscardDraft()) != nil {
            savedDraftText = nil
        }
    }

    private func cancelPendingDraftSave() {
        cancelScheduledDraftSave?()
        cancelScheduledDraftSave = nil
    }

    private func restartDraftSaveTimer() {
        cancelPendingDraftSave()
        cancelScheduledDraftSave = schedule { [weak self] in
            self?.saveDraft()
        }
    }
}
