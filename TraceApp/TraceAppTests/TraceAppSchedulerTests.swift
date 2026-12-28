//
//  TraceAppSchedulerTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 28.12.2026..
//

import Testing
@testable import TraceApp

struct TraceAppSchedulerTests {

    @Test
    func scheduleDraftSave_savesOnceAfterDelayEnds() async throws {
        var saveCount = 0
        let task = TraceApp.draftSaveTask(wait: {}, action: { saveCount += 1 })

        try await task.value

        #expect(saveCount == 1)
    }

    @Test
    func scheduleDraftSave_doesNotSaveWhenCancelledAsDelayEnds() async throws {
        var saveCount = 0
        let task = TraceApp.draftSaveTask(wait: {
            withUnsafeCurrentTask { $0?.cancel() }
        }, action: { saveCount += 1 })

        try await task.value

        #expect(saveCount == 0)
    }
}
