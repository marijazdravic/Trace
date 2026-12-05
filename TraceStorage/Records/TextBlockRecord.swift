//
//  TextBlockRecord.swift
//  TraceStorage
//

import Foundation
import SwiftData

@available(iOS 26, macOS 26, *)
@Model
final class TextBlockRecord: BlockRecord {
    var text: String

    init(id: UUID, createdAt: Date, position: Int, text: String) {
        self.text = text
        super.init(id: id, createdAt: createdAt, position: position)
    }
}
