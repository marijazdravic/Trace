//
//  Helpers.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import TraceCore

func anyData() -> Data {
    Data("any".utf8)
}

func anyTrace(id: UUID = UUID(), data: Data = anyData()) -> Trace {
    Trace(id: id, photo: Photo(data: data)!)
}

func anyLocalTrace(id: UUID = UUID(), data: Data = anyData()) -> LocalTrace {
    LocalTrace(id: id, photo: data)
}

func uniqueTrace() -> (trace: Trace, local: LocalTrace) {
    let id = UUID()
    let data = anyData()
    return (anyTrace(id: id, data: data), anyLocalTrace(id: id, data: data))
}

func invalidLocalTrace() -> LocalTrace {
    anyLocalTrace(data: Data())
}

func anyNSError() -> NSError {
    NSError(domain: "Test", code: 0)
}
