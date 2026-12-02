//
//  Helpers.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import TraceCore

func anyPhoto() -> Photo {
    Photo(data: anyData())!
}

func anyData() -> Data {
    Data("any".utf8)
}

func anyTrace(data: Data = anyData()) -> Trace {
    Trace(id: UUID(), photo: Photo(data: data)!)
}

func anyNSError() -> NSError {
    NSError(domain: "Test", code: 0)
}
