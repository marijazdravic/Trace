//
//  TextCaptureView+TestHelpers.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 16.12.2026..
//

import SwiftUI
import TraceiOS
import ViewInspector

extension TextCaptureView {
    func textEditorAddText(_ text: String) throws {
        try textEditor().setInput(text)
    }

    func typedText() throws -> String {
        try textEditor().input()
    }

    func tapDone() throws {
        try doneButton().tap()
    }

    func callOnDisappear() throws {
        try inspect().vStack().callOnDisappear()
    }

    func callScenePhaseChange(to phase: ScenePhase) throws {
        try inspect().vStack().callOnChange(oldValue: ScenePhase.active, newValue: phase)
    }

    func doneButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: AccessibilityID.doneButton)
    }

    func errorMessage() -> String? {
        try? view(ViewType.Text.self, withId: AccessibilityID.errorMessage).string()
    }

    private func textEditor() throws -> InspectableView<ViewType.TextEditor> {
        try view(ViewType.TextEditor.self, withId: AccessibilityID.textEditor)
    }

    private func view<T: BaseViewType>(_ type: T.Type, withId identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
    }
}
