//
//  TestScheduler.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 18.12.2026..
//

final class TestScheduler {
    private struct ScheduledAction {
        let id: Int
        let dueTime: Duration
        let run: () -> Void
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
        insertInDueOrder(ScheduledAction(id: id, dueTime: now + delay, run: action))
        return { [weak self] in self?.scheduled.removeAll { $0.id == id } }
    }

    func advance(by duration: Duration) {
        let targetTime = now + duration

        while let next = takeNextAction(dueBy: targetTime) {
            now = next.dueTime
            next.run()
        }

        now = targetTime
    }

    private func insertInDueOrder(_ action: ScheduledAction) {
        let index = scheduled.firstIndex { $0.dueTime > action.dueTime } ?? scheduled.endIndex
        scheduled.insert(action, at: index)
    }

    private func takeNextAction(dueBy time: Duration) -> ScheduledAction? {
        guard let next = scheduled.first, next.dueTime <= time else { return nil }
        return scheduled.removeFirst()
    }
}
