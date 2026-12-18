//
//  TestScheduler.swift
//  TraceiOSTests
//
//  Created by Marija Zdravic on 18.12.2026..
//

final class TestScheduler {
    private struct ScheduledAction {
        let id: Int
        let dueTime: Duration
        let action: () -> Void
    }

    private let start = ContinuousClock.now
    private var now: Duration = .zero
    private var nextID = 0
    private var scheduled = [ScheduledAction]()

    var currentInstant: ContinuousClock.Instant {
        start.advanced(by: now)
    }

    var hasScheduledActions: Bool {
        !scheduled.isEmpty
    }

    func schedule(after delay: Duration, _ action: @escaping () -> Void) -> () -> Void {
        let id = nextID
        nextID += 1
        scheduled.append(ScheduledAction(id: id, dueTime: now + delay, action: action))
        return { [weak self] in self?.scheduled.removeAll { $0.id == id } }
    }

    func advance(by duration: Duration) {
        let targetTime = now + duration

        while let next = nextDueAction(by: targetTime) {
            scheduled.removeAll { $0.id == next.id }
            now = next.dueTime
            next.action()
        }

        now = targetTime
    }

    private func nextDueAction(by time: Duration) -> ScheduledAction? {
        scheduled
            .filter { $0.dueTime <= time }
            .min { ($0.dueTime, $0.id) < ($1.dueTime, $1.id) }
    }
}
