//
//  StorageErrorView.swift
//  TraceApp
//
//  Created by Marija Zdravic on 29.12.2026..
//

import SwiftUI

struct StorageErrorView: View {
    enum AccessibilityID {
        static let storageErrorMessage = "storageErrorMessage"
        static let retryButton = "retryButton"
    }

    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(.storageFailure)
                    .accessibilityIdentifier(AccessibilityID.storageErrorMessage)
            } icon: {
                Image(systemName: "externaldrive.badge.exclamationmark")
            }
        } description: {
            Text(.storageFailureAdvice)
        } actions: {
            Button(.tryAgain, action: retry)
                .accessibilityIdentifier(AccessibilityID.retryButton)
        }
    }
}
