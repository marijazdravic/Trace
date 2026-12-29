//
//  StorageErrorView.swift
//  TraceApp
//
//  Created by Marija Zdravic on 29.12.2026..
//

import SwiftUI
import TraceiOS

struct StorageErrorView: View {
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
