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
       didSet { restartDraftSaveTimer() }
    }
    
    private var timer: Timer?
    private(set) var errorMessage: String?

    private static let saveErrorMessage = "Could not save. Try again."
    
    private let onSave: (String) throws -> Void
    private let onSaveDraft: (String) throws -> Void
    private let onClose: () -> Void
    
    var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    init(text: String = "", onSave: @escaping (String) throws -> Void, onClose: @escaping () -> Void, onSaveDraft: @escaping (String) throws -> Void) {
        self.text = text
        self.onSave = onSave
        self.onSaveDraft = onSaveDraft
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
    
    private func restartDraftSaveTimer() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self = self else { return }
                do {
                    try self.onSaveDraft(self.text)
                } catch {

                }
            }
        }
    }
}
