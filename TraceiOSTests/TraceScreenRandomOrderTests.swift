//
//  TraceScreenRandomOrderTests.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 29.12.2026..
//

import Foundation
import SwiftUI
import Testing
import TraceCore
@testable import TraceiOS

struct TraceScreenRandomOrderTests {
    private let seeds = UInt64(0)..<2_000

    @Test
    func randomEvents_neverCloseTheScreenWithTextThatTheUserDidNotDiscard() {
        let eventsThatLoseText = seeds.lazy
            .map(playedScreen)
            .first { $0.lostText }?
            .events

        #expect(eventsThatLoseText == nil)
    }

    @Test
    func randomEvents_closeTheScreenOnceWhenSavingWorksAgainAndTheUserGoesHome() {
        let eventsThatDoNotCloseOnce = seeds.lazy
            .map(playedScreen)
            .first { screen in
                screen.goHomeWhileSavingWorks()
                return screen.closeCount != 1
            }?
            .events

        #expect(eventsThatDoNotCloseOnce == nil)
    }

    // MARK: - Helpers

    private func playedScreen(seed: UInt64) -> RandomTraceScreen {
        let screen = RandomTraceScreen(seed: seed)
        screen.play(eventCount: 60)
        return screen
    }
}

private final class RandomTraceScreen {
    enum Event {
        case type, clear, background, typingPause
        case home, tryAgain, discard, confirmDiscard, cancel, addPhoto
        case photoStepFinishes(succeeds: Bool)
        case close
    }

    private(set) var events = [Event]()
    private(set) var lostText = false
    private(set) var closeCount = 0

    private var random: SeededGenerator
    private var savingWorks = false
    private var savedText: String?
    private var hasConfirmedTextLoss = false
    private var finishPhotoStep: ((Bool) -> Void)?
    private let scheduler = TestScheduler()
    private var viewModel: TraceViewModel!

    init(seed: UInt64) {
        random = SeededGenerator(state: seed)
        let textBlock = TextBlockOperations(
            addText: { [unowned self] in try save($0.text) },
            replaceText: { [unowned self] in try save($0.text) },
            removeText: { [unowned self] in try save(nil) }
        )
        let autosave = TextAutosave(
            initialText: "",
            save: textBlock.save,
            discard: textBlock.remove,
            schedule: scheduler.schedule,
            currentTime: { [scheduler] in scheduler.currentInstant }
        )
        viewModel = TraceViewModel(
            firstPhoto: makePhotoSave(),
            autosave: autosave,
            onAddPhoto: {},
            onClose: { [unowned self] in close() }
        )
        viewModel.startSaving()
    }

    func play(eventCount: Int) {
        for _ in 0..<eventCount where closeCount == 0 {
            guard let event = possibleEvents.randomElement(using: &random) else { return }
            play(event)
        }
    }

    func goHomeWhileSavingWorks() {
        savingWorks = true
        for _ in 0..<3 where closeCount == 0 {
            play(.home)
            while finishPhotoStep != nil {
                play(.photoStepFinishes(succeeds: true))
            }
        }
    }

    private var possibleEvents: [Event] {
        guard !viewModel.isConfirmingLeave else { return [.confirmDiscard, .cancel, .typingPause] }
        var events: [Event] = [.type, .type, .clear, .background, .typingPause, .home]
        if finishPhotoStep != nil {
            events += [.photoStepFinishes(succeeds: true), .photoStepFinishes(succeeds: true), .photoStepFinishes(succeeds: false)]
        }
        if viewModel.error != nil { events += [.tryAgain, .tryAgain] }
        if viewModel.contentToDiscard != nil { events += [.discard, .discard] }
        if viewModel.canAddPhoto { events += [.addPhoto] }
        return events
    }

    private func play(_ event: Event) {
        events.append(event)
        switch event {
        case .type:
            edit("text \(events.count)")
        case .clear:
            edit("")
        case .background:
            viewModel.persistTextChanges()
        case .typingPause:
            scheduler.advance(by: .seconds(1))
        case .home:
            viewModel.goHome()
        case .tryAgain:
            viewModel.tryAgain()
        case .discard:
            viewModel.requestLeave()
        case .confirmDiscard:
            guard let content = viewModel.contentToDiscard else { return }
            hasConfirmedTextLoss = content != .photo
            if Bool.random(using: &random) { viewModel.stay() }
            viewModel.leaveWithoutSaving(content)
        case .cancel:
            viewModel.stay()
        case .addPhoto:
            viewModel.addPhoto(makePhotoSave())
        case let .photoStepFinishes(succeeds):
            let finish = finishPhotoStep
            finishPhotoStep = nil
            finish?(succeeds)
        case .close:
            break
        }
    }

    private func edit(_ text: String) {
        hasConfirmedTextLoss = false
        viewModel.text = text
    }

    private func close() {
        events.append(.close)
        closeCount += 1
        lostText = TextContent(viewModel.text)?.text != savedText && !hasConfirmedTextLoss
    }

    private func save(_ text: String?) throws {
        try saveOrFail()
        savedText = text
    }

    private func saveOrFail() throws {
        guard savingWorks || Int.random(in: 0..<3, using: &random) > 0 else { throw anyNSError() }
    }

    private func makePhotoSave() -> PhotoSave {
        let preparedPhoto = anyPreparedPhoto()
        return PhotoSave(
            capturedImage: Image("any image"),
            saveBlock: { [unowned self] completion in completion(Result(catching: saveOrFail)) },
            prepare: { [unowned self] completion in
                finishPhotoStep = { completion($0 ? .success(preparedPhoto) : .failure(anyNSError())) }
            },
            savePhoto: { [unowned self] _, completion in
                finishPhotoStep = { completion($0 ? .success(()) : .failure(anyNSError())) }
            },
            removeBlock: { [unowned self] completion in completion(Result(catching: saveOrFail)) }
        )
    }

    private func anyPreparedPhoto() -> PreparedPhoto {
        let photo = Photo(data: Data([1]))!
        return PreparedPhoto(mainImage: photo, thumbnail: photo)
    }
}

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}
