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
        didSet { autosave.textDidChange(text) }
    }

    var canSave: Bool {
        TextContent(text) != nil
    }
    
    private(set) var errorMessage: String?

    private static let saveErrorMessage = "Could not save. Try again."
    
    private let onSaveTrace: (String) throws -> Void
    private let onClose: () -> Void
    private let autosave: DraftAutosave

    init(text: String,
         onSave: @escaping (String) throws -> Void,
         onClose: @escaping () -> Void,
         autosave: DraftAutosave) {
        self.text = text
        self.onSaveTrace = onSave
        self.onClose = onClose
        self.autosave = autosave
    }
    
    func saveTrace() {
        do {
            try onSaveTrace(text)
            autosave.textWasSavedAsTrace(text)
            onClose()
        } catch {
            errorMessage = Self.saveErrorMessage
        }
    }

    func persistDraftChanges() {
        autosave.persistChanges(text)
    }
}
