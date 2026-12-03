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
    func init_failsOnEmptyString() throws {
        let textContent = TextContent("")
        
        #expect(textContent == nil)
    }
    
    

}
