//
//  TextAutosavePolicyTests.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 18.12.2026..
//

import Testing
@testable import TraceCore

struct TextAutosavePolicyTests {

    @Test
    func maximumAutosaveDelay_isReachedThirtySecondsAfterFirstUnsavedEdit() {
        let firstUnsavedEdit = ContinuousClock.now

        let isReached = TextAutosavePolicy.hasReachedMaximumAutosaveDelay(
            since: firstUnsavedEdit,
            now: firstUnsavedEdit.advanced(by: .seconds(30))
        )

        #expect(isReached)
    }

    @Test
    func maximumAutosaveDelay_isNotReachedBeforeThirtySecondsAfterFirstUnsavedEdit() {
        let firstUnsavedEdit = ContinuousClock.now

        let isReached = TextAutosavePolicy.hasReachedMaximumAutosaveDelay(
            since: firstUnsavedEdit,
            now: firstUnsavedEdit.advanced(by: .milliseconds(29_999))
        )

        #expect(!isReached)
    }
}
