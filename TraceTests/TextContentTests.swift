//
//  TextContentTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 03.12.2026..
//

import Testing
import TraceCore

struct TextContentTests {

    @Test
    func init_preservesOriginalTextIncludingWhitespace() {
        let text = anyTextWithWhitespace()

        let textContent = TextContent(text)

        #expect(textContent?.text == text)
    }

    @Test
    func init_failsOnEmptyString() throws {
        let textContent = TextContent(emptyText())
        
        #expect(textContent == nil)
    }

    @Test
    func init_failsOnBlankText() {
        let textContent = TextContent("  \n")

        #expect(textContent == nil)
    }
    
    

}
