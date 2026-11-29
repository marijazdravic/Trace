//
//  TraceRecordSchemaCopy.swift
//  TraceStorageTests
//

import Foundation
import SwiftData

@Model
final class TraceRecord {
    var id: UUID
    var photoData: Data

    init(id: UUID, photoData: Data) {
        self.id = id
        self.photoData = photoData
    }
}
