//
//  TraceViewTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Testing
import TraceiOS
import SwiftUI

struct TraceViewTests {

    @Test
    func onAppear_showsCapturedImageWhileSaveIsPending() throws {
        let capturedImage = Image("captured image")
        let (sut, spy) = makeSUT(capturedImage: capturedImage)

        try sut.callOnAppear()

        #expect(spy.saveCallCount == 1)
        #expect(try sut.shownImage() == capturedImage)
    }

    @Test
    func onAppearAgain_doesNotStartAnotherSave() throws {
        let (sut, spy) = makeSUT(capturedImage: Image("captured image"))

        try sut.callOnAppear()
        try sut.callOnAppear()

        #expect(spy.saveCallCount == 1)
    }

    // MARK: - Helpers

    private func makeSUT(capturedImage: Image) -> (sut: TraceView, spy: SaveSpy) {
        let spy = SaveSpy()
        let viewModel = TraceViewModel(capturedImage: capturedImage, save: spy.save)
        let sut = TraceView(model: viewModel)
        return (sut, spy)
    }

    private final class SaveSpy {
        private(set) var saveCallCount = 0

        func save() async throws {
            saveCallCount += 1
            let (stream, _) = AsyncThrowingStream<Void, Error>.makeStream()
            for try await _ in stream { return }
        }
    }
}
