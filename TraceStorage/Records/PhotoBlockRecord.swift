//
//  PhotoBlockRecord.swift
//  TraceStorage
//

import Foundation
import SwiftData

@available(iOS 26, macOS 26, *)
@Model
final class PhotoBlockRecord: BlockRecord {
    @Attribute(.externalStorage) var data: Data

    init(id: UUID, createdAt: Date, position: Int, data: Data) {
        self.data = data
        super.init(id: id, createdAt: createdAt, position: position)
    }
}
