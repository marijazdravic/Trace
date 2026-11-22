//
//  Helpers.swift
//  TraceCoreTests
//
//  Created by Marija Zdravic on 22.11.2026..
//

import Foundation
import TraceCore

func anyPhoto() -> Photo {
    return Photo(data: anyData())!
}

func anyData() -> Data {
    Data("any".utf8)
}
