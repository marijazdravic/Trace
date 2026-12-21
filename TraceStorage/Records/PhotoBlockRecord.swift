//
//  PhotoBlockRecord.swift
//  TraceStorage
//

import Foundation
import SwiftData

@available(iOS 26, macOS 26, *)
@Model
final class PhotoBlockRecord: BlockRecord {
    override init(id: UUID, createdAt: Date, position: Int) {
        super.init(id: id, createdAt: createdAt, position: position)
    }
}
