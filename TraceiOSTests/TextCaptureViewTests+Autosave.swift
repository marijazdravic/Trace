//
//  TextCaptureViewTests+Autosave.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 14.12.2026..
//

import Testing

extension TextCaptureViewTests {

    @Test
    func init_showsInitialText() throws {
        let (sut, _) = makeSUT(initialText: anyText())

        #expect(try sut.typedText() == anyText())
    }
}
