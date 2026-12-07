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
        try sut.inspect().find(viewWithAccessibilityIdentifier: "textEditor").textEditor().setInput("an idea")
        try sut.inspect().find(viewWithAccessibilityIdentifier: "doneButton").button().tap()
        
        #expect(savedTexts == ["an idea"])
    }
}
