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

        #expect(spy.messages == [.prepare])
        #expect(try sut.shownImage() == capturedImage)
    }

    @Test
    func onAppearAgain_doesNotStartAnotherSave() throws {
        let (sut, spy) = makeSUT(capturedImage: Image("captured image"))

        try sut.callOnAppear()
        try sut.callOnAppear()

        #expect(spy.messages == [.prepare])
    }

    // MARK: - Helpers

    private func makeSUT(capturedImage: Image) -> (sut: TraceView<PreparedPhotoStub>, spy: TraceViewSpy) {
        let spy = TraceViewSpy()
        let viewModel = TraceViewModel(capturedImage: capturedImage, prepare: spy.prepare)
        let sut = TraceView(model: viewModel)
        return (sut, spy)
    }

    private struct PreparedPhotoStub {}

    private final class TraceViewSpy {
        enum Message: Equatable {
            case prepare
        }

        private(set) var messages = [Message]()

        func prepare(completion: @escaping @MainActor (Result<PreparedPhotoStub, Error>) -> Void) {
            messages.append(.prepare)
        }
    }
}
