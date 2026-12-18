//
//  TextCaptureSpy.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 16.12.2026..
//

import Testing
import TraceCore

final class TextCaptureSpy {
    enum Message: Equatable {
        case save(Trace)
        case close
        case saveDraft(String)
        case discardDraft
    }

    private(set) var messages = [Message]()
    var traceSaveResults: [Result<Void, Error>] = []
    var draftSaveResults: [Result<Void, Error>] = []
    var draftDiscardResults: [Result<Void, Error>] = []
    private var scheduled: [(() -> Void)?] = []
    private(set) var scheduledDelays = [Duration]()

    var hasScheduledDraftSave: Bool {
        scheduled.contains { $0 != nil }
    }

    func save(_ trace: Trace) throws {
        messages.append(.save(trace))
        try traceSaveResults.simulateNextResult()
    }

    func close() {
        messages.append(.close)
    }

    func discardDraft() throws {
        messages.append(.discardDraft)
        try draftDiscardResults.simulateNextResult()
    }

    func saveDraft(_ draft: String) throws {
        messages.append(.saveDraft(draft))
        try draftSaveResults.simulateNextResult()
    }

    func schedule(after delay: Duration, _ action: @escaping () -> Void) -> () -> Void {
        scheduledDelays.append(delay)
        let index = scheduled.count
        scheduled.append(action)
        return { self.scheduled[index] = nil }
    }

    func fireTimer(at index: Int) {
        guard scheduled.indices.contains(index) else {
            Issue.record("No timer scheduled at index \(index)")
            return
        }

        let action = scheduled[index]
        scheduled[index] = nil
        action?()
    }

    func fireAllTimers() {
        scheduled.indices.forEach { fireTimer(at: $0) }
    }
}

private extension Array where Element == Result<Void, Error> {
    mutating func simulateNextResult() throws {
        guard !isEmpty else { return }
        try removeFirst().get()
    }
}
