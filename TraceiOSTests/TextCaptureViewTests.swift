//
//  TextCaptureViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 07.12.2026..
//

import Foundation
import Testing
import TraceiOS

struct TextCaptureViewTests {
    
    @Test
    func init_doesNotRequestSave() throws {
        var savedTexts = [String]()
        
        _ = TextCaptureView(onSave: { savedTexts.append($0)})
        
        #expect(savedTexts.isEmpty)
    }
}
