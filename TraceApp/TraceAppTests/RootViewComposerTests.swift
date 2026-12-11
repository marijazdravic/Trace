//
//  RootViewComposerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 11.12.2026..
//

import Foundation
import SwiftUI
import Testing
import TraceCore
import TraceiOS
import ViewInspector
@testable import TraceApp

struct RootViewComposerTests {

    @Test
    func compose_showsStorageErrorWhenOpeningStoreFails() throws {
        let sut = makeSUT(openStore: { throw anyNSError() })

        let message = try sut.text(withId: AccessibilityID.storageErrorMessage)

        #expect(message == RootViewComposer.storageErrorMessage)
    }

    @Test
    func compose_showsCaptureScreenWhenOpeningStoreSucceeds() throws {
        let sut = makeSUT(openStore: { TraceStoreDummy() })

        #expect(throws: Never.self) {
            try sut.inspect().find(CaptureView.self)
        }
    }

    @Test
    func retry_showsCaptureScreenWhenOpeningStoreSucceeds() throws {
        var attempts = 0
        let sut = makeSUT(openStore: {
            attempts += 1
            if attempts == 1 { throw anyNSError() }
            return TraceStoreDummy()
        })
        #expect(attempts == 1)

        try sut.tapButton(withId: AccessibilityID.retryButton)

        #expect(attempts == 2)
        #expect(throws: Never.self) {
            try sut.inspect().find(CaptureView.self)
        }
    }

    // MARK: - Helpers

    private func makeSUT(openStore: @escaping () throws -> TraceStore) -> some View {
        RootViewComposer.composeRootView(openStore: openStore)
    }

    private final class TraceStoreDummy: TraceStore {
        func insert(_ trace: LocalTrace) throws {}

        func retrieve() throws -> [LocalTrace] { [] }

        func delete(traceWith id: UUID) throws {}
    }
}
