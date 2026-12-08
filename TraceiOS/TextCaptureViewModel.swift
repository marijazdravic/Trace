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
    var text = ""
    private(set) var errorMessage: String?
    
    public static let saveErrorMessage = "Could not save. Try again."
    
    private let onSave: (String) throws -> Void
    private let onClose: () -> Void
    
    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    public init(onSave: @escaping (String) throws -> Void, onClose: @escaping () -> Void) {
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
