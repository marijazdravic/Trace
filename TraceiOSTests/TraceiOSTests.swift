//
//  TraceiOSTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 05.12.2026..
//

import Testing
import TraceiOS
import ViewInspector

struct CaptureViewTests {
    
    @Test
    func init_showsCaptureOptions() {
        let sut = makeSUT()
        
        expectOption("photoOption", in: sut)
        expectOption("textOption", in: sut)
        expectOption("collectionOption", in: sut)
    }
    
    @Test
    func tapText_requestsTextCapture() throws {
        var tapCaptureRequest = 0
        let sut = makeSUT { tapCaptureRequest += 1 }
        
        try sut.inspect().find(viewWithAccessibilityIdentifier: "textOption").button().tap()
        
        #expect(tapCaptureRequest == 1)
    }
    
    // - MARK: - Helpers
    
    private func makeSUT(onTapAction: @escaping () -> Void = {}) -> CaptureView {
        return CaptureView(onTextTap: onTapAction)
    }
    
    private func expectOption(
        _ identifier: String,
        in sut: CaptureView,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        do {
            _ = try sut.inspect().find(viewWithAccessibilityIdentifier: identifier)
        } catch {
            Issue.record("Expected to find \"\(identifier)\" option, got \(error) instead", sourceLocation: sourceLocation)
        }
    }
}
