//
//  BackgroundWork.swift
//  TraceApp
//
//  Created by Marija Zdravic on 22.12.2026..
//

protocol BackgroundWork {
    func run<Value: Sendable>(
        _ work: @escaping @Sendable () throws -> Value,
        completion: @escaping @MainActor (Result<Value, Error>) -> Void
    )
}

struct DetachedBackgroundWork: BackgroundWork {
    func run<Value: Sendable>(
        _ work: @escaping @Sendable () throws -> Value,
        completion: @escaping @MainActor (Result<Value, Error>) -> Void
    ) {
        Task.detached(priority: .userInitiated) {
            let result = Result(catching: work)
            await completion(result)
        }
    }
}
