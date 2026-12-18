//
//  DraftAutosavePolicy.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 17.12.2026..
//

import TraceCore

enum DraftAutosavePolicy {
    enum EditAction {
        case scheduleSave
        case discard
    }

    enum Change {
        case save
        case discard
        case none
    }

    static func action(forEditedText text: String) -> EditAction {
        TextContent(text) != nil ? .scheduleSave : .discard
    }

    static func change(for text: String, lastSavedText: String?) -> Change {
        if TextContent(text) != nil {
            return text == lastSavedText ? .none : .save
        }

        return lastSavedText == nil ? .none : .discard
    }
}
