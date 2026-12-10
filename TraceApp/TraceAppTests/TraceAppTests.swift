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
        let view = CaptureViewComposer.composeCaptureView()
       
        #expect(throws: (any Error).self) {
            try view.inspect().find(TextCaptureView.self)
        }

        try view.inspect().find(viewWithAccessibilityIdentifier: "textOption").button().tap()
        
        #expect(throws: Never.self) {
            try view.inspect().find(TextCaptureView.self)
        }
    }
    
    @Test
    func done_dismissesTextCaptureScreen() throws {
        let view = CaptureViewComposer.composeCaptureView()
       
        #expect(throws: (any Error).self) {
            try view.inspect().find(TextCaptureView.self)
        }
        
        try view.inspect().find(viewWithAccessibilityIdentifier: "textOption").button().tap()
        
        try view.inspect().find(ViewType.TextEditor.self, where: {
            try $0.accessibilityIdentifier() == "textEditor"
        }).setInput("any text")

        try view.inspect().find(viewWithAccessibilityIdentifier: "doneButton").button().tap()
        
        #expect(throws: (any Error).self) {
            try view.inspect().find(TextCaptureView.self)
        }
    }
}
