//
//  BackgroundWorkTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import Testing
@testable import TraceApp

struct BackgroundWorkTests {

    @Test
    func run_doesTheWorkOffTheMainThreadAndDeliversItsResult() async throws {
        let sut = DetachedBackgroundWork()

        let result = await withCheckedContinuation { continuation in
            sut.run({ Thread.isMainThread }, completion: { continuation.resume(returning: $0) })
        }

        #expect(try result.get() == false)
    }

    @Test
    func run_deliversTheErrorOfTheWork() async {
        let sut = DetachedBackgroundWork()
        let workError: Error = anyNSError()

        let result: Result<Int, Error> = await withCheckedContinuation { continuation in
            sut.run({ throw workError }, completion: { continuation.resume(returning: $0) })
        }

        let deliveredError = #expect(throws: NSError.self) { try result.get() }
        #expect(deliveredError === workError as NSError)
    }
}
