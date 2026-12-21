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

    @Test
    func preparationSuccess_requestsTraceSave() throws {
        let (sut, spy) = makeSUT(capturedImage: Image("captured image"))
        try sut.callOnAppear()

        spy.completePreparation(with: .success(PreparedPhotoStub()))

        #expect(spy.messages == [.prepare, .saveTrace])
    }

    // MARK: - Helpers

    private func makeSUT(capturedImage: Image) -> (sut: TraceView<PreparedPhotoStub>, spy: TraceViewSpy) {
        let spy = TraceViewSpy()
        let viewModel = TraceViewModel(capturedImage: capturedImage, prepare: spy.prepare, saveTrace: spy.saveTrace)
        let sut = TraceView(model: viewModel)
        return (sut, spy)
    }

    private struct PreparedPhotoStub {}

    private final class TraceViewSpy {
        enum Message: Equatable {
            case prepare
            case saveTrace
        }

        private(set) var messages = [Message]()
        private var preparationCompletions = [@MainActor (Result<PreparedPhotoStub, Error>) -> Void]()

        func prepare(completion: @escaping @MainActor (Result<PreparedPhotoStub, Error>) -> Void) {
            messages.append(.prepare)
            preparationCompletions.append(completion)
        }

        func saveTrace(completion: @escaping @MainActor (Result<Void, Error>) -> Void) {
            messages.append(.saveTrace)
        }

        func completePreparation(with result: Result<PreparedPhotoStub, Error>, at index: Int = 0) {
            preparationCompletions[index](result)
        }
    }
}
