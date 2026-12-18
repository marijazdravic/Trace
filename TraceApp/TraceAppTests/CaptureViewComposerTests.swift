//
//  CaptureViewComposerTests.swift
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


struct CaptureViewComposerTests {
    
    @Test
    func tapText_showsTextCaptureScreen() throws {
        let sut = makeSUT()
        
        expectTextCaptureScreen(isShown: false, in: sut)
        
        try sut.tapButton(withId: AccessibilityID.textOption)
        
        expectTextCaptureScreen(isShown: true, in: sut)
    }
    
    @Test
    func tapText_displaysStoredDraft() throws {
        let draft = anyText()
        let sut = makeSUT(loadDraft: { draft })

        try sut.tapButton(withId: AccessibilityID.textOption)

        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func tapText_displaysEmptyEditorWhenNoDraftExists() throws {
        let sut = makeSUT(loadDraft: { nil })

        try sut.tapButton(withId: AccessibilityID.textOption)

        #expect(try sut.textEditor().input().isEmpty)
    }

    @Test
    func compose_doesNotRequestDraftLoad() throws {
        var loadCount = 0

        _ = makeSUT(loadDraft: {
            loadCount += 1
            return nil
        })

        #expect(loadCount == 0)
    }

    @Test
    func tapText_reloadsDraftWhenReopeningEditor() throws {
        var draft = anyText()
        let sut = makeSUT(loadDraft: { draft })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try #require(sut.textEditor().input() == draft)
        try sut.tapButton(withId: AccessibilityID.doneButton)

        draft = "another draft"
        try sut.tapButton(withId: AccessibilityID.textOption)

        #expect(try sut.textEditor().input() == draft)
    }

    @Test
    func onDisappear_requestsDraftSaveWithTypedText() throws {
        var savedDrafts = [String]()
        let sut = makeSUT(saveDraft: { savedDrafts.append($0) })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())

        try sut.inspect().find(TextCaptureView.self).vStack().callOnDisappear()

        #expect(savedDrafts == [anyText()])
    }

    @Test
    func clearText_requestsDraftDiscard() throws {
        var discardCount = 0
        let sut = makeSUT(loadDraft: { anyText() }, discardDraft: { discardCount += 1 })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try #require(discardCount == 0)

        try sut.typeText("")

        #expect(discardCount == 1)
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
        #expect(savedTraces.first?.firstText == anyText())
    }
    
    @Test
    func done_keepsTextCaptureScreenWhenSaveFails() throws {
        let sut = makeSUT(save: { _ in throw anyNSError() })
        try sut.tapButton(withId: AccessibilityID.textOption)
        try sut.typeText(anyText())

        try sut.tapButton(withId: AccessibilityID.doneButton)

        expectTextCaptureScreen(isShown: true, in: sut)
    }
    
    @Test
    func textCapture_doesNotLeakNavigationWhileSheetIsOpen() throws {
        weak var weakNavigation: CaptureNavigation?

        do {
            let sut = CaptureViewComposer.composeCaptureView(save: { _ in })
            weakNavigation = sut.navigation
            try sut.tapButton(withId: AccessibilityID.textOption)
        }

        #expect(weakNavigation == nil)
    }

    @Test
    func scheduleDraftSave_doesNotSaveWhenCancelledAfterDelayEnds() async throws {
        var saveCount = 0
        let cancel = CaptureViewComposer.scheduleDraftSave(after: .milliseconds(10)) {
            saveCount += 1
        }

        blockMainThread(for: 0.1)
        cancel()
        try await Task.sleep(for: .milliseconds(100))

        #expect(saveCount == 0)
    }

    // MARK: - Helpers

    private func blockMainThread(for interval: TimeInterval) {
        Thread.sleep(forTimeInterval: interval)
    }
    
    private func makeSUT(
        save: @escaping (Trace) throws -> Void = { _ in },
        loadDraft: @escaping () -> String? = { nil },
        saveDraft: @escaping (String) throws -> Void = { _ in },
        discardDraft: @escaping () throws -> Void = {}
    ) -> some View {
        CaptureViewComposer.composeCaptureView(
            save: save,
            loadDraft: loadDraft,
            saveDraft: saveDraft,
            discardDraft: discardDraft
        )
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
    func typeText(_ text: String) throws {
        try textEditor().setInput(text)
    }

    func textEditor() throws -> InspectableView<ViewType.TextEditor> {
        try inspect().find(ViewType.TextEditor.self, where: {
            try $0.accessibilityIdentifier() == AccessibilityID.textEditor
        })
    }
}

private extension Trace {
    var firstText: String? {
        guard case .text(let content)? = blocks.first?.content else { return nil }
        return content.text
    }
}
