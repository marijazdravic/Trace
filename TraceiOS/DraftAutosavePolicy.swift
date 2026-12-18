//
//  DraftAutosavePolicy.swift
//  TraceiOS
//
//  Created by Marija Zdravic on 17.12.2026..
//

import TraceCore

enum DraftAutosavePolicy {
    private static let maximumAutosaveDelay: Duration = .seconds(30)

    enum EditAction {
        case scheduleSave(TextContent)
        case discard
    }

    enum Change {
        case save(TextContent)
        case discard
        case none
    }

    static func action(forEditedText text: String) -> EditAction {
        guard let content = TextContent(text) else { return .discard }
        return .scheduleSave(content)
    }

    static func hasReachedMaximumAutosaveDelay(
        since firstUnsavedEdit: ContinuousClock.Instant,
        now: ContinuousClock.Instant
    ) -> Bool {
        firstUnsavedEdit.duration(to: now) >= maximumAutosaveDelay
    }

    static func change(for content: TextContent?, lastSavedText: String?) -> Change {
        if let content {
            return content.text == lastSavedText ? .none : .save(content)
        }

        return lastSavedText == nil ? .none : .discard
    }
}
