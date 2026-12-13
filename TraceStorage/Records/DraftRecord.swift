//
//  DraftRecord.swift
//  TraceStorage
//
//  Created by Marija Zdravic on 14.12.2026..
//

import SwiftData

@Model
final class DraftRecord {
    var text: String

    init(text: String) {
        self.text = text
    }
}
