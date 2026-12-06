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
    
    @Test
    func tapPhoto_requestsPhotoCapture() throws {
        var photoCaptureRequests = 0
        let sut = makeSUT(onPhotoTap: { photoCaptureRequests += 1 })

        try sut.inspect().find(viewWithAccessibilityIdentifier: "photoOption").button().tap()

        #expect(photoCaptureRequests == 1)
    }
    
    // - MARK: - Helpers
    
    private func makeSUT(onTapAction: @escaping () -> Void = {},
                         onPhotoTap: @escaping () -> Void = {}
    ) -> CaptureView {
        return CaptureView(onTextTap: onTapAction,
                           onPhotoTap: onPhotoTap)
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
