//
//  DraftAutosavePolicyTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 18.12.2026..
//

import Foundation
import Testing
@testable import TraceiOS

struct DraftAutosavePolicyTests {

    @Test
    func maximumAutosaveDelay_isReachedThirtySecondsAfterFirstUnsavedEdit() {
        let firstUnsavedEdit = Date()

        let isReached = DraftAutosavePolicy.hasReachedMaximumAutosaveDelay(
            since: firstUnsavedEdit,
            now: firstUnsavedEdit.addingTimeInterval(30)
        )

        #expect(isReached)
    }

    @Test
    func maximumAutosaveDelay_isNotReachedBeforeThirtySecondsAfterFirstUnsavedEdit() {
        let firstUnsavedEdit = Date()

        let isReached = DraftAutosavePolicy.hasReachedMaximumAutosaveDelay(
            since: firstUnsavedEdit,
            now: firstUnsavedEdit.addingTimeInterval(29.999)
        )

        #expect(!isReached)
    }
}
