//
//  CaptureViewTests.swift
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
        
        expectOption(AccessibilityID.photoOption, in: sut)
        expectOption(AccessibilityID.textOption, in: sut)
        expectOption(AccessibilityID.collectionOption, in: sut)
    }
    
    @Test
    func tapText_requestsTextCapture() throws {
        var tapCaptureRequest = 0
        let sut = makeSUT(onTextAction: { tapCaptureRequest += 1 })
        
        try sut.inspect().find(viewWithAccessibilityIdentifier: AccessibilityID.textOption).button().tap()
        
        #expect(tapCaptureRequest == 1)
    }
    
    @Test
    func tapPhoto_requestsPhotoCapture() throws {
        var photoCaptureRequests = 0
        let sut = makeSUT(onPhotoAction: { photoCaptureRequests += 1 })

        try sut.inspect().find(viewWithAccessibilityIdentifier: AccessibilityID.photoOption).button().tap()

        #expect(photoCaptureRequests == 1)
    }
    
    
    @Test
    func tapCollection_requestsTraceCollection() throws {
        var collectionCaptureRequests = 0
        let sut = makeSUT(onCollectionAction: { collectionCaptureRequests += 1 })

        try sut.inspect().find(viewWithAccessibilityIdentifier: AccessibilityID.collectionOption).button().tap()

        #expect(collectionCaptureRequests == 1)
    }
    
    // - MARK: - Helpers
    
    private func makeSUT(onTextAction: @escaping () -> Void = {},
                         onPhotoAction: @escaping () -> Void = {},
                         onCollectionAction: @escaping () -> Void = {}
    ) -> CaptureView {
        return CaptureView(onTextTap: onTextAction,
                           onPhotoTap: onPhotoAction,
                           onCollectionTap: onCollectionAction
        )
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
