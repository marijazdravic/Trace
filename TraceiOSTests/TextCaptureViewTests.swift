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
        
        try sut.addText("an idea")
        try sut.doneButtonAction()
        
        #expect(savedTexts == ["an idea"])
    }
private extension TextCaptureView {
    func view<T: BaseViewType>(_ type: T.Type, with identifier: String) throws -> InspectableView<T> {
        try inspect().find(type, where: {
            try $0.accessibilityIdentifier() == identifier
        })
        }
    
    func addText(_ text: String) throws {
        try view(ViewType.TextEditor.self, with: "textEditor").setInput(text)
    }

    func doneButtonAction() throws {
        try view(ViewType.Button.self, with: "doneButton").tap()
    }
}
