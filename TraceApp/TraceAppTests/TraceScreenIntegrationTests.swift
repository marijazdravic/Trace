//
//  TraceScreenIntegrationTests.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

import Foundation
import SwiftData
import Testing
import TraceCore
import TraceiOS
import TraceStorage
import UIKit
import ViewInspector
@testable import TraceApp

struct TraceScreenIntegrationTests {
    private let typedText = "any text"

    @Test
    func homeButtonAction_savesPhotosAndTextInOneTraceAndClosesTraceScreen() throws {
        let store = try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
        let text = try #require(TextContent(typedText))
        var closeCount = 0
        let screen = makeScreen(store: store, onClose: { closeCount += 1 })
        let sut = TraceView(model: screen.viewModel)

        try sut.callOnAppear()
        try sut.textEditor().setInput(text.text)
        screen.addPhoto(anyImage())
        try sut.tapButton(withId: AccessibilityID.homeButton)

        let traces = try TraceLoader(store: store).loadTraces()
        let blocks = try #require(traces.first).blocks
        #expect(traces.count == 1)
        #expect(blocks.map(\.content) == [.photo, .photo, .text(text)])
        for photoBlock in blocks.filter({ $0.content == .photo }) {
            _ = try PhotoLoader(store: store).load(blockID: photoBlock.id, version: .mainImage)
            _ = try PhotoLoader(store: store).load(blockID: photoBlock.id, version: .thumbnail)
        }
        #expect(closeCount == 1)
    }

    @Test
    func discardPhotoButtonAction_keepsTextAsTraceWhenOnlyPhotoFails() throws {
        let store = try SwiftDataStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
        let text = try #require(TextContent(typedText))
        var closeCount = 0
        let screen = makeScreen(capturedImage: UIImage(), store: store, onClose: { closeCount += 1 })
        let sut = TraceView(model: screen.viewModel)
        try sut.callOnAppear()
        try sut.textEditor().setInput(text.text)

        try sut.tapButton(withId: AccessibilityID.discardButton)
        try sut.tapConfirmDiscard()

        let traces = try TraceLoader(store: store).loadTraces()
        #expect(traces.map { $0.blocks.map(\.content) } == [[.text(text)]])
        #expect(closeCount == 1)
    }

    // MARK: - Helpers

    private func makeScreen(
        capturedImage: UIImage = anyImage(),
        store: TraceScreenStore,
        onClose: @escaping () -> Void
    ) -> TraceScreen {
        let fixedInstant = ContinuousClock.now
        return TraceViewComposer.composeTraceScreen(
            capturedImage: capturedImage,
            store: store,
            backgroundWork: ImmediateBackgroundWork(),
            schedule: { _, _ in {} },
            currentTime: { fixedInstant },
            onAddPhoto: {},
            onClose: onClose
        )
    }
}
