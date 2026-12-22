//
//  NSManagedObjectContext+Stub.swift
//  TraceStorageTests
//
//  Created by Marija Zdravic on 27.11.2026..
//

import Foundation
import CoreData

func withFailingSave(_ action: () throws -> Void) rethrows {
    NSManagedObjectContext.interceptSavesAndFetches
    try NSManagedObjectContext.$failsSaves.withValue(true, operation: action)
}

func withFailingFetch(_ action: () throws -> Void) rethrows {
    NSManagedObjectContext.interceptSavesAndFetches
    try NSManagedObjectContext.$failsFetches.withValue(true, operation: action)
}

extension NSManagedObjectContext {
    @TaskLocal fileprivate static var failsSaves = false
    @TaskLocal fileprivate static var failsFetches = false

    fileprivate static let interceptSavesAndFetches: Void = {
        exchange(#selector(NSManagedObjectContext.save), with: #selector(NSManagedObjectContext.failableSave))
        exchange(#selector(NSManagedObjectContext.__execute(_:)), with: #selector(NSManagedObjectContext.failableExecute(_:)))
    }()

    private static func exchange(_ original: Selector, with replacement: Selector) {
        method_exchangeImplementations(
            class_getInstanceMethod(NSManagedObjectContext.self, original)!,
            class_getInstanceMethod(NSManagedObjectContext.self, replacement)!
        )
    }

    @objc private func failableSave() throws {
        if Self.failsSaves {
            throw anyNSError()
        }
        try failableSave()
    }

    @objc private func failableExecute(_ request: NSPersistentStoreRequest) throws -> Any {
        if Self.failsFetches {
            throw anyNSError()
        }
        return try failableExecute(request)
    }
}
