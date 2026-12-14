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
    var text: String
    private(set) var errorMessage: String?

    private static let saveErrorMessage = "Could not save. Try again."
    
    private let onSave: (String) throws -> Void
    private let onClose: () -> Void
    
    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    init(text: String = "", onSave: @escaping (String) throws -> Void, onClose: @escaping () -> Void) {
        self.text = text
        self.onSave = onSave
        self.onClose = onClose
    }
    
    func save() {
        do {
            try onSave(text)
            onClose()
        } catch {
            errorMessage = Self.saveErrorMessage
        }
    }
}
