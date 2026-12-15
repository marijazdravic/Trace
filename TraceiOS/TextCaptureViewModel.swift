//
//  TextCaptureViewModel.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 08.12.2026..
//

import Foundation
import TraceCore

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
        TextContent(text) != nil
    }

    private var hasUnsavedDraftText: Bool {
        canSave && text != savedDraftText
    }

    init(text: String = "", onSave: @escaping (String) throws -> Void, onClose: @escaping () -> Void, onSaveDraft: @escaping (String) throws -> Void, onDiscardDraft: @escaping () throws -> Void, schedule: @escaping (@escaping () -> Void) -> () -> Void) {
        self.text = text
        self.savedDraftText = TextContent(text)?.text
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

    func persistDraftChanges() {
        if canSave {
            saveDraft()
        } else if savedDraftText != nil {
            discardDraft()
        }
    }

    private func saveDraft() {
        guard hasUnsavedDraftText else { return }
        cancelPendingDraftSave()
        let didSave = (try? onSaveDraft(text)) != nil
        if didSave {
            savedDraftText = text
        }
    }

    private func textDidChange() {
        cancelPendingDraftSave()

        guard canSave else {
            discardDraft()
            return
        }

        scheduleDraftSave()
    }

    private func discardDraft() {
        guard (try? onDiscardDraft()) != nil else { return }
        savedDraftText = nil
    }

    private func cancelPendingDraftSave() {
        cancelScheduledDraftSave?()
        cancelScheduledDraftSave = nil
    }

    private func scheduleDraftSave() {
        cancelScheduledDraftSave = schedule { [weak self] in
            self?.saveDraft()
        }
    }
}
