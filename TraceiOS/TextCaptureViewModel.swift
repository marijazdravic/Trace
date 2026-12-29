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
        get { autosave.text }
        set { autosave.text = newValue }
    }

    var canSave: Bool {
        TextContent(text) != nil
    }
    
    private(set) var errorMessage: String?

    private static let saveErrorMessage = "Could not save. Try again."
    
    private let saveTrace: (String) throws -> Void
    private let onClose: () -> Void
    private let autosave: TextAutosave

    public init(saveTrace: @escaping (String) throws -> Void,
                onClose: @escaping () -> Void,
                autosave: TextAutosave) {
        self.saveTrace = saveTrace
        self.onClose = onClose
        self.autosave = autosave
    }
    
    func done() {
        do {
            try saveTrace(text)
            autosave.textWasSavedAsTrace()
            onClose()
        } catch {
            errorMessage = Self.saveErrorMessage
        }
    }

    func persistDraftChanges() {
        autosave.persistChanges()
    }
}
