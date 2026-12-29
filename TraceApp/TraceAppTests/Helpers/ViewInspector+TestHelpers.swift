//
//  ViewInspector+TestHelpers.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 11.12.2026..
//

import SwiftUI
import TraceiOS
import ViewInspector

extension View {
    func textEditor() throws -> InspectableView<ViewType.TextEditor> {
        try inspect().find(ViewType.TextEditor.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.textEditor
        })
    }

    func callTextCaptureOnDisappear() throws {
        let screen = try inspect().find(TextCaptureView.self).actualView()
        try screen.body.inspect().callOnDisappear()
    }

    func text(withId identifier: String) throws -> String {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).text().string()
    }

    func buttonTitle(withId identifier: String) throws -> String {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).button().labelView().text().string()
    }

    func tapButton(withId identifier: String) throws {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).button().tap()
    }
}

extension TraceView {
    func callOnAppear() throws {
        try inspect().vStack().callOnAppear()
    }

    func tapConfirmDiscard() throws {
        try inspect().vStack().confirmationDialog().actions().find(ViewType.Button.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.discardConfirmationButton
        }).tap()
    }
}
