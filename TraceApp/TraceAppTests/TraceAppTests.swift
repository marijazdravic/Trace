//
//  TraceAppTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 09.12.2026..
//

import Testing
import TraceApp
import TraceiOS
import SwiftUI
import ViewInspector
@testable import TraceApp


struct TraceAppTests {

    @Test
    func tapText_showsTextCaptureScreen() throws {
        let sut = makeSUT()

        expectTextCaptureScreen(isShown: false, in: sut)

        try sut.tapButton(withId: AccessibilityID.textOption)

        expectTextCaptureScreen(isShown: true, in: sut)
    }

    @Test
    func done_dismissesTextCaptureScreen() throws {
        let sut = makeSUT()
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText("any text")

        try sut.tapButton(withId: AccessibilityID.doneButton)

        expectTextCaptureScreen(isShown: false, in: sut)
    }

    // MARK: - Helpers

    private func makeSUT() -> some View {
        CaptureViewComposer.composeCaptureView()
    }

    private func expectTextCaptureScreen(
        isShown: Bool,
        in sut: some View,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let isFound = (try? sut.inspect().find(TextCaptureView.self)) != nil
        #expect(isFound == isShown, sourceLocation: sourceLocation)
    }
}

private extension View {
    func tapButton(withId identifier: String) throws {
        try inspect().find(viewWithAccessibilityIdentifier: identifier).button().tap()
    }

    func typeText(_ text: String) throws {
        try inspect().find(ViewType.TextEditor.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.textEditor
        }).setInput(text)
    }
}
