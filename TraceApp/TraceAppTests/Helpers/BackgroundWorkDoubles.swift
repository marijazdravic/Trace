//
//  BackgroundWorkDoubles.swift
//  TraceAppTests
//
//  Created by Marija Zdravic on 22.12.2026..
//

@testable import TraceApp

struct ImmediateBackgroundWork: BackgroundWork {
    func run<Value: Sendable>(
        _ work: @escaping @Sendable () throws -> Value,
        completion: @escaping @MainActor (Result<Value, Error>) -> Void
    ) {
        completion(Result(catching: work))
    }
}

final class PendingBackgroundWork: BackgroundWork {
    private var pendingWork = [() -> Void]()

    func run<Value: Sendable>(
        _ work: @escaping @Sendable () throws -> Value,
        completion: @escaping @MainActor (Result<Value, Error>) -> Void
    ) {
        pendingWork.append { completion(Result(catching: work)) }
    }

    func runPendingWork() {
        let work = pendingWork
        pendingWork.removeAll()
        work.forEach { $0() }
    }
}
