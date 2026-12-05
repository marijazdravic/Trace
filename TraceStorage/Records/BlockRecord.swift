//
//  BlockRecord.swift
//  TraceStorage
//

import Foundation
import SwiftData

@Model
class BlockRecord {
    var id: UUID
    var createdAt: Date
    var position: Int
    var trace: TraceRecord?

    init(id: UUID, createdAt: Date, position: Int) {
        self.id = id
        self.createdAt = createdAt
        self.position = position
    }
}
