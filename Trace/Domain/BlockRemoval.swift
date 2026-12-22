//
//  BlockRemoval.swift
//  TraceCore
//
//  Created by Marija Zdravic on 21.12.2026..
//

import Foundation

public enum BlockRemoval: Equatable {
    case deleteTrace(UUID)
    case removeBlock(UUID)
}
