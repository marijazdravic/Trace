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
import TraceCore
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
        try sut.typeText(anyText())
        
        try sut.tapButton(withId: AccessibilityID.doneButton)
        
        expectTextCaptureScreen(isShown: false, in: sut)
    }
    
    @Test
    func done_savesTraceWithTypedText() throws {
        var savedTraces = [Trace]()
        let sut = makeSUT(save: { savedTraces.append($0) })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())
        
        try sut.tapButton(withId: AccessibilityID.doneButton)
        
        #expect(savedTraces.count == 1)
        let savedTrace = try #require(savedTraces.first)
        let block = try #require(savedTrace.blocks.first)
        guard case .text(let content) = block.content else {
            Issue.record("Expected text content, got \(block.content) instead")
                return
        }
        
        #expect(content.text == anyText())
    }
    
    // MARK: - Helpers
    
    private func makeSUT(save: @escaping (Trace) throws -> Void = { _ in }) -> some View {
        CaptureViewComposer.composeCaptureView(save: save)
    }

    private func anyText() -> String {
        "any text"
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
