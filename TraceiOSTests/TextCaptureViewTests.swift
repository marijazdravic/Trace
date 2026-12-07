//
//  TextCaptureViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 07.12.2026..
//

import Foundation
import Testing
import TraceiOS
import ViewInspector

struct TextCaptureViewTests {
    
    @Test
    func init_doesNotRequestSave() throws {
        var savedTexts = [String]()
        
        _ = TextCaptureView(onSave: { savedTexts.append($0)})
        
        #expect(savedTexts.isEmpty)
    }
    
    @Test
    func done_savesTypedText() throws {
        var savedTexts = [String]()
        
        let sut = TextCaptureView(onSave: { savedTexts.append($0)})
        
        try sut.textEditorAddText("an idea")
        try sut.doneButton().tap()
        
        #expect(savedTexts == ["an idea"])
    }
    
    @Test
    func done_isDisabledForBlankText() throws {
        let sut = TextCaptureView(onSave: { _ in })
        
        try sut.textEditorAddText("  \n ")
        
        let doneButton = try sut.doneButton()
        #expect(doneButton.isDisabled())
    }
    
    // MARK: - Helpers
    
    private func findViewIn(_ sut: TextCaptureView, with identifier: String) throws -> InspectableView<ViewType.ClassifiedView> {
        try sut.inspect().find(viewWithAccessibilityIdentifier: identifier)
    }
}

private extension TextCaptureView {
    @discardableResult
    func view<T: BaseViewType>(_ type: T.Type, withId identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
        }
    
    func textEditorAddText(_ text: String) throws {
        try view(ViewType.TextEditor.self, withId: "textEditor").setInput(text)
    }
    
    func doneButton() throws -> InspectableView<ViewType.Button> {
        try view(ViewType.Button.self, withId: "doneButton")
    }
}
